# Apache #1.7 - Autenticación básica

[⬅ Volver al índice](../README.md)

La **autenticación básica** (`AuthType Basic`) protege un directorio con usuario y contraseña:

1. El navegador pide la página y Apache responde `401 Unauthorized` con la cabecera `WWW-Authenticate: Basic realm="..."`.
2. El navegador muestra el diálogo de usuario/contraseña y repite la petición con la cabecera `Authorization: Basic <usuario:clave en Base64>`.
3. Apache comprueba las credenciales en el fichero de contraseñas y decide con `Require` si el usuario tiene permiso.

Documentación consultada: [Autenticación y autorización (Apache 2.4)](https://httpd.apache.org/docs/2.4/es/howto/auth.html) y [`Satisfy` en mod_access_compat](https://httpd.apache.org/docs/2.4/es/mod/mod_access_compat.html#satisfy).

## Ejercicios 1 a 4: usuarios, grupos y directorios

- **Usuarios:** se crean con `htpasswd`. La opción `-c` crea el fichero (solo con el primer usuario; si se usa después, lo sobrescribe) y `-B` guarda la contraseña con bcrypt. Las contraseñas de prueba son `clave1` … `clave5`.
- **Grupos:** son un fichero de texto con el formato `grupo: usuario usuario ...` ([`htgroup`](Apache_1.7/htgroup)). Los usa el módulo `authz_groupfile`, que hay que activar con `a2enmod`.
- Los dos ficheros se guardan en `/etc/apache2/auth/`, **fuera del `DocumentRoot`**, para que no se puedan descargar desde la web. Solo `root` y el grupo `www-data` (Apache) los pueden leer.

![Usuarios, grupos y directorios privado1 y privado2](capturas/Apache_1.7_01_usuarios_grupos.png)

La configuración está en `/etc/apache2/conf-available/apache-1.7.conf` (activada con `a2enconf apache-1.7`):

- **privado1:** `Require valid-user` → cualquier usuario del fichero de contraseñas.
- **privado2:** `Require group grupo1` → solo `usuario1` y `usuario2`. Además, para el ejercicio 6, solo admite conexiones desde localhost (`Allow from 127.0.0.1 ::1`).

![Configuración de privado1 y privado2](capturas/Apache_1.7_02_configuracion.png)

### Prueba de privado1

Para probar todos los casos he usado el script [`prueba_auth.sh`](Apache_1.7/prueba_auth.sh). Pide la ruta desde el propio servidor (`127.0.0.1`) y desde otro equipo (`10.3.0.100`, simulado con una IP extra y `curl --interface`, como en la [Apache #1.3](Apache_1.3.md)), sin usuario, con un usuario de cada grupo y con una contraseña incorrecta.

En `privado1` entra cualquier usuario válido desde cualquier IP. La captura también muestra el problema de la autenticación básica: la cabecera `Authorization` solo va **codificada en Base64, no cifrada**, y se decodifica con `base64 -d`. Por eso solo se debe usar sobre HTTPS (ver [Apache #1.10](Apache_1.10.md)).

![Prueba de privado1](capturas/Apache_1.7_03_privado1.png)

Si en el diálogo se pulsa *Cancelar*, el navegador muestra el cuerpo de la respuesta 401:

![Página 401 en el navegador](capturas/Apache_1.7_07_navegador_401.png)

## Ejercicios 5 y 6: la directiva Satisfy

En `privado2` hay dos tipos de control a la vez:

- **Por host** (`Order`/`Deny`/`Allow`): solo desde localhost.
- **Por usuario** (`Require group grupo1`): solo usuarios del grupo1.

`Satisfy` decide cómo se combinan:

| | `Satisfy All` (por defecto) | `Satisfy Any` |
| :--- | :--- | :--- |
| Significado | Hay que cumplir **las dos** condiciones | Basta con cumplir **una** |
| Desde localhost | Pide contraseña; solo entra el grupo1 | Entra sin contraseña |
| Desde otra IP | `403` siempre, aunque el usuario sea correcto | Pide contraseña; entra el grupo1 |

### Satisfy All

Desde fuera no se llega a pedir la contraseña: la IP ya está denegada y la respuesta es `403`. Desde localhost, `usuario3` (grupo2) recibe `401` y no `403`. Apache vuelve a pedir credenciales porque el usuario existe pero no está autorizado, así que el navegador volvería a mostrar el diálogo.

![privado2 con Satisfy All](capturas/Apache_1.7_04_privado2_satisfy_all.png)

### Satisfy Any

Desde localhost se entra **sin contraseña** (incluso con una clave mala, porque la petición ya cumple la condición de la IP). Desde otra IP hay que identificarse como usuario del grupo1.

![privado2 con Satisfy Any](capturas/Apache_1.7_05_privado2_satisfy_any.png)

### Equivalente en Apache 2.4: RequireAll y RequireAny

`Order`, `Allow` y `Satisfy` son de Apache 2.2 y en 2.4 solo funcionan gracias a `mod_access_compat`. En 2.4 se escribe con contenedores de `Require`:

- `Satisfy All` → `<RequireAll>`
- `Satisfy Any` → `<RequireAny>`
- `Allow from 127.0.0.1 ::1` → `Require local`

Los resultados son idénticos a los anteriores:

![RequireAll y RequireAny](capturas/Apache_1.7_06_require_all_any.png)

Configuración final (sintaxis 2.4): [`apache-1.7.conf`](Apache_1.7/apache-1.7.conf). Versión con `Satisfy`: [`apache-1.7-access_compat.conf`](Apache_1.7/apache-1.7-access_compat.conf).

## Conclusión

- `Require valid-user` admite a cualquier usuario del fichero; `Require user` y `Require group` restringen a usuarios o grupos concretos.
- `Satisfy All` / `<RequireAll>` es lo más restrictivo; `Satisfy Any` / `<RequireAny>` sirve, por ejemplo, para que la red interna entre sin contraseña y desde fuera se pida.
- La autenticación básica envía la contraseña en claro (Base64). La [Apache #1.8](Apache_1.8.md) (Digest) evita enviarla y la [Apache #1.10](Apache_1.10.md) (HTTPS) cifra toda la comunicación.
