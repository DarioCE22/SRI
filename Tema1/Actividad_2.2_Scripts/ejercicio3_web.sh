#!/bin/bash
# Ejercicio 3: crea una página web con un título, una cabecera y un mensaje.
# Uso: ./ejercicio3_web.sh "TITULO" "CABECERA" "MENSAJE" [FICHERO]
#      Si no se indica FICHERO se crea index.html en el directorio actual.

if [ "$#" -lt 3 ] || [ "$#" -gt 4 ]; then
    echo "Error: número de parámetros incorrecto."
    echo "Sintaxis: $0 \"TITULO\" \"CABECERA\" \"MENSAJE\" [FICHERO]"
    exit 1
fi

TITULO=$1
CABECERA=$2
MENSAJE=$3
FICHERO=${4:-index.html}

if [ -e "$FICHERO" ]; then
    echo "Error: $FICHERO ya existe. No se sobrescribe."
    exit 2
fi

# Escapa los caracteres especiales de HTML (&, <, >, ")
html() { sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' -e 's/"/\&quot;/g' <<< "$1"; }

cat > "$FICHERO" <<HTML
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>$(html "$TITULO")</title>
</head>
<body>
    <h1>$(html "$CABECERA")</h1>
    <p>$(html "$MENSAJE")</p>
</body>
</html>
HTML

echo "Página creada en $FICHERO"
