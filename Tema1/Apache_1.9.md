# Apache #1.9 - Autenticación con MySQL (mod_authn_dbd)

[⬅ Volver al índice](../README.md)

En las actividades [#1.7](Apache_1.7.md) y [#1.8](Apache_1.8.md) los usuarios estaban en ficheros de texto. Con **`mod_authn_dbd`** se guardan en una **base de datos**: Apache hace una consulta SQL para obtener el hash de la contraseña de cada usuario. Así los usuarios se gestionan desde la BD (por ejemplo, desde la aplicación web) sin tocar Apache.

- **`mod_dbd`**: gestiona un *pool* de conexiones a la base de datos.
- **`mod_authn_dbd`**: proveedor de autenticación que usa esas conexiones.

Documentación consultada: [mod_dbd](https://httpd.apache.org/docs/2.4/mod/mod_dbd.html) y los artículos de [HowtoForge](https://www.howtoforge.com/tutorial/password-protect-directories-with-mod_authn_dbd-mysql-on-apache-debian-jessie/) y [Rapid7](https://www.rapid7.com/blog/post/2017/10/04/how-to-password-protect-apache-directories-with-mod_authn_dbd-and-mysql-on-ubuntu-linux/).

## 1. Driver y módulos

Apache accede a la BD a través de la librería APR, que necesita el driver de MySQL (`libaprutil1-dbd-mysql`). Después se activan los dos módulos.

![Instalación del driver y activación de los módulos](capturas/Apache_1.9_01_instalacion_modulos.png)

## 2. Base de datos

Script: [`apache_auth.sql`](Apache_1.9/apache_auth.sql).

- Base de datos `apache_auth` con la tabla `usuarios (usuario, clave)`.
- Las contraseñas se guardan como **hash bcrypt**, generado con `htpasswd -nbB`. `mod_authn_dbd` admite los mismos formatos que `htpasswd`, así que nunca se guardan en claro.
- Apache se conecta con un usuario de MySQL propio, `apache`, que solo tiene permiso **`SELECT`** sobre esa base de datos (como recomienda el artículo de DigitalOcean sobre usuarios y permisos de MySQL). Si alguien consiguiera su contraseña, no podría modificar los usuarios: la última orden de la captura intenta un `DELETE` y MySQL lo rechaza.

![Base de datos, tabla y usuario de MySQL](capturas/Apache_1.9_02_base_datos.png)

## 3. Configuración de Apache

Fichero `/etc/apache2/conf-available/apache-1.9.conf` ([`apache-1.9.conf`](Apache_1.9/apache-1.9.conf)):

| Directiva | Función |
| :--- | :--- |
| `DBDriver mysql` | Driver de base de datos |
| `DBDParams` | Datos de conexión: servidor, BD, usuario y contraseña |
| `DBDMin`, `DBDKeep`, `DBDMax`, `DBDExptime` | Tamaño del pool de conexiones y tiempo que se mantienen abiertas |
| `AuthBasicProvider dbd` | Los usuarios se comprueban en la BD en lugar de en un fichero |
| `AuthDBDUserPWQuery` | Consulta que devuelve el hash de la contraseña; `%s` es el usuario (Apache lo pasa como parámetro, sin riesgo de inyección SQL) |

Como el fichero contiene la contraseña de MySQL, tiene permisos `640` y propietario `root`, para que solo lo pueda leer root. Apache lo lee al arrancar, antes de pasar a `www-data`.

![Configuración de mod_authn_dbd](capturas/Apache_1.9_03_configuracion.png)

## 4. Comprobación

- Los usuarios de la tabla entran (`200`). Sin usuario, con una contraseña incorrecta o con un usuario que no existe, la respuesta es `401`.
- Un usuario nuevo (`alumno3`) se da de alta con un simple `INSERT` y puede entrar **en el momento**, sin recargar Apache.
- En la lista de procesos de MySQL se ven las conexiones del pool que mantiene Apache.

![Comprobación de la autenticación con MySQL](capturas/Apache_1.9_04_comprobacion.png)

## Conclusión

- Guardar los usuarios en una base de datos es la opción adecuada cuando hay muchos usuarios o cuando los gestiona una aplicación (altas, bajas, cambios de contraseña).
- El usuario de MySQL que usa Apache solo debe tener permiso de lectura, y las contraseñas deben guardarse con hash.
- Como en la #1.7, el tipo de autenticación es Basic, así que debe usarse sobre HTTPS ([Apache #1.10](Apache_1.10.md)).
