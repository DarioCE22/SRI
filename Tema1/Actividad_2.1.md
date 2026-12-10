# Actividad 2.1 - Configuración básica de Apache

[⬅ Volver al índice](../README.md)

Ficheros de configuración modificados en esta actividad:

| Fichero | Cambios |
| :--- | :--- |
| `/etc/apache2/ports.conf` | `Listen 81` |
| `/etc/apache2/sites-available/000-default.conf` | `<VirtualHost *:80 *:81>`, `Redirect` y `Alias` |
| `/etc/apache2/conf-available/security.conf` | `ServerTokens Prod`, `ServerSignature Off` |
| `/etc/apache2/conf-available/servername.conf` | `ServerName localhost` (nuevo, activado con `a2enconf`) |
| `/etc/apache2/apache2.conf` | `Options` de `<Directory /var/www/>` sin `Indexes` |
| `/etc/hosts` | `127.0.0.1 marisma.intranet` |

Después de cada cambio se comprueba la sintaxis con `apache2ctl configtest` y se recarga el servicio.

## 1. Apache utilizará el puerto 81 además del 80

Se añade `Listen 81` en `ports.conf`. Además, el VirtualHost por defecto pasa a `<VirtualHost *:80 *:81>` para que atienda los dos puertos. Con `ss` se ve que Apache escucha en ambos:

![Puerto 81](capturas/Actividad_2.1_01_puerto_81.png)

## 2. Añadir el dominio marisma.intranet al fichero hosts

`/etc/hosts` se consulta antes que el DNS. Al añadir `127.0.0.1 marisma.intranet`, ese nombre apunta a la propia máquina y el servidor responde con él:

![marisma.intranet en /etc/hosts](capturas/Actividad_2.1_02_hosts_marisma_intranet.png)

## 3. ServerTokens: mostrar solo el nombre del producto

Con `grep` se localiza la directiva en `conf-available/security.conf`. Con el valor `Prod`, la cabecera `Server` pasa de `Apache/2.4.66 (Ubuntu)` a `Apache` y ya no muestra la versión ni el sistema operativo, información útil para un atacante.

También se define `ServerName localhost` a nivel global para quitar el aviso `AH00558` de `apache2ctl configtest`:

![ServerTokens Prod](capturas/Actividad_2.1_03_servertokens_prod.png)

Cabecera `Server` que se obtiene en este servidor con cada valor (comprobado con `curl -sI`):

| Valor de ServerTokens | Cabecera `Server` |
| :--- | :--- |
| `Prod` | `Apache` |
| `Major` | `Apache/2` |
| `Minor` | `Apache/2.4` |
| `Min` | `Apache/2.4.66` |
| `OS` (valor de Ubuntu) | `Apache/2.4.66 (Ubuntu)` |
| `Full` (valor por defecto de Apache) | `Apache/2.4.66 (Ubuntu)`, más los módulos que se anuncien (aquí ninguno) |

## 4. Pie de página en las páginas generadas por Apache (ServerSignature)

Con `ServerSignature On` (valor de Ubuntu), las páginas de error que genera Apache incluyen un pie con el servidor, el host y el puerto. Como ya está `ServerTokens Prod`, solo aparece `Apache`:

![ServerSignature On](capturas/Actividad_2.1_04_serversignature_on.png)

Al cambiarla a `ServerSignature Off`, el pie (`<address>`) desaparece:

![ServerSignature Off](capturas/Actividad_2.1_05_serversignature_off.png)

![ServerSignature Off en el navegador](capturas/Actividad_2.1_06_serversignature_off_navegador.png)

> El tercer valor posible, `EMail`, añade un enlace `mailto:` con el `ServerAdmin`.

## 5. Directorios prueba y prueba2 con un par de páginas

![Directorios prueba y prueba2](capturas/Actividad_2.1_07_directorios_prueba.png)

## 6. Redireccionar la carpeta prueba hacia prueba2

Se usa la directiva `Redirect` de `mod_alias` dentro del VirtualHost:

```apache
Redirect permanent /prueba /prueba2
```

Cualquier petición que empiece por `/prueba` recibe un **301** con la cabecera `Location` apuntando a la misma ruta en `/prueba2`. No hay bucle con `/prueba2`, porque `Redirect` compara segmentos completos de la ruta:

![Redirección de la carpeta](capturas/Actividad_2.1_08_redireccion_carpeta.png)

Al pedir `http://localhost/prueba/pagina2.html`, el navegador termina en `prueba2`:

![Redirección de la carpeta en el navegador](capturas/Actividad_2.1_09_redireccion_carpeta_navegador.png)

## 7. Redireccionar solo una página

Se sustituye la regla anterior por otra que redirige un único fichero:

```apache
Redirect permanent /prueba/pagina1.html /prueba2/pagina1.html
```

`pagina1.html` se redirige, pero `pagina2.html` se sigue sirviendo desde `prueba`:

![Redirección de una sola página](capturas/Actividad_2.1_10_redireccion_pagina.png)

![Redirección de una página en el navegador](capturas/Actividad_2.1_11_redireccion_pagina_navegador.png)

## 8. Directiva UserDir

Se activa el módulo con `sudo a2enmod userdir`. Su configuración (`userdir.conf`) publica `~/public_html` de cada usuario en `http://servidor/~usuario/` (para `root` está desactivado).

La primera prueba da **403 Forbidden**: en Ubuntu el directorio personal tiene permisos `750` y el usuario de Apache (`www-data`) no puede entrar. Se soluciona con `chmod o+x /home/dario`, que permite atravesar el directorio pero no ver su contenido:

![UserDir](capturas/Actividad_2.1_12_userdir.png)

![UserDir en el navegador](capturas/Actividad_2.1_13_userdir_navegador.png)

## 9. Alias a una carpeta del directorio de usuario

`Alias` asocia una URL con una ruta del sistema de ficheros que está fuera del `DocumentRoot`:

```apache
Alias /apuntes /home/dario/public_html/apuntes
```

No hace falta un bloque `<Directory>` con `Require all granted`, porque `/home/*/public_html` ya lo tiene en `userdir.conf`:

![Alias](capturas/Actividad_2.1_14_alias.png)

![Alias en el navegador](capturas/Actividad_2.1_15_alias_navegador.png)

## 10. Directiva Options

**¿Para qué sirve?** Define qué funciones de Apache están activas en un directorio. Se usa dentro de `<Directory>`, `<Location>`, `<Files>`, `<VirtualHost>` o en `.htaccess` (si `AllowOverride` incluye `Options`). Valores principales:

| Opción | Efecto |
| :--- | :--- |
| `Indexes` | Si no hay `index.html` (`DirectoryIndex`), genera un listado del directorio |
| `FollowSymLinks` | Permite seguir enlaces simbólicos |
| `SymLinksIfOwnerMatch` | Sigue enlaces simbólicos solo si el destino tiene el mismo propietario |
| `ExecCGI` | Permite ejecutar scripts CGI |
| `Includes` / `IncludesNOEXEC` | Activa los Server Side Includes (sin `exec` en la segunda) |
| `MultiViews` | Negociación de contenido (idioma, tipo...) |
| `All` / `None` | Todas las opciones salvo MultiViews / ninguna |

Con `+` y `-` se añaden o se quitan opciones a las heredadas (`Options -Indexes`).

**¿Dónde aparece?** Con `grep` se ve que está en `apache2.conf` (en `<Directory />` y `<Directory /var/www/>`) y en varios módulos y configuraciones. Para `/var/www/` vale `Options Indexes FollowSymLinks`, así que **Apache sí indexa los directorios**:

![Dónde aparece Options](capturas/Actividad_2.1_16_options_grep.png)

![Listado del directorio prueba2](capturas/Actividad_2.1_17_options_indexes_activo.png)

**¿Cómo se desactiva?** Se quita `Indexes` (o se pone `Options -Indexes`) en el bloque `<Directory /var/www/>`. A partir de ahí, un directorio sin índice devuelve **403 Forbidden**, pero sus ficheros siguen siendo accesibles:

![Indexes desactivado](capturas/Actividad_2.1_18_options_indexes_desactivado.png)

![403 al pedir el directorio](capturas/Actividad_2.1_19_options_indexes_403_navegador.png)
