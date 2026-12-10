# Actividad 0.4 - Uso de cURL

[⬅ Volver al índice](../README.md)

## ¿Qué es cURL?

**cURL** (*Client URL*) es una herramienta de línea de comandos, y también una librería (`libcurl`), para transferir datos con URLs. Admite muchos protocolos (HTTP, HTTPS, FTP, SFTP, SMTP, IMAP...). Sirve para probar servidores web y APIs, descargar ficheros y automatizar peticiones en scripts sin usar un navegador.

Opciones más usadas:

| Opción | Función |
| :--- | :--- |
| `-I` / `--head` | Petición HEAD: muestra solo las cabeceras |
| `-v` / `--verbose` | Muestra la petición y la respuesta completas |
| `-s` / `--silent` | Oculta la barra de progreso y los mensajes |
| `-o fichero` / `-O` | Guarda la respuesta con el nombre indicado / con el nombre remoto |
| `-L` / `--location` | Sigue las redirecciones (3xx) |
| `-X MÉTODO` | Usa el método HTTP indicado (POST, PUT, DELETE...) |
| `-d datos` | Envía datos en el cuerpo de la petición |
| `-H "Cabecera: valor"` | Añade una cabecera a la petición |
| `-w formato` | Muestra datos de la transferencia (código, tiempo, tamaño...) |

## Ejemplo 1: Obtener el código HTML de una página (GET)

Petición GET básica. El HTML se muestra por la salida estándar; aquí se limita a 15 líneas con `head`:

![curl GET](capturas/Actividad_0.4_01_curl_get.png)

## Ejemplo 2: Mostrar solo las cabeceras de respuesta (-I)

Sirve para ver el código de estado, el servidor y el tipo de contenido sin descargar el cuerpo. Se ve un `200 OK` y un `404 Not Found`:

![curl -I](capturas/Actividad_0.4_02_curl_cabeceras.png)

## Ejemplo 3: Descargar y guardar ficheros (-o / -O)

`-o` guarda la respuesta con el nombre que elijamos. `-O` usa el nombre del fichero remoto. Con `file` se comprueba que son un HTML y una imagen PNG:

![curl -o y -O](capturas/Actividad_0.4_03_curl_descargar.png)

## Ejemplo 4: Seguir redirecciones (-L)

`http://github.com` responde con un `301` a la versión HTTPS. Sin `-L`, curl se queda en la redirección; con `-L` la sigue hasta el `200` final:

![curl -L](capturas/Actividad_0.4_04_curl_redirecciones.png)

## Ejemplo 5: Enviar datos por POST (-X POST -d)

Se simula el envío de un formulario y de un JSON a un script PHP del Apache local (`/var/www/html/curl/post.php`) que devuelve lo que recibe:

![curl POST](capturas/Actividad_0.4_05_curl_post.png)

## Ejemplo 6: Mostrar datos de la transferencia (-w)

Con `-w` se obtienen solo los datos que interesan: código de estado, tipo de contenido, tamaño y tiempo de respuesta. Es muy útil en scripts de monitorización:

![curl -w](capturas/Actividad_0.4_06_curl_formato_salida.png)
