# Apache #1.1 - Directivas básicas

[⬅ Volver al índice](../README.md)

Para cada directiva indico **para qué sirve**, su **valor por defecto** y **dónde está definida** en Ubuntu 26.04 (Apache 2.4.66). Distingo dos valores:

- **Por defecto (Apache):** el que usa Apache si la directiva no aparece en ningún fichero.
- **En Ubuntu:** el que trae configurado el paquete `apache2`.

Las ubicaciones se han comprobado con `grep -rn` sobre `/etc/apache2/`.

## 1. Directivas de identificación

![grep de directivas de identificación](capturas/Apache_1.1_01_directivas_identificacion.png)

### ServerName
- **Uso:** nombre de host (y puerto) con el que se identifica el servidor. Se usa en las redirecciones que genera Apache y para elegir el VirtualHost por nombre.
- **Por defecto (Apache):** sin valor. Apache intenta deducirlo del nombre del equipo y, si no lo consigue, muestra el aviso `AH00558`.
- **En Ubuntu:** solo aparece comentado en `sites-available/000-default.conf` (`#ServerName www.example.com`). En la [Actividad 2.1](Actividad_2.1.md) se definió `ServerName localhost` en `conf-available/servername.conf`.

### ServerAdmin
- **Uso:** correo del administrador. Aparece en las páginas de error si `ServerSignature EMail` está activo.
- **Por defecto (Apache):** sin valor.
- **En Ubuntu:** `webmaster@localhost`, dentro de cada VirtualHost (`sites-available/000-default.conf`, `default-ssl.conf`).

### ServerTokens
- **Uso:** controla cuánta información sobre el servidor se envía en la cabecera `Server` (`Prod`, `Major`, `Minor`, `Min`, `OS`, `Full`).
- **Por defecto (Apache):** `Full`.
- **En Ubuntu:** `OS`, en `conf-available/security.conf` (en esta máquina se cambió a `Prod` en la Actividad 2.1).

## 2. Directivas de localización de ficheros

![grep de directivas de localización](capturas/Apache_1.1_02_directivas_localizacion.png)

### DocumentRoot
- **Uso:** directorio desde el que se sirven los documentos web.
- **Por defecto (Apache):** `/usr/local/apache2/htdocs` (instalación compilada desde el código fuente).
- **En Ubuntu:** `/var/www/html`, en `sites-available/000-default.conf`. Cada VirtualHost tiene el suyo (por ejemplo, `your_domain.conf` → `/var/www/your_domain`).

### ErrorLog
- **Uso:** fichero donde se registran los errores y los mensajes de diagnóstico.
- **Por defecto (Apache):** `logs/error_log` (relativo a `ServerRoot`; es el `DEFAULT_ERRORLOG` compilado).
- **En Ubuntu:** `${APACHE_LOG_DIR}/error.log`, es decir, `/var/log/apache2/error.log`. Se define en `apache2.conf` (línea 134) y se repite en cada VirtualHost. La variable `APACHE_LOG_DIR` está en `/etc/apache2/envvars`.

### CustomLog
- **Uso:** fichero y formato del registro de accesos (una línea por petición).
- **Por defecto (Apache):** no hay ninguno; si no se define, no se registran los accesos.
- **En Ubuntu:** `${APACHE_LOG_DIR}/access.log combined` en cada VirtualHost, y `other_vhosts_access.log vhost_combined` en `conf-available/other-vhosts-access-log.conf` para los hosts sin log propio.

### ServerRoot
- **Uso:** directorio base de la instalación. Las rutas relativas de la configuración se resuelven a partir de él.
- **Por defecto (Apache):** el valor compilado `HTTPD_ROOT`, que en Ubuntu es `/etc/apache2` (se comprueba con `apache2ctl -V`).
- **En Ubuntu:** aparece comentado en `apache2.conf` (línea 69: `#ServerRoot "/etc/apache2"`), porque ya coincide con el valor compilado.

## 3. Directivas de control de la conexión

Todas están en `/etc/apache2/apache2.conf`:

![grep de directivas de conexión y otras](capturas/Apache_1.1_03_directivas_conexion_otras.png)

| Directiva | Uso | Por defecto (Apache) | En Ubuntu |
| :--- | :--- | :--- | :--- |
| `Timeout` | Segundos que Apache espera durante la recepción o el envío antes de abortar la petición | `60` | `300` (línea 92) |
| `KeepAlive` | Activa las conexiones persistentes: varias peticiones por la misma conexión TCP | `On` | `On` (línea 98) |
| `MaxKeepAliveRequests` | Máximo de peticiones por conexión persistente (`0` = ilimitadas) | `100` | `100` (línea 105) |
| `KeepAliveTimeout` | Segundos que se espera la siguiente petición en una conexión persistente antes de cerrarla | `5` | `5` (línea 111) |

## 4. Otras directivas

### LogLevel
- **Uso:** nivel mínimo de gravedad de los mensajes que se escriben en el `ErrorLog`. De más a menos grave: `emerg`, `alert`, `crit`, `error`, `warn`, `notice`, `info`, `debug` y `trace1`–`trace8`. Se puede ajustar por módulo (`LogLevel info ssl:warn`).
- **Por defecto (Apache):** `warn`.
- **En Ubuntu:** `warn`, en `apache2.conf` (línea 143).

### LogFormat
- **Uso:** define el formato de una línea del registro de accesos y le da un alias, que luego usa `CustomLog`.
- **Por defecto (Apache):** `"%h %l %u %t \"%r\" %>s %b"` (formato *Common Log Format*).
- **En Ubuntu:** `apache2.conf` (líneas 212–216) define cinco alias: `vhost_combined`, `combined`, `common`, `referer` y `agent`.

Significado de los campos más usados:

| Campo | Significado |
| :--- | :--- |
| `%h` | IP del cliente |
| `%l` / `%u` | Identidad remota (identd) / usuario autenticado |
| `%t` | Fecha y hora |
| `%r` | Primera línea de la petición (`GET / HTTP/1.1`) |
| `%>s` | Código de estado final |
| `%O` / `%b` | Bytes enviados (con cabeceras / solo el cuerpo) |
| `%{Referer}i` / `%{User-Agent}i` | Cabeceras de la petición |
| `%v:%p` | VirtualHost y puerto |
