#!/bin/bash
# Prueba una expresión regular (PCRE, la misma librería que usa Apache) contra varias cadenas.
# Uso: probar_regex.sh 'REGEX' cadena1 cadena2 ...
if [ "$#" -lt 2 ]; then
    echo "Error: parámetros insuficientes"
    echo "Sintaxis: $0 'REGEX' cadena1 [cadena2 ...]"
    exit 1
fi
regex=$1; shift
echo "Regex: $regex"
for cadena in "$@"; do
    if printf '%s\n' "$cadena" | grep -qP -- "$regex"; then
        printf '  ✔ coincide     %s\n' "$cadena"
    else
        printf '  ✘ no coincide  %s\n' "$cadena"
    fi
done
