#!/bin/bash
# acceso.sh /ruta/ IP1 IP2 ...  -> código HTTP que recibe cada cliente
ruta=$1; shift
for ip in "$@"; do
  nombre=$(getent hosts "$ip" | awk '{print $2}'); case "$nombre" in dario|"") nombre="(sin nombre)";; esac
  code=$(curl -s -o /dev/null -w '%{http_code}' --interface "$ip" "http://127.0.0.1$ruta")
  case $code in 200) r="200 OK        -> PERMITIDO";; 403) r="403 Forbidden -> DENEGADO";; *) r="$code";; esac
  printf '%-14s %-24s %s\n' "$ip" "$nombre" "$r"
done
