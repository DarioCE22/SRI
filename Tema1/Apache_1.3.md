# Apache #1.3 - Control de acceso a directorios

[⬅ Volver al índice](../README.md)

Todas las reglas se han **probado de verdad** en la máquina virtual.

## Entorno de pruebas

Para comprobar las reglas hacen falta clientes con IPs y nombres distintos. Lo he simulado así:

1. **IPs de cliente:** se añaden IPs de prueba a la interfaz de loopback (`sudo ip addr add 10.3.0.100/32 dev lo`...). Después se hace la petición desde cada una con `curl --interface <IP>`, de modo que Apache ve esa IP como origen.
2. **Nombres:** se asocian nombres a algunas de esas IPs en `/etc/hosts`. `Require host` hace una *doble resolución* (IP → nombre → IP) y con esto funciona sin servidor DNS:

| IP de cliente | Nombre | Uso en las pruebas |
| :--- | :--- | :--- |
| `10.3.0.100` | — | IP del enunciado |
| `10.3.0.101` | `pc101.marisma.intranet` | IP del enunciado (equipo del dominio) |
| `10.3.5.7` | — | Misma red /16 que 10.3.0.100 |
| `10.9.9.9` | — | Misma red /8, distinta /16 |
| `10.3.0.50` | `marisma.intranet` | El host del enunciado |
| `10.3.0.60` | `www.marisma.intranet` | Un subdominio |
| `172.16.0.5`, `192.168.1.200` | — | Clientes externos |
| `192.168.1.100` | — | IP del ejercicio 2 |

3. **Script [`prueba_acceso.sh`](Apache_1.3/prueba_acceso.sh):** pide una ruta desde cada IP y muestra si el acceso se permite (`200`) o se deniega (`403`).

Las reglas están en `/etc/apache2/conf-available/apache-1.3.conf`, que se activa con `a2enconf apache-1.3`. La configuración final está en [`Apache_1.3/apache-1.3.conf`](Apache_1.3/apache-1.3.conf).

## Ejercicio 1: Crear los directorios dir1 y dir2

![Creación de dir1 y dir2 y entorno de pruebas](capturas/Apache_1.3_01_crear_dir1_dir2.png)

## Ejercicio 2: Order Deny,Allow vs Order Allow,Deny

`Order`, `Allow` y `Deny` son la sintaxis de **Apache 2.2**. En 2.4 siguen funcionando gracias al módulo `mod_access_compat`, pero están obsoletas. `Order` indica en qué orden se evalúan las reglas y qué ocurre con lo que no coincide con ninguna:

| | `Order Deny,Allow` | `Order Allow,Deny` |
| :--- | :--- | :--- |
| Orden de evaluación | Primero `Deny`, después `Allow` | Primero `Allow`, después `Deny` |
| Si coincide con las dos | Gana `Allow` (se evalúa la última) | Gana `Deny` (se evalúa la última) |
| Si no coincide con ninguna | **Permitido** | **Denegado** |

### Bloque 1: `Order Deny,Allow`

`Deny from All` deniega a todos, pero después `Allow from 192.168.1.100` permite a esa IP. **Resultado: solo accede 192.168.1.100.**

![Order Deny,Allow](capturas/Apache_1.3_02_order_deny_allow.png)

### Bloque 2: `Order Allow,Deny`

`Allow from 192.168.1.100` permite esa IP, pero después se evalúa `Deny from All`, que también coincide y gana. **Resultado: no accede nadie**, ni siquiera 192.168.1.100.

![Order Allow,Deny](capturas/Apache_1.3_03_order_allow_deny.png)

### Equivalencia con Require (Apache 2.4)

```apache
# Bloque 1 (Order Deny,Allow)
<Directory /var/www/example1>
    Require ip 192.168.1.100
</Directory>

# Bloque 2 (Order Allow,Deny)
<Directory /var/www/example1>
    Require all denied
</Directory>
```

Con la regla del bloque 1 escrita con `Require` se obtiene el mismo resultado que con `Order Deny,Allow`:

![Equivalencia con Require](capturas/Apache_1.3_04_equivalencia_require.png)

## Ejercicio 3: Acceso a dir1

### a) Permitir las peticiones de 10.3.0.100

```apache
Require ip 10.3.0.100
```

![3.a Require ip](capturas/Apache_1.3_05_dir1_a_ip.png)

### b) Permitir el acceso desde marisma.intranet

`Require host marisma.intranet` permite el host **y también todos sus subdominios**, porque compara el final del nombre. Para permitir **solo ese host** se usa `Require forward-dns`, que resuelve el nombre y compara la IP del cliente con el resultado:

```apache
Require forward-dns marisma.intranet
```

![3.b Require forward-dns](capturas/Apache_1.3_06_dir1_b_host.png)

### c) Permitir cualquier subdominio de marisma.intranet

Con un punto delante, solo coinciden los nombres que **terminan** en `.marisma.intranet`; el propio `marisma.intranet` queda fuera:

```apache
Require host .marisma.intranet
```

![3.c Require host con subdominios](capturas/Apache_1.3_07_dir1_c_subdominios.png)

> Si se quiere permitir el dominio y sus subdominios a la vez, basta con `Require host marisma.intranet`.

### d) Permitir 10.3.0.100 con máscara 255.255.0.0

La máscara 255.255.0.0 (/16) convierte la IP en la red **10.3.0.0/16**. Se puede escribir de cualquiera de estas formas:

```apache
Require ip 10.3.0.100/255.255.0.0
# equivalentes: Require ip 10.3.0.0/16   |   Require ip 10.3
```

![3.d Require ip con máscara](capturas/Apache_1.3_08_dir1_d_mascara.png)

### Las cuatro reglas juntas

Varias líneas `Require` seguidas forman un `<RequireAny>` implícito: el acceso se concede si se cumple **cualquiera** de ellas:

![Ejercicio 3 completo](capturas/Apache_1.3_09_dir1_completo.png)

## Ejercicio 4: dir1 → permitido a marisma.intranet, pero no a 10.3.0.101

Hay que cumplir **las dos condiciones**, así que se usa `<RequireAll>`. `Require not` solo se puede usar dentro de un `<RequireAll>`:

```apache
<Directory /var/www/html/dir1>
    <RequireAll>
        Require host marisma.intranet
        Require not ip 10.3.0.101
    </RequireAll>
</Directory>
```

`pc101.marisma.intranet` pertenece al dominio, pero su IP es 10.3.0.101 y queda **denegado**:

![Ejercicio 4](capturas/Apache_1.3_10_dir1_marisma_no_101.png)

## Ejercicio 5: dir2 → permitido a 10.3.0.100/8, pero no a marisma.intranet

`10.3.0.100/8` equivale a toda la red **10.0.0.0/8**. Se excluyen los equipos del dominio `marisma.intranet`:

```apache
<Directory /var/www/html/dir2>
    <RequireAll>
        Require ip 10.3.0.100/8
        Require not host marisma.intranet
    </RequireAll>
</Directory>
```

Los equipos de la red 10.x sin nombre del dominio acceden. Los de `marisma.intranet` y los de fuera de la red 10.0.0.0/8 son rechazados:

![Ejercicio 5](capturas/Apache_1.3_11_dir2_red10_no_marisma.png)

Desde el navegador de la propia máquina (127.0.0.1, fuera de 10.0.0.0/8) el acceso también se deniega:

![dir2 denegado en el navegador](capturas/Apache_1.3_12_dir2_denegado_navegador.png)
