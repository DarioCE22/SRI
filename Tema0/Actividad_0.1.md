# Actividad 0.1 - Introducción a HTTP

[⬅ Volver al índice](../README.md)

## 1. ¿Quién, dónde y cuándo se crea el primer servidor web?

El primer servidor web lo creó **Tim Berners-Lee** en el **CERN** (Ginebra, Suiza) en **1990**. Funcionaba en un ordenador **NeXT** con el programa **CERN httpd**. Junto a él, Berners-Lee desarrolló el primer navegador (*WorldWideWeb*), el lenguaje **HTML** y el protocolo **HTTP**. La primera web (`info.cern.ch`) se publicó en 1991.

## 2. ¿Qué es la pila de protocolos usados por HTTP?

Es el conjunto de protocolos, organizados por capas, sobre los que viaja HTTP. Cada capa ofrece un servicio a la capa superior:

| Capa (modelo TCP/IP) | Protocolo | Función |
| :--- | :--- | :--- |
| Aplicación | **HTTP** / HTTPS (HTTP + TLS) | Define el formato de las peticiones y respuestas |
| Transporte | **TCP** (QUIC/UDP en HTTP/3) | Conexión fiable y ordenada entre puertos (80 / 443) |
| Internet | **IP** | Direccionamiento y encaminamiento de paquetes |
| Acceso a red | Ethernet, Wi-Fi... | Transmisión física de las tramas |

## 3. ¿Componentes de una URL?

Ejemplo: `https://www.ejemplo.com:8080/tienda/productos.php?categoria=redes&id=5#detalles`

| Componente | Valor del ejemplo | Descripción |
| :--- | :--- | :--- |
| Esquema | `https` | Protocolo de acceso |
| Host | `www.ejemplo.com` | Nombre de dominio (FQDN) o IP del servidor |
| Puerto | `8080` | Opcional; por defecto 80 (http) o 443 (https) |
| Ruta | `/tienda/productos.php` | Ubicación del recurso dentro del servidor |
| Query string | `categoria=redes&id=5` | Parámetros `clave=valor` separados por `&` |
| Fragmento | `detalles` | Sección dentro del documento; no se envía al servidor |

## 4. ¿Pasos en la recuperación de una página web mediante HTTP?

1. El usuario escribe la URL en el navegador.
2. **Resolución DNS**: el nombre de dominio se traduce a una dirección IP.
3. **Conexión TCP** con el servidor (saludo en tres pasos) en el puerto 80/443. Si es HTTPS, después se negocia TLS.
4. El navegador envía la **petición HTTP** (*request*): método, ruta, versión y cabeceras (`Host`, `User-Agent`...).
5. El servidor procesa la petición y devuelve la **respuesta HTTP** (*response*): código de estado, cabeceras (`Content-Type`, `Content-Length`...) y cuerpo.
6. El navegador interpreta el HTML y pide los recursos que enlaza (CSS, JS, imágenes), normalmente por la misma conexión (*keep-alive*).
7. Se renderiza la página y la conexión se cierra o se reutiliza.

Los pasos 4 y 5 se pueden ver en una petición real al servidor Apache de la máquina virtual con `curl -v`. Las líneas con `>` son la petición y las líneas con `<` son la respuesta:

![Petición y respuesta HTTP vistas con curl -v](capturas/Actividad_0.1_01_peticion_respuesta_http.png)

## 5. Diferencia entre páginas dinámicas y estáticas

| | Página estática | Página dinámica |
| :--- | :--- | :--- |
| Contenido | Fichero fijo guardado en el servidor (`.html`, `.css`, imágenes) | Se genera en el momento de cada petición |
| Procesamiento | El servidor solo lee el fichero y lo envía | Un lenguaje de servidor (PHP, Python...) ejecuta código y puede consultar una base de datos |
| Resultado | Todos los usuarios ven lo mismo | Cambia según el usuario, los parámetros, la hora... |
| Ejemplo | `index.html` | `info.php`, una tienda online, un foro |

## 6. ¿Cómo usar telnet para acceder a un servidor web?

Se abre una conexión TCP al puerto 80 y se escribe la petición HTTP a mano, terminada con una línea en blanco:

```
telnet localhost 80
GET / HTTP/1.1
Host: localhost

```

La práctica completa está en la [Actividad 0.3](Actividad_0.3.md).

## 7. Request. Métodos principales

| Método | Uso |
| :--- | :--- |
| `GET` | Pide un recurso. Los parámetros van en la URL |
| `POST` | Envía datos en el cuerpo de la petición (formularios, APIs) |
| `HEAD` | Igual que GET, pero solo devuelve las cabeceras |
| `PUT` | Crea o reemplaza un recurso en la ruta indicada |
| `DELETE` | Elimina un recurso |
| `PATCH` | Modifica parcialmente un recurso |
| `OPTIONS` | Consulta qué métodos admite el servidor para un recurso |

## 8. Response. Códigos de estado

| Clase | Significado | Ejemplos |
| :--- | :--- | :--- |
| 1xx | Informativo | `100 Continue`, `101 Switching Protocols` |
| 2xx | Éxito | `200 OK`, `201 Created`, `204 No Content` |
| 3xx | Redirección | `301 Moved Permanently`, `302 Found`, `304 Not Modified` |
| 4xx | Error del cliente | `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found` |
| 5xx | Error del servidor | `500 Internal Server Error`, `502 Bad Gateway`, `503 Service Unavailable` |

## 9. Content-Type. Tipos principales (MIME)

La cabecera `Content-Type` indica al cliente el tipo de dato que lleva el cuerpo (formato `tipo/subtipo`):

| Tipo | Ejemplos |
| :--- | :--- |
| Texto | `text/html`, `text/css`, `text/plain`, `text/csv` |
| Imagen | `image/png`, `image/jpeg`, `image/gif`, `image/svg+xml`, `image/webp` |
| Aplicación | `application/json`, `application/javascript`, `application/xml`, `application/pdf`, `application/octet-stream` |
| Multimedia | `audio/mpeg`, `video/mp4` |
| Formularios | `application/x-www-form-urlencoded`, `multipart/form-data` |
