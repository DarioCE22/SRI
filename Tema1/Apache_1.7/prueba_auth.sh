#!/bin/bash
# Uso: prueba_auth RUTA
# Pide RUTA desde el propio servidor (127.0.0.1) y desde otro equipo
# (10.3.0.100) con varios usuarios y muestra el código HTTP obtenido.
ruta=$1
printf '%-12s %-22s %s\n' "IP origen" "Usuario" "Resultado"
for ip in 127.0.0.1 10.3.0.100; do
  destino=127.0.0.1; [ "$ip" != 127.0.0.1 ] && destino=10.3.0.50
  for cred in "" usuario1:clave1 usuario3:clave3 usuario1:mala; do
    case $cred in
      "")             etiqueta="(sin usuario)" ;;
      usuario1:mala)  etiqueta="usuario1 (clave mala)" ;;
      *)              etiqueta="${cred%%:*}" ;;
    esac
    opts=(-s -o /dev/null -w '%{http_code}' --interface "$ip")
    [ -n "$cred" ] && opts+=(-u "$cred")
    c=$(curl "${opts[@]}" "http://$destino$ruta")
    case $c in
      200) r="200 permitido" ;;
      401) r="401 pide usuario y contraseña" ;;
      403) r="403 prohibido" ;;
      *)   r="$c" ;;
    esac
    printf '%-12s %-22s %s\n' "$ip" "$etiqueta" "$r"
  done
done
