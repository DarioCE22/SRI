# Apache #1.2 - Directivas de bloque, módulos y .htaccess

[⬅ Volver al índice](../README.md)

Los ejemplos de esta actividad salen de la configuración real de Apache en Ubuntu o se han probado en la máquina virtual (fichero `/etc/apache2/conf-available/apache-1.2.conf`).

## 1. `<IfModule>`

**Para qué sirve:** es un bloque condicional. Las directivas que contiene solo se aplican si el módulo indicado está cargado. Con `!` se invierte la condición (`<IfModule !mod_ssl.c>`). Así un fichero de configuración no da error aunque falte un módulo.

**Ejemplo** (`/etc/apache2/ports.conf`): solo escucha en el 443 si está cargado `mod_ssl`:

```apache
<IfModule ssl_module>
    Listen 443
</IfModule>
```

## 2. `LoadModule`

**Para qué sirve:** carga un módulo dinámico (`.so`) para añadir funciones a Apache. Sintaxis: `LoadModule <identificador> <ruta>`. En Ubuntu cada módulo tiene un `.load` en `mods-available/`. `a2enmod` y `a2dismod` crean o quitan el enlace en `mods-enabled/`.

**Ejemplo** (`/etc/apache2/mods-available/userdir.load`):

```apache
LoadModule userdir_module /usr/lib/apache2/modules/mod_userdir.so
```

## 3. `Include` / `IncludeOptional`

**Para qué sirve:** inserta el contenido de otros ficheros de configuración y admite comodines. Con `Include`, si el fichero no existe, se produce un error. `IncludeOptional` lo ignora sin error. Gracias a ella la configuración de Ubuntu está repartida en módulos, `conf` y sitios.

**Ejemplo** (`/etc/apache2/apache2.conf`):

```apache
IncludeOptional mods-enabled/*.load
IncludeOptional mods-enabled/*.conf
Include ports.conf
IncludeOptional conf-enabled/*.conf
IncludeOptional sites-enabled/*.conf
```

![IfModule, LoadModule e Include en la configuración real](capturas/Apache_1.2_01_ifmodule_loadmodule_include.png)

## 4. `<Directory>`

**Para qué sirve:** aplica directivas a un **directorio del disco** y a sus subdirectorios. Se indica con la ruta absoluta y admite comodines; con `<DirectoryMatch>` se usan expresiones regulares.

**Ejemplo** (`/etc/apache2/apache2.conf`): se deniega todo el sistema de ficheros y después se abren solo los directorios necesarios:

```apache
<Directory />
    Options FollowSymLinks
    AllowOverride None
    Require all denied
</Directory>

<Directory /var/www/>
    Options FollowSymLinks
    AllowOverride None
    Require all granted
</Directory>
```

## 5. `<Files>`

**Para qué sirve:** aplica directivas según el **nombre del fichero**, en cualquier directorio. Admite comodines; con `<FilesMatch>` se usan expresiones regulares.

**Ejemplo probado:** bloquear las copias de seguridad `.bak` que se hayan quedado en el `DocumentRoot`:

```apache
<Files "*.bak">
    Require all denied
</Files>
```

## 6. `<Location>`

**Para qué sirve:** aplica directivas según la **URL** pedida, exista o no en el disco. Se usa sobre todo para contenido que genera un módulo (`server-status`, `server-info`, proxys...). Para limitar el acceso a ficheros se prefiere `<Directory>`, porque una misma ruta puede tener varias URLs.

**Ejemplo probado:** publicar el estado del servidor (`mod_status`) en `/estado-servidor`, solo para peticiones locales:

```apache
<Location "/estado-servidor">
    SetHandler server-status
    Require local
</Location>
```

![Pruebas de Files y Location](capturas/Apache_1.2_03_files_location.png)

## 7. `<VirtualHost>`

**Para qué sirve:** agrupa la configuración de **un sitio web** (dominio, `DocumentRoot`, logs...). Así un mismo Apache puede alojar varias webs, diferenciadas por nombre (`ServerName`/`ServerAlias`), por IP o por puerto.

**Ejemplo** (`/etc/apache2/sites-available/your_domain.conf`, de la [Actividad 1](Actividad_1_LAMP.md)):

```apache
<VirtualHost *:80>
    ServerName your_domain
    ServerAlias www.your_domain
    DocumentRoot /var/www/your_domain
    ErrorLog ${APACHE_LOG_DIR}/error.log
    CustomLog ${APACHE_LOG_DIR}/access.log combined
</VirtualHost>
```

Con `apache2ctl -S` se ven los VirtualHost activos:

![Directory y VirtualHost](capturas/Apache_1.2_02_directory_virtualhost.png)

## 8. ¿Qué son los ficheros .htaccess?

Son ficheros de **configuración por directorio**. Se colocan dentro de una carpeta del sitio y afectan a esa carpeta y a sus subcarpetas:

- **No requieren reiniciar Apache:** se leen en cada petición.
- Permiten que un usuario sin acceso a `/etc/apache2` (por ejemplo, en un hosting compartido) configure su parte de la web: redirecciones, `mod_rewrite`, autenticación, páginas de error, `DirectoryIndex`...
- Solo funcionan si `AllowOverride` lo permite en el `<Directory>` correspondiente. El valor `None` (el de Ubuntu para `/var/www/`) los ignora. `All` permite todo. También se pueden permitir grupos concretos: `AuthConfig`, `FileInfo`, `Indexes`, `Limit`, `Options`.
- **Inconveniente:** penalizan el rendimiento, porque Apache busca `.htaccess` en cada directorio de la ruta en cada petición. Si se tiene acceso a la configuración principal, es mejor poner las directivas en un `<Directory>`.

**Ejemplo probado:** un `.htaccess` con `DirectoryIndex bienvenida.html` funciona con `AllowOverride Indexes`. Con `AllowOverride None` Apache lo ignora y devuelve 403, porque la carpeta no tiene `index.html`:

![Prueba de .htaccess y AllowOverride](capturas/Apache_1.2_04_htaccess.png)
