# Apache #1.5 - Reescritura de URLs con mod_rewrite

[⬅ Volver al índice](../README.md)

He realizado los ejemplos y ejercicios del artículo [*Ejemplos del módulo rewrite en Apache*](https://www.josedomingo.org/pledin/2011/10/ejemplos-del-modulo-rewrite-en-apache-2-2/) (José Domingo Muñoz) en Apache 2.4.

## Preparación: sitio para los ejemplos

`mod_rewrite` permite que una URL se atienda internamente con otro recurso (**reescritura**) o que el cliente reciba una **redirección**. Así se consiguen URLs amigables, más fáciles de recordar y mejor valoradas por los buscadores.

Para que todos los ejemplos funcionen a la vez, cada uno tiene su carpeta y su `.htaccess` dentro de un VirtualHost propio, `rewrite.marisma.intranet` (añadido a `/etc/hosts`). Su `<Directory>` tiene `AllowOverride All`, para que Apache lea los `.htaccess`:

![Activación de mod_rewrite y VirtualHost](capturas/Apache_1.5_01_sitio_rewrite.png)

Todos los ficheros del sitio están en [`Apache_1.5/sitio_rewrite/`](Apache_1.5/sitio_rewrite/) y el VirtualHost en [`Apache_1.5/rewrite.conf`](Apache_1.5/rewrite.conf).

### Directivas principales

| Directiva / flag | Función |
| :--- | :--- |
| `RewriteEngine On` | Activa el motor de reescritura en ese contexto |
| `RewriteBase /ruta/` | Prefijo URL de las sustituciones relativas en un `.htaccess` |
| `RewriteRule patrón destino [flags]` | Si la ruta cumple el patrón, la sustituye por el destino (`$1`, `$2`... son sus grupos) |
| `RewriteCond %{VARIABLE} patrón` | Condición que debe cumplirse para aplicar la `RewriteRule` siguiente (`%1`, `%2`... son sus grupos) |
| `[L]` | Última regla: no se procesan más |
| `[R]` / `[R=301]` | Redirección externa (302 por defecto) |
| `[NC]` | No distingue mayúsculas de minúsculas |
| `[F]` | Devuelve 403 Forbidden |

> **En un `.htaccess`**, el patrón de `RewriteRule` se compara con la ruta **relativa al directorio y sin la `/` inicial**. Por eso los ejemplos usan `^operacion\.html$` y no `^/operacion\.html$`.

## Ejemplo 1: Reescribir URL

`operacion.php` (el script del enunciado) recibe la operación y dos operandos. La regla hace que `operacion.html` (que no existe en el disco) se atienda con `operacion.php`. La *query string* se conserva:

```apache
Options FollowSymLinks
RewriteEngine On
RewriteRule ^operacion\.html$ operacion.php
```

![Ejemplo 1](capturas/Apache_1.5_02_ej1_reescribir_url.png)

![Ejemplo 1 en el navegador](capturas/Apache_1.5_03_ej1_navegador.png)

## Ejemplo 2: Cambiar la extensión de los ficheros

Cualquier `.do` se sirve con el `.html` del mismo nombre (`$1` es lo capturado por `(.+)`):

```apache
RewriteRule ^(.+)\.do$ $1.html [NC]
```

`[NC]` solo afecta a la comparación: `pagina.DO` funciona, pero `PAGINA.do` da 404, porque `$1` conserva las mayúsculas y `PAGINA.html` no existe:

![Ejemplo 2 - reescritura interna](capturas/Apache_1.5_04_ej2_extension_do.png)

Para no tener dos URLs con el mismo contenido (los buscadores lo penalizan) se hace una **redirección** con `[R]`. Al probarlo apareció un problema que el artículo no menciona: **en un `.htaccess`, sin `RewriteBase`, la redirección incluye la ruta del disco** (`/var/www/rewrite/ej2/...`). Se soluciona con `RewriteBase /ej2/`:

```apache
RewriteEngine On
RewriteBase /ej2/
RewriteRule ^(.+)\.do$ $1.html [R,NC]
```

![Ejemplo 2 - redirección y RewriteBase](capturas/Apache_1.5_05_ej2_redireccion_r.png)

![Ejemplo 2 en el navegador: la URL cambia a .html](capturas/Apache_1.5_06_ej2_navegador.png)

## Ejemplo 3: Crear URL amigables

`/suma/8/6` se traduce a `operacion.php?op=suma&op1=8&op2=6`. Los tres grupos del patrón pasan a ser los parámetros:

```apache
RewriteBase /ej3/
RewriteRule ^([a-z]+)/([0-9]+)/([0-9]+)$ operacion.php?op=$1&op1=$2&op2=$3
```

![Ejemplo 3](capturas/Apache_1.5_07_ej3_url_amigables.png)

![Ejemplo 3 en el navegador](capturas/Apache_1.5_08_ej3_navegador.png)

## Ejemplo 4: Acortar URL (y ejercicio)

`busqueda/buscar.php?id=...` redirige a la búsqueda de Google con el término recibido. El ejemplo crea la URL corta `/buscar?id=hola`. En el **ejercicio**, el término va en la propia ruta: `/buscar/hola.html`.

```apache
RewriteBase /ej4/

# Ejemplo: /buscar?id=hola
RewriteRule ^buscar$ busqueda/buscar.php [L]

# Ejercicio: /buscar/hola.html
RewriteRule ^buscar/([^/]+)\.html$ busqueda/buscar.php?id=$1 [L]
```

> El artículo usa `^buscar` sin `$`. Ese patrón también coincidiría con `buscar/hola.html` y la segunda regla no llegaría a aplicarse. Por eso lo he anclado con `^buscar$`.

![Ejemplo 4 y ejercicio](capturas/Apache_1.5_09_ej4_acortar_url.png)

## Ejemplo 5: Uso de RewriteCond

### `%{HTTP_USER_AGENT}`: una página distinta según el navegador

```apache
RewriteBase /ej5/navegador/
RewriteCond %{HTTP_USER_AGENT} ^Mozilla
RewriteRule ^$ index.max.html [L]
RewriteCond %{HTTP_USER_AGENT} ^Lynx
RewriteRule ^$ index.min.html [L]
RewriteRule ^$ index.html [L]
```

![User-Agent con curl](capturas/Apache_1.5_10_ej5_user_agent.png)

Firefox se identifica como `Mozilla/5.0 ...` y recibe la versión completa:

![User-Agent en el navegador](capturas/Apache_1.5_11_ej5_user_agent_navegador.png)

### `%{QUERY_STRING}`: mantener la URL antigua de idiomas

`index.php?lang=es` pasa a servirse desde `es/index.php`. `%1` es el grupo capturado en la **condición**:

```apache
RewriteBase /ej5/idioma/
RewriteCond %{QUERY_STRING} lang=(\w+)
RewriteRule ^index\.php$ %1/index.php [L]
```

![QUERY_STRING](capturas/Apache_1.5_12_ej5_query_string.png)

### `%{REMOTE_ADDR}`: bloquear una dirección

Comprobé la regla del artículo (`RewriteRule ^(.*)$ / [R,NC,L]`) en el `.htaccess` de la raíz y **produce un bucle infinito de redirecciones**: `/` vuelve a cumplir la regla y redirige otra vez a `/`. Es mejor responder con un 403 usando `[F]`:

```apache
RewriteCond %{REMOTE_ADDR} ^10\.3\.0\.101$
RewriteRule ^ - [F]
```

(Las IPs de cliente se simulan como en [Apache #1.3](Apache_1.3.md), con `curl --interface`.)

![REMOTE_ADDR: bucle del artículo y solución con el flag F](capturas/Apache_1.5_13_ej5_remote_addr.png)

### `%{HTTP_REFERER}`: evitar el hotlinking (ejercicio)

Otra web no puede incrustar las imágenes del sitio: en su lugar recibe `hotlink.png`. Se permiten las peticiones directas (sin `Referer`) y las que vienen del propio dominio:

```apache
RewriteBase /ej5/hotlink/
RewriteCond %{HTTP_REFERER} !^$
RewriteCond %{HTTP_REFERER} !^http://rewrite\.marisma\.intranet/ [NC]
RewriteCond %{REQUEST_URI} !hotlink\.(gif|png) [NC]
RewriteRule \.(gif|jpe?g|png)$ hotlink.png [NC,L]
```

Con `md5sum` se comprueba qué imagen se recibe en cada caso:

![Hotlinking con curl](capturas/Apache_1.5_14_ej5_hotlinking.png)

Página del **propio dominio** que muestra la imagen: se ve la original.

![Imagen desde el mismo dominio](capturas/Apache_1.5_15_ej5_hotlink_mismo_dominio.png)

Página de **otro sitio** (`http://localhost/robo_imagen.html`) con la misma etiqueta `<img>`: recibe la imagen de aviso.

![Imagen desde otra web](capturas/Apache_1.5_16_ej5_hotlink_otra_web.png)

## Ejemplo 6: URL amigables con WordPress (ejercicio)

He instalado **WordPress 7.2** (paquete oficial de wordpress.org, con su checksum SHA-1 verificado). Tiene su propio VirtualHost, `wordpress.marisma.intranet` ([`wordpress.conf`](Apache_1.5/wordpress.conf)), y una base de datos MySQL `wordpress` con su usuario.

### 1. Instalación con mod_rewrite desactivado

Antes de instalar se desactiva el módulo (`sudo a2dismod rewrite`) y se usa el instalador web:

![Instalador de WordPress](capturas/Apache_1.5_17_ej6_wordpress_instalador.png)

Sin `mod_rewrite`, WordPress elige enlaces de tipo **PATHINFO**: `/index.php/2026/12/10/hola-mundo/`. Llevan `index.php` y la fecha, así que **no son amigables**, y `/hola-mundo/` da 404. WordPress escribe sus reglas en `.htaccess`, pero dentro de `<IfModule mod_rewrite.c>`, así que Apache las ignora:

![WordPress sin mod_rewrite](capturas/Apache_1.5_18_ej6_sin_rewrite.png)

![Entrada con URL no amigable](capturas/Apache_1.5_19_ej6_sin_rewrite_navegador.png)

Estado de *Ajustes → Enlaces permanentes* con la estructura que eligió WordPress:

![Enlaces permanentes antes](capturas/Apache_1.5_20_ej6_permalinks_antes.png)

### 2. Activar mod_rewrite y configurar los enlaces permanentes

Se activa el módulo (`sudo a2enmod rewrite` y reinicio). Después, en *Ajustes → Enlaces permanentes*, se elige **Nombre de la entrada** (`/%postname%/`):

![Enlaces permanentes: Nombre de la entrada](capturas/Apache_1.5_21_ej6_permalinks_nombre_entrada.png)

Las reglas de WordPress ([`wordpress.htaccess`](Apache_1.5/wordpress.htaccess)) envían a `index.php` cualquier petición que no sea un fichero (`!-f`) ni un directorio (`!-d`) real. Así WordPress interpreta la URL limpia:

```apache
RewriteEngine On
RewriteBase /
RewriteRule ^index\.php$ - [L]
RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule . /index.php [L]
```

Ahora las URLs son amigables y `?p=1` redirige a la nueva. Los enlaces antiguos con `/index.php/` y fecha dejan de funcionar, así que la estructura debe elegirse antes de publicar contenido:

![WordPress con mod_rewrite](capturas/Apache_1.5_22_ej6_con_rewrite.png)

![Entrada con URL amigable](capturas/Apache_1.5_23_ej6_url_amigable_navegador.png)

> **Nota sobre las capturas del panel:** las páginas de administración exigen iniciar sesión. Para capturarlas se descargó el HTML real con la sesión iniciada y se abrió en Firefox. El cambio de ajustes se hizo con el mismo formulario del panel (`options-permalink.php`, con su *nonce*).
