# Actividad 0.3 - Peticiones HTTP con Telnet

[⬅ Volver al índice](../README.md)

He reproducido los ejemplos del artículo *"Ejemplo peticiones y respuestas telnet por el puerto 80"* (profesordeinformatica.com) contra un servidor externo y contra el **Apache 2.4 local** de la máquina virtual.

**Procedimiento:** se abre la conexión TCP con `telnet <servidor> 80` y se escribe la petición a mano:

1. La línea de petición: `MÉTODO /ruta HTTP/1.1`.
2. La cabecera `Host:`, obligatoria en HTTP/1.1.
3. **Una línea en blanco** (pulsar Enter dos veces) para indicar el final de la petición.

## Prueba 1: Petición GET a un servidor externo

`GET` a `www.profesordeinformatica.com`. Actualmente el servidor ya no sirve la web por HTTP: responde **`301 Moved Permanently`** con la cabecera `Location`, que indica la nueva dirección (HTTPS):

![GET con telnet a un servidor externo](capturas/Actividad_0.3_01_telnet_get_externo.png)

## Prueba 2: Petición HEAD a localhost

`HEAD` devuelve solo las cabeceras de la respuesta (`200 OK`, `Server`, `Content-Length`, `Content-Type`...), sin el cuerpo HTML:

![HEAD con telnet a localhost](capturas/Actividad_0.3_02_telnet_head_localhost.png)

## Prueba 3: Métodos permitidos con OPTIONS

`OPTIONS` pide al servidor la lista de métodos que admite. Aparece en la cabecera `Allow: GET,POST,OPTIONS,HEAD`:

![OPTIONS con telnet a localhost](capturas/Actividad_0.3_03_telnet_options_localhost.png)

## Prueba 4: Provocar un error 404 Not Found

Al pedir un recurso que no existe, Apache responde **`404 Not Found`** con su página de error. Al final de esa página aparece la firma del servidor (`ServerSignature`):

![Error 404 con telnet](capturas/Actividad_0.3_04_telnet_error_404.png)

## Prueba 5: Alternativa con netcat (nc)

El artículo también propone `nc`, que abre una conexión TCP igual que telnet. Con `Connection: close` el servidor cierra la conexión nada más enviar la respuesta:

![Petición GET con nc](capturas/Actividad_0.3_05_nc_get_localhost.png)
