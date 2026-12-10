#!/bin/bash
# Ejercicio 1: añade un puerto de escucha (Listen) al fichero de configuración de Apache.
# Uso: sudo ./ejercicio1_puerto.sh PUERTO

FICHERO=/etc/apache2/ports.conf

if [ "$#" -ne 1 ]; then
    echo "Error: número de parámetros incorrecto. Debe especificar el puerto."
    echo "Sintaxis: $0 PUERTO"
    exit 1
fi

PUERTO=$1

# El puerto debe ser un número entre 1 y 65535
if ! [[ "$PUERTO" =~ ^[0-9]+$ ]] || [ "$PUERTO" -lt 1 ] || [ "$PUERTO" -gt 65535 ]; then
    echo "Error: '$PUERTO' no es un puerto válido (1-65535)."
    exit 2
fi

if [ "$EUID" -ne 0 ]; then
    echo "Error: hay que ejecutar el script como root (sudo $0 $PUERTO)."
    exit 3
fi

# Búsqueda exacta: 'Listen 80' no debe coincidir con 'Listen 8080'
if grep -qE "^\s*Listen\s+([0-9.]+:)?$PUERTO\s*$" "$FICHERO"; then
    echo "El puerto $PUERTO ya está configurado en $FICHERO:"
    grep -nE "^\s*Listen\s+([0-9.]+:)?$PUERTO\s*$" "$FICHERO"
    exit 0
fi

echo "Puerto $PUERTO no encontrado. Copia de seguridad en $FICHERO.bak"
cp "$FICHERO" "$FICHERO.bak"

echo "Añadiendo 'Listen $PUERTO' a $FICHERO"
echo "Listen $PUERTO" >> "$FICHERO"

# Se comprueba la sintaxis antes de reiniciar; si falla se restaura la copia
if apache2ctl configtest 2>/dev/null; then
    echo "Reiniciando Apache..."
    systemctl restart apache2 && echo "Apache escucha ahora también en el puerto $PUERTO"
else
    echo "Error en la configuración: se restaura la copia de seguridad."
    cp "$FICHERO.bak" "$FICHERO"
    exit 4
fi
