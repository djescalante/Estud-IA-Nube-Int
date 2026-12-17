# Clase 9 (versión 2) · funciones compartidas por los scripts (no se ejecuta solo: los otros scripts lo cargan)

# En Git Bash (Windows) evita que las rutas que empiezan por / se conviertan en rutas de Windows
export MSYS_NO_PATHCONV=1

CLASE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CURSO="$(cd "$CLASE/../.." && pwd)"

ok()    { printf '  ✔ %s\n' "$1"; }
mal()   { printf '  ✘ %s\n' "$1"; }
duda()  { printf '  ? %s\n' "$1"; }
titulo(){ printf '\n== %s ==\n' "$1"; }

# ruta_nativa RUTA → la ruta como la entienden los programas de Windows (C:/Users/...).
# Con MSYS_NO_PATHCONV=1, Git Bash ya no convierte /c/Users/... y git.exe no la encuentra.
# En Linux y macOS devuelve la ruta sin cambios.
ruta_nativa() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else printf '%s' "$1"; fi; }

# codigo URL [opciones de curl]  → solo el código HTTP
codigo() { curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$@"; }
