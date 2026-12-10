# Actividad 2.2 - Scripts en Bash

[⬅ Volver al índice](../README.md)

Los tres scripts están en [`Actividad_2.2_Scripts/`](Actividad_2.2_Scripts/). Todos comprueban primero el número de parámetros y, si no es correcto, muestran un error con la sintaxis correcta.

Respecto al script de ejemplo del enunciado, he hecho estas mejoras:

| Ejemplo del enunciado | Mejora |
| :--- | :--- |
| `grep $1 ports.conf`: al buscar `80` también encuentra `8080` o `Listen 180` | Búsqueda exacta de la línea `Listen PUERTO` con una expresión regular |
| No valida el parámetro | Comprueba que el puerto sea un número de 1 a 65535 y que la IP sea una IPv4 válida |
| Falla a mitad si no se ejecuta como root | Comprueba `$EUID` y avisa de que hay que usar `sudo` |
| Reinicia Apache sin comprobar la configuración | Ejecuta `apache2ctl configtest` y, si falla, restaura la copia de seguridad |
| Muestra "correcto" y la salida de `grep` | Mensajes claros y códigos de salida distintos para cada error |

## Script 1: Añadir un puerto de escucha a Apache

[`ejercicio1_puerto.sh`](Actividad_2.2_Scripts/ejercicio1_puerto.sh). Uso: `sudo ./ejercicio1_puerto.sh PUERTO`

Pasos del script:
1. Valida los parámetros y los permisos.
2. Busca `Listen PUERTO` en `/etc/apache2/ports.conf`.
3. Si no está, hace una copia `.bak`, añade la línea, comprueba la sintaxis y reinicia Apache.

```bash
# Búsqueda exacta: 'Listen 80' no debe coincidir con 'Listen 8080'
if grep -qE "^\s*Listen\s+([0-9.]+:)?$PUERTO\s*$" "$FICHERO"; then
```

![Script 1](capturas/Actividad_2.2_01_script_puerto.png)

## Script 2: Añadir un dominio y una IP al fichero hosts

[`ejercicio2_hosts.sh`](Actividad_2.2_Scripts/ejercicio2_hosts.sh). Uso: `sudo ./ejercicio2_hosts.sh DOMINIO IP`

Valida la IPv4 (cada octeto entre 0 y 255, con la expresión regular de [Apache #1.4](Apache_1.4.md)). Después busca el dominio como **palabra completa** en las líneas no comentadas, para no confundir `intranet` con `marisma.intranet`. Si no existe, lo añade:

![Script 2](capturas/Actividad_2.2_02_script_hosts.png)

## Script 3: Crear una página web

[`ejercicio3_web.sh`](Actividad_2.2_Scripts/ejercicio3_web.sh). Uso: `./ejercicio3_web.sh "TITULO" "CABECERA" "MENSAJE" [FICHERO]`

Genera un HTML5 con el `<title>`, el `<h1>` y el `<p>` indicados. Si no se indica el fichero, crea `index.html` en el directorio actual. Escapa los caracteres especiales de HTML (`<`, `>`, `&`, `"`) para que el texto no rompa la página, y no sobrescribe un fichero que ya exista.

En la prueba la página se crea en `~/public_html`, así que Apache la sirve directamente gracias a `UserDir` ([Actividad 2.1](Actividad_2.1.md)):

![Script 3](capturas/Actividad_2.2_03_script_web.png)

![Página generada en el navegador](capturas/Actividad_2.2_04_script_web_navegador.png)
