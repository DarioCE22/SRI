# Apache #1.8 - Autenticación Digest

[⬅ Volver al índice](../README.md)

La **autenticación Digest** (`mod_auth_digest`) funciona como la básica (ver [Apache #1.7](Apache_1.7.md)), pero **la contraseña nunca viaja por la red**:

1. El servidor responde `401` con un *reto*: el dominio (`realm`) y un `nonce`, un número aleatorio que cambia en cada reto.
2. El cliente calcula un hash MD5 que combina el usuario, el dominio, la contraseña, el `nonce` y la URL, y envía solo ese hash (`response`).
3. El servidor hace el mismo cálculo con el hash que tiene guardado y compara los resultados.

Documentación consultada: [mod_auth_digest](https://httpd.apache.org/docs/2.4/es/mod/mod_auth_digest.html), [htdigest](https://httpd.apache.org/docs/2.4/es/programs/htdigest.html) y el artículo de [unlugarenelmundo.es](https://blog.unlugarenelmundo.es/2010/03/18/autenticacion-en-apache-y-ii-digest-y-con-mysql/).

## Usuarios y dominios con htdigest

En Digest, cada usuario pertenece a un **dominio** (*realm*). El fichero se crea con `htdigest [-c] fichero dominio usuario` y cada línea tiene la forma `usuario:dominio:MD5(usuario:dominio:contraseña)`. La última orden de la captura calcula ese MD5 a mano y da el mismo valor que guarda el fichero.

| Usuario | Contraseña de prueba | Dominio |
| :--- | :--- | :--- |
| `ana` | `claveana` | `dominio1` |
| `luis` | `claveluis` | `dominio1` |
| `eva` | `claveeva` | `dominio2` |
| `pablo` | `clavepablo` | `dominio2` |

Los directorios `grupo1` y `grupo2` se crean en el host virtual por defecto (`/var/www/html`).

![Directorios y usuarios creados con htdigest](capturas/Apache_1.8_01_usuarios_htdigest.png)

## Configuración

Se activa el módulo con `a2enmod auth_digest`. La configuración está en `/etc/apache2/conf-available/apache-1.8.conf` ([`apache-1.8.conf`](Apache_1.8/apache-1.8.conf)):

- `AuthType Digest`.
- `AuthName`: es el **dominio**. Tiene que coincidir con el del fichero, así que en `grupo1` solo se pueden autenticar los usuarios de `dominio1` aunque el resto estén en el mismo fichero.
- `AuthDigestDomain`: las URL protegidas por ese dominio; el navegador reenvía las credenciales a todas ellas.
- `AuthDigestProvider file` + `AuthUserFile`: dónde están los usuarios.

> El enunciado dice que `grupo2` sea para los usuarios de `dominio1`. Entiendo que es una errata (si no, no haría falta `dominio2`), así que he configurado `grupo2` para `dominio2`.

![Configuración de la autenticación Digest](capturas/Apache_1.8_02_configuracion.png)

## Comprobación

Con el script [`prueba_digest.sh`](Apache_1.8/prueba_digest.sh) se prueba cada directorio con todos los usuarios (`curl --digest`). Cada directorio solo admite a los usuarios de su dominio:

![Prueba de acceso por dominios](capturas/Apache_1.8_03_prueba_dominios.png)

### Qué viaja por la red

Esta es la diferencia con la autenticación básica:

- En **Basic**, la cabecera `Authorization` lleva `usuario:clave` en Base64 y se decodifica directamente.
- En **Digest** solo se envía el `response`, un hash que depende del `nonce`. No sirve para sacar la contraseña y, como el `nonce` cambia, tampoco se puede reutilizar en otra petición.

![Cabeceras de la autenticación Digest frente a Basic](capturas/Apache_1.8_04_cabeceras_digest.png)

Al cancelar el diálogo, el navegador muestra la página 401:

![Página 401 en el navegador](capturas/Apache_1.8_05_navegador_401.png)

## Conclusión

- Digest es más segura que Basic porque no envía la contraseña, pero se basa en **MD5**, un algoritmo antiguo, y no cifra el contenido de las páginas.
- Hoy en día lo recomendable es usar autenticación básica sobre **HTTPS** ([Apache #1.10](Apache_1.10.md)), que cifra toda la comunicación.
- Los usuarios se pueden guardar en una base de datos en lugar de en un fichero ([Apache #1.9](Apache_1.9.md)).
