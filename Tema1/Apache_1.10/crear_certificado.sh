#!/bin/bash
# Apache #1.10 - Crea un certificado autofirmado sin preguntas (apartado 1.3 de la práctica)
set -e

OPENSSL_COUNTRY="ES"
OPENSSL_PROVINCE="Sevilla"
OPENSSL_LOCALITY="Sevilla"
OPENSSL_ORGANIZATION="SRI"
OPENSSL_ORGUNIT="2 ASIR"
OPENSSL_COMMON_NAME="practica-https.local"
OPENSSL_EMAIL="admin@practica-https.local"

sudo openssl req \
  -x509 \
  -nodes \
  -days 365 \
  -newkey rsa:2048 \
  -keyout /etc/ssl/private/apache-selfsigned.key \
  -out /etc/ssl/certs/apache-selfsigned.crt \
  -subj "/C=$OPENSSL_COUNTRY/ST=$OPENSSL_PROVINCE/L=$OPENSSL_LOCALITY/O=$OPENSSL_ORGANIZATION/OU=$OPENSSL_ORGUNIT/CN=$OPENSSL_COMMON_NAME/emailAddress=$OPENSSL_EMAIL" \
  -addext "subjectAltName=DNS:$OPENSSL_COMMON_NAME"
