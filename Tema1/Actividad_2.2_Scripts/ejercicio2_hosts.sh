#!/bin/bash
# Ejercicio 2: añade un nombre de dominio y una IP al fichero hosts.
# Uso: sudo ./ejercicio2_hosts.sh DOMINIO IP

FICHERO=/etc/hosts

if [ "$#" -ne 2 ]; then
    echo "Error: número de parámetros incorrecto. Debe especificar el dominio y la IP."
    echo "Sintaxis: $0 DOMINIO IP"
    exit 1
fi

DOMINIO=$1
IP=$2

# Validación básica de la IPv4 (cuatro números de 0 a 255)
OCTETO='(25[0-5]|2[0-4][0-9]|1[0-9]{2}|[1-9]?[0-9])'
if ! [[ "$IP" =~ ^$OCTETO\.$OCTETO\.$OCTETO\.$OCTETO$ ]]; then
    echo "Error: '$IP' no es una dirección IPv4 válida."
    exit 2
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: hay que ejecutar el script como root (sudo $0 $DOMINIO $IP)."
    exit 3
fi

# Se busca el dominio como palabra completa, ignorando las líneas comentadas
# (los puntos del dominio se escapan para que no actúen como comodín)
PATRON=$(printf '%s' "$DOMINIO" | sed 's/\./\\./g')
if grep -v '^\s*#' "$FICHERO" | grep -qiE "(^|\s)$PATRON(\s|$)"; then
    echo "El dominio $DOMINIO ya existe en $FICHERO:"
    grep -iE "(^|\s)$PATRON(\s|$)" "$FICHERO"
    exit 0
fi

cp "$FICHERO" "$FICHERO.bak"
printf '%s\t%s\n' "$IP" "$DOMINIO" >> "$FICHERO"
echo "Añadido '$IP $DOMINIO' a $FICHERO (copia de seguridad en $FICHERO.bak)"
