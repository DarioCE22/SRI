# Servicios de Red e Internet (SRI)

Actividades realizadas en una máquina virtual con Ubuntu 26.04 LTS (Apache 2.4, MySQL 8.4 y PHP 8.5). Cada actividad incluye las capturas de las pruebas, en la carpeta `capturas/` de cada tema, y los scripts y ficheros de configuración utilizados.

## Tema 0 - Introducción a HTTP, TCP/UDP y Herramientas Web

| Actividad | Descripción |
| :--- | :--- |
| [Actividad 0.1](./Tema0/Actividad_0.1.md) | Introducción a HTTP: historia, pila de protocolos, URL, métodos, códigos de estado y tipos MIME |
| [Actividad 0.2](./Tema0/Actividad_0.2.md) | TCP vs UDP, puertos en escucha y three-way handshake capturado con `tcpdump` |
| [Actividad 0.3](./Tema0/Actividad_0.3.md) | Peticiones HTTP manuales con Telnet y netcat (GET, HEAD, OPTIONS y error 404) |
| [Actividad 0.4](./Tema0/Actividad_0.4.md) | Uso del comando cURL con 6 ejemplos prácticos |
| [Actividad 0.5](./Tema0/Actividad_0.5.md) | Servidores web ligeros con Python: `http.server`, servidor con subida de ficheros y dummy server |

## Tema 1 - Servidor Web Apache

| Actividad | Descripción |
| :--- | :--- |
| [Actividad 1 (LAMP)](./Tema1/Actividad_1_LAMP.md) | Instalación del stack LAMP, Virtual Host y conexión de PHP con MySQL |
| [Actividad 2.1](./Tema1/Actividad_2.1.md) | Puerto 81, fichero hosts, ServerTokens, ServerSignature, Redirect, UserDir, Alias y Options |
| [Actividad 2.2 (Scripts)](./Tema1/Actividad_2.2.md) | Scripts en Bash para añadir puertos a Apache, dominios al fichero hosts y crear páginas web |
| [Apache #1.1](./Tema1/Apache_1.1.md) | Directivas de identificación, localización, conexión y logs, localizadas con `grep` |
| [Apache #1.2](./Tema1/Apache_1.2.md) | `IfModule`, `LoadModule`, `Include`, `Directory`, `Files`, `Location`, `VirtualHost` y `.htaccess` |
| [Apache #1.3](./Tema1/Apache_1.3.md) | Control de acceso (`Order` vs `Require`) probado con IPs y nombres de cliente simulados |
| [Apache #1.4](./Tema1/Apache_1.4.md) | Expresiones regulares: RegexOne, supuestos del enunciado y directivas `DirectoryMatch` y `RedirectMatch` |
| [Apache #1.5](./Tema1/Apache_1.5.md) | Reescritura de URLs con `mod_rewrite`: URL amigables, `RewriteCond`, hotlinking y WordPress |
| [Apache #1.6](./Tema1/Apache_1.6.md) | Virtual Hosts basados en nombre (`example.com` y `test.com`), en IP y en puerto |
| [Apache #1.7](./Tema1/Apache_1.7.md) | Autenticación básica con usuarios y grupos, y directiva `Satisfy` frente a `RequireAll`/`RequireAny` |
| [Apache #1.8](./Tema1/Apache_1.8.md) | Autenticación Digest con `htdigest` y dominios (realms) distintos por directorio |
| [Apache #1.9](./Tema1/Apache_1.9.md) | Autenticación con usuarios guardados en MySQL mediante `mod_dbd` y `mod_authn_dbd` |
| [Apache #1.10](./Tema1/Apache_1.10.md) | HTTPS: certificado autofirmado con OpenSSL, VirtualHost SSL, redirección a HTTPS y Let's Encrypt con Certbot |

## Práctica 1.er trimestre - Servidores web

La práctica del servidor web está en un repositorio aparte: [Practica-SRI](https://github.com/DarioCE22/Practica-SRI). Incluye Apache con dos dominios, WordPress, una aplicación Python (WSGI) con autenticación, AWStats y un segundo servidor nginx con PHP y phpMyAdmin.
