#!/usr/bin/env bash
# Clase 9 (versión 2) · Revisión estática de un proyecto con la lista de chequeo.
# Lee archivos; no arranca nada. Un ✔ aquí NO prueba que el proyecto funcione: solo que lo
# necesario está escrito. Lo que funciona se comprueba arrancando desde una entrada limpia.
#
# Uso:  bash scripts/auditar.sh CARPETA_DEL_PROYECTO [README]
#   ej: bash scripts/auditar.sh caso-mercado caso-mercado/README-version-a.md
#       bash scripts/auditar.sh entrada-limpia/curso/clases/clase-09-v2/casos/bici-barrio
source "$(dirname "$0")/comun.sh"

P="${1:?Indica la carpeta del proyecto}"
[ -d "$P" ] || { echo "No existe la carpeta $P"; exit 2; }
P="$(cd "$P" && pwd)"
README="${2:-$P/README.md}"
[ -f "$README" ] || README="$(ls "$P"/README*.md 2>/dev/null | head -1)"
RAIZ="$(git -C "$P" rev-parse --show-toplevel 2>/dev/null || echo "$P")"
vistos=0; faltan=0; amano=0
si()   { ok "$1"; vistos=$((vistos+1)); }
no()   { mal "$1"; faltan=$((faltan+1)); }
mano() { duda "$1  (revisar a mano)"; amano=$((amano+1)); }
en_readme() { [ -f "$README" ] && grep -qiE "$1" "$README"; }

echo "Proyecto: $P"
echo "README:   ${README:-ninguno}"
echo "Versión:  $(git -C "$P" log -1 --format='%h · %ad' --date=short 2>/dev/null || echo 'no está en Git')"

titulo "1 · Arranque"
if [ -f "$README" ]; then si "hay README"; else no "no hay README: nadie sabrá por dónde empezar"; fi
if grep -qE '^```(bash|sh|shell)' "$README" 2>/dev/null; then si "el README trae comandos para copiar"; else no "el README no trae comandos para copiar"; fi
personales="$(grep -nE '/Users/[A-Za-z]|C:\\\\Users|C:\\Users|/home/[a-z]+/' "$README" 2>/dev/null | head -3)"
if [ -n "$personales" ]; then no "el README usa rutas de un computador personal:"; echo "$personales" | sed 's/^/      línea /'; else si "sin rutas personales en el README"; fi
if en_readme 'versi[oó]n (revisada|probada)|commit|git log|:[0-9]+\.[0-9]+\.[0-9]+'; then si "el README dice qué versión describe"; else no "el README no dice qué versión describe"; fi

titulo "2 · Imagen"
dockerfile="$(find "$P" -maxdepth 1 -name Dockerfile | head -1)"
if [ -z "$dockerfile" ] && ls "$P"/compose*.y*ml >/dev/null 2>&1; then
  ctx="$(grep -hE '^\s+build:\s*\S' "$P"/compose*.y*ml | head -1 | sed -E 's/^\s+build:\s*//')"
  [ -n "$ctx" ] && [ -f "$P/$ctx/Dockerfile" ] && dockerfile="$(cd "$P/$ctx" && pwd)/Dockerfile"
fi
if [ -n "$dockerfile" ]; then
  si "hay Dockerfile (${dockerfile#$RAIZ/})"
  base="$(grep -m1 -iE '^FROM' "$dockerfile" | awk '{print $2}')"
  if echo "$base" | grep -qE ':latest$' || ! echo "$base" | grep -q ':'; then no "la imagen base no tiene versión fija: $base"; else si "imagen base con versión fija: $base"; fi
  if grep -qiE '^USER' "$dockerfile"; then si "el contenedor no corre como root"; else mano "no hay USER: ¿corre como root?"; fi
else
  no "no encontré Dockerfile"
fi
if grep -hqE 'image:.*:latest' "$P"/compose*.y*ml 2>/dev/null; then no "Compose usa :latest: no se sabe qué versión corre"; fi

titulo "3 · Integración continua (CI)"
if ls "$RAIZ"/.github/workflows/*.y*ml >/dev/null 2>&1; then
  n="$(ls "$RAIZ"/.github/workflows/*.y*ml | wc -l | tr -d ' ')"
  si "hay $n flujo(s) en .github/workflows"
  mano "¿alguno corre las pruebas de ESTE proyecto? ábrelo y busca su carpeta"
else
  no "no hay CI: nadie comprueba el cambio antes de llegar a main"
fi

titulo "4 · Infraestructura como código"
iac="$(find "$P" -maxdepth 2 \( -name 'compose*.y*ml' -o -name '*.tf' -o -name 'deployment*.y*ml' -o -name 'render.yaml' -o -name 'fly.toml' \) | sed "s#$P/##" | tr '\n' ' ')"
if [ -n "$iac" ]; then si "la infraestructura está escrita: $iac"; else mano "no hay Compose, Terraform ni manifiestos: ¿cómo se crea el entorno?"; fi

titulo "5 · Configuración y secretos"
ejemplo=""; for f in .env.ejemplo .env.example .env.sample; do [ -f "$P/$f" ] && ejemplo="$f"; done
if [ -n "$ejemplo" ]; then si "hay un .env de ejemplo"; else
  if grep -qs 'env_file' "$P"/compose*.y*ml; then no "Compose pide un .env y no hay ejemplo"; else mano "no hay .env de ejemplo (¿el proyecto no necesita configuración?)"; fi
fi
if grep -qs 'env_file' "$P"/compose*.y*ml && ! en_readme 'cp \.env|copia.*\.env|\.env\.ejemplo'; then
  no "Compose necesita .env y el README no dice cómo crearlo"
fi
if git -C "$P" ls-files --error-unmatch .env >/dev/null 2>&1; then no ".env está subido a Git"; else si ".env no está en Git"; fi
secretos="$(git -C "$P" grep -niIE '(password|passwd|secret|token|api_key)\s*[:=]\s*["'"'"']?[A-Za-z0-9/+_-]{8,}|AKIA[0-9A-Z]{16}|-----BEGIN [A-Z ]*PRIVATE KEY' -- . ':!*.md' 2>/dev/null | head -3)"
if [ -n "$secretos" ]; then no "posibles secretos en archivos versionados:"; echo "$secretos" | sed 's/^/      /'; else si "no encontré secretos con los patrones comunes"; fi

titulo "6 · Pruebas"
if find "$P" -maxdepth 3 \( -name 'test_*.py' -o -name '*.test.js' -o -name 'verificar*.sh' \) | grep -q .; then si "hay pruebas o un script de verificación"; else no "no encontré pruebas"; fi
if en_readme 'pytest|npm test|verificar|prueba'; then
  if en_readme 'captura|screenshot|pantallazo'; then no "el README cita una captura en vez de un comando que otra persona pueda repetir"; else si "el README dice cómo correr las pruebas"; fi
else no "el README no dice cómo correr las pruebas"; fi

titulo "7 · Reversión"
if en_readme 'revers|rollback|versi[oó]n anterior|volver a'; then
  si "el README habla de reversión"
  mano "¿cita una prueba de esa reversión, con versión y fecha? ¿cubre datos y configuración?"
else no "el README no dice cómo volver atrás"; fi

titulo "8 · Telemetría"
if en_readme 'log|registro|m[eé]trica|alerta|runbook|observ|/salud'; then si "el README dice cómo saber si está sano"; else no "el README no dice cómo saber si está sano"; fi

titulo "Afirmaciones para seguir hasta su prueba"
afirm="$(grep -niE 'confiable|lista para producci|100 ?%|24/7|sin perder|nunca|seguro|escalable|menos de un minuto|garantiz|un clic|se actualiza solo|cualquier computador|ya probado|siempre|sobrevive|quedan guardados' "$README" 2>/dev/null | grep -vE 'Para la clase|^[0-9]+:#' | head -6)"
if [ -n "$afirm" ]; then echo "$afirm" | sed 's/^/  ? línea /'; amano=$((amano+$(echo "$afirm" | wc -l))); else echo "  (ninguna de las palabras típicas)"; fi

titulo "Resumen"
echo "  ✔ $vistos   ✘ $faltan   ? $amano"
echo "  Esto es una revisión de archivos. Anota en el acta qué comprobaste ARRANCANDO y qué solo leíste."
[ "$faltan" -eq 0 ]
