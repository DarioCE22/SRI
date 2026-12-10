# Apache #1.4 - Expresiones regulares

[⬅ Volver al índice](../README.md)

Apache usa la librería **PCRE** para las expresiones regulares de directivas como `<DirectoryMatch>`, `<FilesMatch>`, `<LocationMatch>`, `RedirectMatch`, `AliasMatch` y `RewriteRule`. Por eso todas las expresiones de esta actividad se han probado con `grep -P`, que usa esa misma librería. Para ello he usado el script [`probar_regex.sh`](Apache_1.4/probar_regex.sh), que indica qué cadenas coinciden y cuáles no.

## Resumen de sintaxis

| Símbolo | Significado | Símbolo | Significado |
| :--- | :--- | :--- | :--- |
| `.` | Cualquier carácter | `\d` / `\D` | Dígito / no dígito |
| `[abc]` / `[^abc]` | Uno de la lista / ninguno de la lista | `\w` / `\W` | Alfanumérico o `_` / lo contrario |
| `[a-z]` | Rango | `\s` / `\S` | Espacio en blanco / lo contrario |
| `*` / `+` / `?` | 0 o más / 1 o más / 0 o 1 | `\b` | Límite de palabra |
| `{m}` / `{m,n}` | Exactamente m / entre m y n | `\p{L}` | Cualquier letra Unicode (incluye `ñ`, `á`...) |
| `^` / `$` | Inicio / fin de línea | `(...)` | Grupo de captura (`$1`, `$2` en Apache) |
| `a\|b` | Alternativa | `(?i)` | No distinguir mayúsculas y minúsculas |

## Ejercicios de RegexOne

He resuelto las 15 lecciones y los 8 problemas prácticos de [regexone.com](https://regexone.com). Para comprobarlos, el script [`regexone_soluciones.py`](Apache_1.4/regexone_soluciones.py) aplica cada solución a las mismas tareas de la web, que se descargaron en [`regexone_tareas.json`](Apache_1.4/regexone_tareas.json):
- `match`: la cadena debe coincidir;
- `skip`: no debe coincidir;
- `capture`: los grupos capturados deben ser los esperados.

**Resultado: 103 de 103 tareas superadas.**

![Soluciones de RegexOne comprobadas](capturas/Apache_1.4_01_regexone_soluciones.png)

| Ejercicio | Solución |
| :--- | :--- |
| Lección 1 – Las ABC | `abc` |
| Lección 1½ – Los 123 | `123` |
| Lección 2 – El punto | `...\.` |
| Lección 3 – Caracteres concretos | `[cmf]an` |
| Lección 4 – Excluir caracteres | `[^b]og` |
| Lección 5 – Rangos | `[A-C][n-p][a-c]` |
| Lección 6 – Repeticiones | `waz{3,5}up` |
| Lección 7 – Operadores `*` y `+` | `aa+b*c+` |
| Lección 8 – Opcionales | `\d+ files? found\?` |
| Lección 9 – Espacios en blanco | `\d\.\s+abc` |
| Lección 10 – Inicio y fin | `^Mission: successful$` |
| Lección 11 – Grupos de captura | `^(file_\w+)\.pdf$` |
| Lección 12 – Grupos anidados | `(\w+ (\d+))` |
| Lección 13 – Más grupos | `(\d+)x(\d+)` |
| Lección 14 – Condicionales | `I love (cats\|dogs)` |
| Lección 15 – Otros caracteres | `.*` |
| Problema 1 – Números decimales | `^-?\d+(,\d+)*(\.\d+(e\d+)?)?$` |
| Problema 2 – Teléfonos | `1?[\s-]?\(?(\d{3})\)?[\s-]?\d{3}[\s-]?\d{4}` |
| Problema 3 – Emails | `^([\w.]*)` |
| Problema 4 – HTML | `<(\w+)` |
| Problema 5 – Nombres de fichero | `^(\w+)\.(jpg\|png\|gif)$` |
| Problema 6 – Recortar espacios | `^\s*(.*?)\s*$` |
| Problema 7 – Datos de un log | `(\w+)\(([\w.]+):(\d+)\)` |
| Problema 8 – Datos de una URL | `(\w+)://([\w.-]+)(?::(\d+))?` |

## Expresiones regulares pedidas

| Supuesto | Expresión regular |
| :--- | :--- |
| Directorios en `/www/` con nombre de tres dígitos | `^/www/\d{3}/?$` |
| Ficheros `*.gif`, `*.jpeg`, `*.jpg`, `*.png` | `(?i)\.(gif\|jpe?g\|png)$` |
| Números enteros y decimales | `^[+-]?\d+([.,]\d+)?$` |
| Teléfono americano `123-123-1234` | `^\d{3}-\d{3}-\d{4}$` |
| Palabras | `^\p{L}+$` (para buscarlas dentro de un texto: `\b\p{L}+\b`) |
| Color hexadecimal de 24 o 32 bits | `^#?([0-9A-Fa-f]{6}\|[0-9A-Fa-f]{8})$` |
| Palabras de 4 letras | `^\p{L}{4}$` (dentro de un texto: `\b\p{L}{4}\b`) |
| Número entero sin signo | `^\d+$` |
| Número entero con signo | `^[+-]?\d+$` |
| Números reales | `^[+-]?(\d+\.?\d*\|\.\d+)$` |
| Números reales con exponente | `^[+-]?(\d+\.?\d*\|\.\d+)[eE][+-]?\d+$` |
| Email | `^[\w.%+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$` |
| Números del 0 al 255 | `^(25[0-5]\|2[0-4]\d\|1\d\d\|[1-9]?\d)$` |

### Directorios y ficheros de imagen

`\d{3}` exige exactamente tres dígitos y `/?$` admite una barra final opcional. En las imágenes, `jpe?g` cubre `jpg` y `jpeg`, `$` impide que coincida `foto.gif.bak` y `(?i)` admite extensiones en mayúsculas:

![Directorios y ficheros](capturas/Apache_1.4_02_directorios_ficheros.png)

### Directiva para redireccionar los GIF a JPEG en otro servidor

```apache
RedirectMatch permanent "(?i)^/(.*)\.gif$" "http://imagenes.marisma.intranet/$1.jpeg"
```

El grupo `(.*)` guarda la ruta sin la extensión y `$1` la reutiliza en la URL de destino. Se ha probado en Apache junto con la expresión de los directorios de tres dígitos aplicada en un `<DirectoryMatch>` (fichero [`apache-1.4.conf`](Apache_1.4/apache-1.4.conf)):

![Directivas con expresiones regulares en Apache](capturas/Apache_1.4_03_directivas_apache.png)

### Números enteros

![Números enteros y decimales, con y sin signo](capturas/Apache_1.4_04_numeros_enteros.png)

### Números reales, con exponente y del 0 al 255

Para el rango 0–255 no basta con `\d{1,3}`, porque admitiría `256` o `999`. Hay que separar los casos: `250-255`, `200-249`, `100-199` y `0-99` (sin ceros a la izquierda):

![Números reales y rango 0-255](capturas/Apache_1.4_05_numeros_reales.png)

### Teléfonos y palabras

`\p{L}` reconoce cualquier letra Unicode, incluidas `ñ` y las vocales con tilde, que `[a-zA-Z]` no incluye:

![Teléfono y palabras](capturas/Apache_1.4_06_telefono_palabras.png)

### Colores hexadecimales y email

![Color hexadecimal y email](capturas/Apache_1.4_07_color_email.png)
