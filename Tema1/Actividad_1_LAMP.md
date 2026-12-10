# Actividad 1 - Instalación del stack LAMP en Ubuntu

[⬅ Volver al índice](../README.md)

He seguido el tutorial de DigitalOcean *"Cómo instalar Linux, Apache, MySQL y PHP (LAMP) en Ubuntu"* en una máquina virtual con **Ubuntu 26.04 LTS**. Versiones instaladas: **Apache 2.4.66**, **MySQL 8.4.13** y **PHP 8.5.4**.

```bash
sudo apt update
sudo apt install apache2 mysql-server php libapache2-mod-php php-mysql
```

## 1. Instalación de Apache

Se comprueba que el servicio está activo, se permite el perfil `Apache` (puerto 80) en el cortafuegos UFW y se verifica que el servidor responde:

![Apache instalado y en ejecución](capturas/Actividad_1_01_apache_instalado.png)

Página por defecto de Apache en `http://localhost`:

![Página por defecto de Apache](capturas/Actividad_1_02_apache_pagina_defecto.png)

## 2. Instalación de MySQL

Después de instalar `mysql-server` se ejecuta lo mismo que hace `mysql_secure_installation`: se eliminan los usuarios anónimos, el acceso remoto de `root` y la base de datos `test`. El usuario `root` usa el plugin `auth_socket`, así que solo puede entrar con `sudo mysql` desde la propia máquina:

![MySQL instalado y asegurado](capturas/Actividad_1_03_mysql_instalado.png)

## 3. Instalación de PHP

Se instala PHP con `libapache2-mod-php`, que integra PHP en Apache, y con `php-mysql`, que permite a PHP conectarse a MySQL:

![PHP instalado y módulo cargado en Apache](capturas/Actividad_1_04_php_instalado.png)

## 4. Creación del Virtual Host

Se crea el directorio `/var/www/your_domain` (propiedad del usuario) y el fichero `/etc/apache2/sites-available/your_domain.conf`. Después se habilita el sitio con `a2ensite`, se deshabilita el sitio por defecto con `a2dissite` y se comprueba la sintaxis con `apache2ctl configtest`:

![Configuración del Virtual Host your_domain](capturas/Actividad_1_05_virtualhost_configuracion.png)

Ahora Apache sirve el `index.html` del nuevo sitio:

![Página Hello World del Virtual Host](capturas/Actividad_1_06_virtualhost_hello_world.png)

> **Nota sobre `DirectoryIndex`:** por defecto `index.html` tiene prioridad sobre `index.php`. Para cambiarlo se edita `/etc/apache2/mods-enabled/dir.conf`.

## 5. Probar el procesamiento de páginas PHP

Se crea `/var/www/your_domain/info.php` con `<?php phpinfo();` y se abre en el navegador. Que la página se genere confirma que Apache pasa los `.php` al intérprete (`Server API: Apache 2 Handler`):

![phpinfo() procesado por Apache](capturas/Actividad_1_07_php_info.png)

## 6. Probar la conexión con la base de datos desde PHP

Se crea la base de datos `example_database`, el usuario `example_user` con todos los permisos sobre ella y la tabla `todo_list` con cuatro registros:

![Base de datos, usuario y tabla de ejemplo](capturas/Actividad_1_08_mysql_base_datos.png)

Script `todo_list.php`, que se conecta con **PDO** y muestra el contenido de la tabla:

![Código de todo_list.php](capturas/Actividad_1_09_todo_list_php.png)

Resultado en el navegador. PHP lee los datos de MySQL y genera la lista:

![todo_list.php mostrando los datos de MySQL](capturas/Actividad_1_10_todo_list_navegador.png)

## 7. Restaurar el Virtual Host por defecto

Para terminar, se borra `info.php` (muestra información sensible del servidor), se vuelve a habilitar `000-default`, se deshabilita `your_domain` y se recarga Apache.

> El enunciado pone `sudo a2ensite your_domain` para deshabilitar el sitio, pero el comando correcto es **`sudo a2dissite your_domain`**.

![Restauración del sitio por defecto](capturas/Actividad_1_11_restaurar_sitio_defecto.png)
