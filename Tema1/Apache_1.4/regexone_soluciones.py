#!/usr/bin/env python3
"""Comprueba mis soluciones de RegexOne contra las tareas de cada lección/problema.

Uso: python3 regexone_soluciones.py tareas.json
  tareas.json se genera descargando las páginas de https://regexone.com
  (filas de la tabla de tareas: acción match/skip/capture, texto y grupos esperados).
"""
import json, re, sys

SOLUCIONES = [
    ("introduction_abcs",        "Lección 1: Las ABC",                  r"abc"),
    ("letters_and_digits",       "Lección 1½: Los 123",                 r"123"),
    ("wildcards_dot",            "Lección 2: El punto",                 r"...\."),
    ("matching_characters",      "Lección 3: Caracteres concretos",     r"[cmf]an"),
    ("excluding_characters",     "Lección 4: Excluir caracteres",       r"[^b]og"),
    ("character_ranges",         "Lección 5: Rangos",                   r"[A-C][n-p][a-c]"),
    ("repeating_characters",     "Lección 6: Repeticiones {m,n}",       r"waz{3,5}up"),
    ("kleene_operators",         "Lección 7: Operadores * y +",         r"aa+b*c+"),
    ("optional_characters",      "Lección 8: Opcional ?",               r"\d+ files? found\?"),
    ("whitespaces",              "Lección 9: Espacios en blanco",       r"\d\.\s+abc"),
    ("line_beginning_end",       "Lección 10: Inicio y fin ^ $",        r"^Mission: successful$"),
    ("capturing_groups",         "Lección 11: Grupos de captura",       r"^(file_\w+)\.pdf$"),
    ("nested_groups",            "Lección 12: Grupos anidados",         r"(\w+ (\d+))"),
    ("more_groups",              "Lección 13: Más grupos",              r"(\d+)x(\d+)"),
    ("conditionals",             "Lección 14: Condicionales |",         r"I love (cats|dogs)"),
    ("misc_meta_characters",     "Lección 15: Otros caracteres",        r".*"),
    ("matching_decimal_numbers", "Problema 1: Números decimales",       r"^-?\d+(,\d+)*(\.\d+(e\d+)?)?$"),
    ("matching_phone_numbers",   "Problema 2: Teléfonos",               r"1?[\s-]?\(?(\d{3})\)?[\s-]?\d{3}[\s-]?\d{4}"),
    ("matching_emails",          "Problema 3: Emails",                  r"^([\w.]*)"),
    ("matching_html",            "Problema 4: HTML",                    r"<(\w+)"),
    ("matching_filenames",       "Problema 5: Nombres de fichero",      r"^(\w+)\.(jpg|png|gif)$"),
    ("trimming_whitespace",      "Problema 6: Recortar espacios",       r"^\s*(.*?)\s*$"),
    ("extracting_log_data",      "Problema 7: Datos de un log",         r"(\w+)\(([\w.]+):(\d+)\)"),
    ("extracting_url_data",      "Problema 8: Datos de una URL",        r"(\w+)://([\w.-]+)(?::(\d+))?"),
]

def main():
    tareas = json.load(open(sys.argv[1], encoding="utf-8"))
    total_ok = total = 0
    for clave, nombre, patron in SOLUCIONES:
        rx = re.compile(patron)
        ok = 0
        filas = tareas[clave]
        for accion, texto, esperado in filas:
            m = rx.search(texto)
            if accion == "match":
                bien = m is not None
            elif accion == "skip":
                bien = m is None
            else:  # capture
                grupos = " ".join(g for g in (m.groups() if m else []) if g)
                bien = m is not None and grupos == esperado
            ok += bien
        total_ok += ok; total += len(filas)
        marca = "OK " if ok == len(filas) else "MAL"
        print(f"[{marca}] {nombre:<36} {patron:<46} {ok}/{len(filas)}")
    print(f"\nTotal: {total_ok}/{total} tareas superadas")

if __name__ == "__main__":
    main()
