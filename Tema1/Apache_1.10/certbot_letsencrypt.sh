#!/bin/bash
# Apache #1.10 - Parte 2: certificado de Let's Encrypt con Certbot
# Se ejecuta en una instancia EC2 de AWS con IP elástica, los puertos 80 y 443
# abiertos en el grupo de seguridad y un dominio (no-ip) que apunte a esa IP.
set -e

LE_EMAIL="admin@example.com"        # email para los avisos de caducidad
LE_DOMAIN="midominio.ddns.net"      # dominio registrado en no-ip

# Instalar Certbot con snap (versión recomendada por la web oficial)
sudo snap install core
sudo snap refresh core
sudo apt remove certbot -y || true
sudo snap install --classic certbot
sudo ln -fs /snap/bin/certbot /usr/bin/certbot

# Obtener el certificado y configurar Apache automáticamente (VirtualHost 443 + redirección)
sudo certbot --apache -m "$LE_EMAIL" --agree-tos --no-eff-email -d "$LE_DOMAIN" --non-interactive

# La renovación es automática: comprobar el temporizador y simular una renovación
systemctl list-timers | grep certbot
sudo certbot renew --dry-run
