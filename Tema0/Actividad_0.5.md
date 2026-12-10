# Actividad 0.5 - Servidores web ligeros con Python

[⬅ Volver al índice](../README.md)

He ejecutado los tres ejemplos con **Python 3.14.4** en la máquina virtual. Los ficheros usados están en la carpeta [`Actividad_0.5/`](Actividad_0.5/):

| Ejemplo | Fichero | Origen |
| :--- | :--- | :--- |
| 1 | [`ejemplo1/index.html`](Actividad_0.5/ejemplo1/index.html) | Módulo estándar [`http.server`](https://docs.python.org/3/library/http.server.html) |
| 2 | [`ejemplo2/simple_http_server.py`](Actividad_0.5/ejemplo2/simple_http_server.py) | [freelamb/simple_http_server](https://github.com/freelamb/simple_http_server) (licencia MIT) |
| 3 | [`ejemplo3/dummy_server.py`](Actividad_0.5/ejemplo3/dummy_server.py) | [Gist de kabinpokhrel](https://gist.github.com/kabinpokhrel/6fd1275603e9d5f1e284be717cbd1bff) |

Los tres servidores escuchan en el puerto **8000** y se paran con `Ctrl+C`.

## Ejemplo 1: Simple Web Server (`python3 -m http.server`)

El módulo `http.server` sirve el directorio actual sin escribir código. En la terminal aparece el registro de cada petición: un `GET` (200), un `HEAD` (200) y un recurso inexistente (404):

![Ejemplo 1 - terminal](capturas/Actividad_0.5_01_ejemplo1_terminal.png)

Página servida en `http://localhost:8000`:

![Ejemplo 1 - navegador](capturas/Actividad_0.5_02_ejemplo1_navegador.png)

## Ejemplo 2: HTTP server con subida de ficheros (`simple_http_server.py`)

Este servidor amplía `BaseHTTPRequestHandler`. Además de servir ficheros, muestra el listado del directorio con un **formulario para subir ficheros** (`POST multipart/form-data`) y atiende varias peticiones a la vez (`ThreadingHTTPServer`). Por seguridad escucha solo en `127.0.0.1`.

En la terminal se ven el arranque, el `GET` del navegador, la subida de un fichero con `curl -F` (POST) y el fichero nuevo en el directorio:

![Ejemplo 2 - terminal](capturas/Actividad_0.5_03_ejemplo2_terminal.png)

Listado del directorio con el formulario de subida, antes de subir el fichero:

![Ejemplo 2 - listado y formulario](capturas/Actividad_0.5_04_ejemplo2_listado.png)

Después de la subida, `subida_prueba.txt` aparece en el listado:

![Ejemplo 2 - fichero subido](capturas/Actividad_0.5_05_ejemplo2_fichero_subido.png)

## Ejemplo 3: Dummy Web Server (`dummy_server.py`)

Es el servidor más sencillo hecho a mano: un `socketserver.TCPServer` con el manejador `SimpleHTTPRequestHandler`, que sirve el directorio actual en el puerto 8000:

![Ejemplo 3 - terminal](capturas/Actividad_0.5_06_ejemplo3_terminal.png)

![Ejemplo 3 - navegador](capturas/Actividad_0.5_07_ejemplo3_navegador.png)

El script captura `OSError` para avisar si el puerto está ocupado. Para comprobarlo se lanza una segunda instancia mientras la primera sigue en marcha:

![Ejemplo 3 - puerto ocupado](capturas/Actividad_0.5_08_ejemplo3_puerto_ocupado.png)

> **Observación:** `TCPServer` no activa `allow_reuse_address`. Por eso, al parar un servidor, el puerto queda unos segundos en estado `TIME_WAIT` y el script tampoco puede arrancar. `http.server` (ejemplo 1) sí reutiliza la dirección y puede volver a arrancar al momento.

## Repositorio en GitHub

La segunda parte de la actividad es este mismo repositorio: tiene una carpeta por tema y un [`README.md`](../README.md) que enlaza cada ejercicio con una breve descripción.
