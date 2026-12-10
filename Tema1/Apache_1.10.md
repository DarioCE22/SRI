# Apache #1.10 - HTTPS con SSL/TLS

[⬅ Volver al índice](../README.md)

## Cifrado asimétrico y certificados

HTTPS es HTTP dentro de una conexión **TLS** (el sucesor de SSL), que se basa en el **cifrado asimétrico**:

- Cada parte tiene una **clave pública**, que puede conocer cualquiera, y una **clave privada**, que solo conoce su dueño.
- Lo que se cifra con la clave pública solo se descifra con la privada. Así el cliente puede acordar con el servidor una clave de sesión que nadie más puede leer. El resto de la comunicación se cifra con esa clave mediante cifrado simétrico, que es más rápido.
- El **certificado** une la clave pública del servidor con su nombre de dominio. Lo firma una **autoridad de certificación (CA)** en la que confía el navegador. Si lo firma el propio servidor (**autofirmado**), la comunicación va igual de cifrada, pero el navegador no puede comprobar que el servidor es quien dice ser y muestra un aviso.

Documentación seguida: [Práctica 1.4: certificado autofirmado](https://josejuansanchez.org/iaw/practica-01-04/index.html), [HTTPS con Let's Encrypt y Certbot](https://josejuansanchez.org/iaw/practica-https/index.html) y el tutorial de [DigitalOcean](https://www.digitalocean.com/community/tutorials/how-to-create-a-self-signed-ssl-certificate-for-apache-in-ubuntu-20-04-es).

> **Entorno:** el enunciado pide hacer la práctica en una instancia EC2 de AWS con IP pública.
> - La **parte 1** (certificado autofirmado) funciona igual en cualquier servidor Ubuntu, así que la he hecho y probado en la máquina virtual, con el dominio local `practica-https.local`.
> - La **parte 2** (Let's Encrypt) necesita que el dominio sea accesible desde Internet, porque Let's Encrypt se conecta a él para comprobar que es nuestro. En la máquina virtual no se puede hacer: dejo el procedimiento y el script preparados para ejecutarlos en la instancia EC2.

## Parte 1: certificado autofirmado con OpenSSL

### Creación del certificado

Con el script [`crear_certificado.sh`](Apache_1.10/crear_certificado.sh) el certificado se crea sin preguntas (apartado 1.3 de la práctica):

| Opción de `openssl req` | Función |
| :--- | :--- |
| `-x509` | Crea un certificado autofirmado en lugar de una solicitud (CSR) para una CA |
| `-nodes` | La clave privada no lleva contraseña, para que Apache arranque sin pedirla |
| `-days 365` | Validez de un año |
| `-newkey rsa:2048` | Genera a la vez una clave privada RSA de 2048 bits |
| `-keyout` / `-out` | Dónde se guardan la clave privada y el certificado |
| `-subj` | Datos del certificado: país, provincia, organización y **CN** (el dominio) |
| `-addext subjectAltName` | Añadido por mí: los navegadores y `curl` actuales comprueban el dominio en este campo, no en el CN |

La clave privada queda en `/etc/ssl/private/` con permisos `600` (solo root). Con `openssl x509` se consultan el sujeto, las fechas de validez y el emisor, que en un certificado autofirmado coincide con el sujeto.

![Creación y consulta del certificado autofirmado](capturas/Apache_1.10_01_crear_certificado.png)

### VirtualHost con SSL y redirección de HTTP a HTTPS

La práctica modifica `000-default.conf` y `default-ssl.conf`, pero eso redirigiría a HTTPS todos los ejercicios anteriores del servidor. Por eso he creado un sitio propio, [`practica-https.conf`](Apache_1.10/practica-https.conf), con las mismas directivas:

- **VirtualHost `*:443`:** `SSLEngine on` activa TLS; `SSLCertificateFile` y `SSLCertificateKeyFile` indican el certificado y su clave privada.
- **VirtualHost `*:80`:** con `mod_rewrite`, si la petición no es HTTPS (`%{HTTPS} off`), redirige con un `301` a `https://` + el mismo host y la misma URL.

Después se activan el sitio y los módulos `ssl` y `rewrite`, se añade el dominio a `/etc/hosts` y se reinicia Apache, que pasa a escuchar en el puerto 443. En AWS, además, hay que abrir el puerto 443 en el grupo de seguridad de la instancia (paso 7).

![VirtualHost SSL, módulos y puerto 443](capturas/Apache_1.10_02_virtualhost_ssl.png)

### Comprobación

- `http://` responde `301` hacia la misma URL en `https://`, conservando la ruta y los parámetros.
- `curl` rechaza la conexión (error 60, *self-signed certificate*) porque ninguna CA de confianza ha firmado el certificado. Es lo mismo que hace el navegador al mostrar el aviso *"Advertencia: riesgo potencial de seguridad"*.
- Si se le indica que confíe en ese certificado concreto (`--cacert`), la conexión se valida y se recibe la página.
- `openssl s_client` muestra la conexión: **TLS 1.3** con cifrado `TLS_AES_256_GCM_SHA384`, el certificado que presenta Apache y el código de verificación 18 (*self-signed*).

![Comprobación de HTTPS con curl y openssl](capturas/Apache_1.10_03_comprobacion_curl.png)

Página obtenida por HTTPS validando el certificado (descargada con `curl --cacert` y mostrada en Firefox):

![Página servida por HTTPS](capturas/Apache_1.10_04_navegador_https.png)

## Parte 2: certificado de Let's Encrypt con Certbot (en AWS)

**Let's Encrypt** es una CA gratuita en la que confían todos los navegadores, así que su certificado no produce avisos. **Certbot** es el cliente que lo solicita mediante el protocolo ACME:

1. Certbot pide un certificado para el dominio.
2. Let's Encrypt le pide que publique un fichero de prueba y lo descarga desde Internet por `http://<dominio>/.well-known/acme-challenge/...`.
3. Si lo encuentra, el dominio queda verificado y emite el certificado, válido durante 90 días.

Por eso este paso requiere una IP pública y un dominio real.

Pasos en la instancia EC2:

1. Crear la instancia (Ubuntu Server) con los puertos SSH, HTTP y HTTPS abiertos en el grupo de seguridad, y asignarle una **IP elástica**.
2. Registrarse en [no-ip](https://www.noip.com/) y crear un dominio (por ejemplo `midominio.ddns.net`) que apunte a la IP elástica. Se comprueba con `dig +short midominio.ddns.net`.
3. Instalar la pila LAMP y ejecutar el script [`certbot_letsencrypt.sh`](Apache_1.10/certbot_letsencrypt.sh), que:
   - instala Certbot con `snap`;
   - ejecuta `certbot --apache`, que obtiene el certificado y configura Apache (VirtualHost 443 y redirección desde el 80);
   - comprueba el temporizador de renovación automática y simula una renovación con `certbot renew --dry-run`.
4. Comprobar en el navegador que el sitio carga con el candado y sin avisos, y que el certificado lo emite *Let's Encrypt*.

> Esta parte **no se ha ejecutado** porque necesita una cuenta de AWS y un dominio en no-ip. El script queda preparado, con el email y el dominio como variables.

## Conclusión

- Un certificado autofirmado cifra la comunicación igual que uno de una CA, pero no demuestra la identidad del servidor. Sirve para pruebas o redes internas, no para webs públicas.
- Let's Encrypt resuelve eso gratis y Certbot automatiza la obtención, la configuración de Apache y la renovación.
- Con HTTPS, la autenticación básica de las actividades [#1.7](Apache_1.7.md) y [#1.9](Apache_1.9.md) deja de enviar la contraseña en claro, porque todo viaja cifrado.
