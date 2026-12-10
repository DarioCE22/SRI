# Apache #1.6 - Virtual Hosts

[⬅ Volver al índice](../README.md)

Un **VirtualHost** permite que un único servidor Apache sirva varios sitios web distintos. Apache decide qué sitio atender según:

| Tipo | Apache distingue el sitio por… | Ejemplo |
| :--- | :--- | :--- |
| **Basado en nombre** | La cabecera `Host` de la petición (misma IP y puerto) | `example.com` y `test.com` en `127.0.0.1:80` |
| **Basado en IP** | La IP de destino de la conexión | `192.168.200.10` y `192.168.200.11` |
| **Basado en puerto** | El puerto de destino | `:80` y `:8081` |

El tipo más usado es el basado en nombre, que es el que propone el tutorial de DigitalOcean. Además, he probado los otros dos tipos que describe la documentación de Apache.

Documentación consultada: [Hosting virtual en Apache 2.4](https://httpd.apache.org/docs/2.4/es/vhosts/) y el [tutorial de DigitalOcean](https://www.digitalocean.com/community/tutorials/como-configurar-virtual-host-de-apache-en-ubuntu-14-04-lts-es).

## Práctica del tutorial: example.com y test.com

### Pasos 1 a 3: directorios, permisos y páginas de prueba

Cada sitio tiene su propio `DocumentRoot` en `/var/www/<dominio>/public_html`. El usuario es propietario de los ficheros (para editarlos sin `sudo`) y los permisos `755` permiten que Apache los lea.

![Directorios, permisos y páginas de prueba](capturas/Apache_1.6_01_directorios.png)

### Pasos 4 a 6: ficheros de VirtualHost, activación y fichero hosts

Cada sitio tiene su fichero en `/etc/apache2/sites-available/` con estas directivas:

- `ServerName`: el nombre principal del sitio; Apache lo compara con la cabecera `Host`.
- `ServerAlias`: otros nombres que también sirve (`www.`).
- `DocumentRoot`: la carpeta de la que sirve los ficheros.
- `ErrorLog` y `CustomLog`: logs propios de cada sitio.

Los sitios se activan con `a2ensite` (crea el enlace en `sites-enabled/`). Como los dominios no existen en un DNS real, se añaden al fichero `/etc/hosts` del cliente, apuntando a la IP del servidor. `apache2ctl -S` muestra todos los VirtualHost cargados.

Ficheros: [`example.com.conf`](Apache_1.6/example.com.conf) y [`test.com.conf`](Apache_1.6/test.com.conf).

![Ficheros de VirtualHost, activación y fichero hosts](capturas/Apache_1.6_02_ficheros_vhost.png)

### Paso 7: comprobación

| example.com | test.com |
| :---: | :---: |
| ![example.com en el navegador](capturas/Apache_1.6_03_example_com_navegador.png) | ![test.com en el navegador](capturas/Apache_1.6_04_test_com_navegador.png) |

Con `curl` se ve mejor cómo funciona: las cuatro URL van a la misma IP y al mismo puerto, y lo único que cambia es la cabecera `Host`. Si el nombre no coincide con ningún `ServerName`/`ServerAlias` (por ejemplo, al entrar por IP), responde el **primer** VirtualHost cargado, que es `000-default`. Enviando la cabecera `Host` a mano se puede pedir cualquier sitio sin tocar `/etc/hosts`.

![Prueba de los VirtualHost por nombre con curl](capturas/Apache_1.6_05_prueba_nombres.png)

## Ampliación: VirtualHost basados en IP y en puerto

Para simular un servidor con varias IPs he añadido dos direcciones a una interfaz virtual (`lo:vh`), como explica el artículo de *Configuring virtual network interfaces in Linux*. En una red real serían IPs de la tarjeta de red, o la IP de la máquina virtual en modo puente.

- **Por IP:** `<VirtualHost 192.168.200.10:80>` solo atiende las conexiones dirigidas a esa IP.
- **Por puerto:** hace falta `Listen 8081` para que Apache escuche en ese puerto, y `<VirtualHost *:8081>` para asociarle un sitio.

Fichero: [`vhosts-ip-puerto.conf`](Apache_1.6/vhosts-ip-puerto.conf).

![VirtualHost basados en IP y en puerto](capturas/Apache_1.6_06_vhost_ip_puerto.png)

## Conclusión

- Con VirtualHost por nombre basta **una IP** para muchos sitios; es lo que usan los hostings compartidos.
- Por IP hace falta una IP por sitio; por puerto, el usuario tiene que escribir el puerto en la URL.
- El primer VirtualHost de cada `IP:puerto` es el sitio **por defecto**, así que conviene que sea uno controlado (en Ubuntu, `000-default`).
