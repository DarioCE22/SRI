#!/bin/bash
# Uso: prueba_digest  -> prueba grupo1 y grupo2 con usuarios de cada dominio
printf '%-10s %-24s %s\n' "Ruta" "Usuario" "Resultado"
for ruta in /grupo1/ /grupo2/; do
  for cred in "" ana:claveana luis:claveluis eva:claveeva pablo:clavepablo ana:mala; do
    case $cred in
      "")       etiqueta="(sin usuario)" ;;
      ana:mala) etiqueta="ana (clave mala)" ;;
      ana*|luis*) etiqueta="${cred%%:*} (dominio1)" ;;
      *)        etiqueta="${cred%%:*} (dominio2)" ;;
    esac
    opts=(-s -o /dev/null -w '%{http_code}' --digest)
    [ -n "$cred" ] && opts+=(-u "$cred")
    c=$(curl "${opts[@]}" "http://localhost$ruta")
    case $c in 200) r="200 permitido";; 401) r="401 denegado";; *) r=$c;; esac
    printf '%-10s %-24s %s\n' "$ruta" "$etiqueta" "$r"
  done
done
