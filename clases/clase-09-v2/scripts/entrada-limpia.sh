#!/usr/bin/env bash
# Clase 9 (versión 2) · Una entrada limpia: descarga el proyecto en una carpeta nueva, tal como lo vería
# alguien que nunca lo ha usado. Solo llega lo que está en Git: ni tu .env, ni tus imágenes
# construidas, ni los archivos que olvidaste subir.
#
# Uso:  bash scripts/entrada-limpia.sh                       → el repositorio del curso (lo que tienes en Git)
#       bash scripts/entrada-limpia.sh URL_DE_TU_FORK [RAMA_O_ETIQUETA]
# Con el curso, el aviso de .env se limita a esta clase. Para mirar otra carpeta:
#       SOLO=clases/clase-09-v2/casos/bici-barrio bash scripts/entrada-limpia.sh
# Deja la copia en clases/clase-09-v2/entrada-limpia/<nombre> (esa carpeta no se sube a Git).
set -euo pipefail
source "$(dirname "$0")/comun.sh"

# Sin URL: el curso tal como está en GitHub (el remoto origin de tu carpeta del curso).
# Si tu carpeta no tiene remoto, se usa la copia local (solo lo que está confirmado en Git).
if [ -n "${1:-}" ] && [ "$1" != "$CURSO" ]; then
  ORIGEN="$1"; NOMBRE="$(basename "${ORIGEN%.git}")"
else
  if [ -n "${1:-}" ]; then ORIGEN="$CURSO"   # el ensayo usa la copia local, con lo confirmado en Git
  else ORIGEN="$(git -C "$(ruta_nativa "$CURSO")" remote get-url origin 2>/dev/null || echo "$CURSO")"; fi
  NOMBRE="curso"
  SOLO="${SOLO:-${CLASE#$CURSO/}}"             # el aviso de .env, solo para esta clase
fi
REF="${2:-}"
DESTINO="$CLASE/entrada-limpia/$NOMBRE"

titulo "Entrada limpia de $ORIGEN"
rm -rf "$DESTINO"
mkdir -p "$CLASE/entrada-limpia"
# git.exe en Windows necesita rutas C:/...; ruta_nativa las convierte (en Linux/macOS no cambia nada)
DESTINO_GIT="$(ruta_nativa "$DESTINO")"
if [ -d "$ORIGEN/.git" ]; then
  # Un repositorio local se copia con --no-local para que no reuse nada de tu carpeta de trabajo
  git clone --quiet --no-local ${REF:+--branch "$REF"} "$(ruta_nativa "$ORIGEN")" "$DESTINO_GIT"
else
  git clone --quiet --depth 1 ${REF:+--branch "$REF"} "$ORIGEN" "$DESTINO_GIT"
fi

cd "$DESTINO"
echo "  Carpeta:  $DESTINO"
echo "  Versión:  $(git log -1 --format='%h · %ad · %s' --date=format:'%Y-%m-%d %H:%M')"
echo "  Rama:     $(git rev-parse --abbrev-ref HEAD)"
etiqueta="$(git describe --tags --exact-match 2>/dev/null || true)"
echo "  Etiqueta: ${etiqueta:-(ninguna: anota el commit de arriba como la versión revisada)}"
echo "  Revisado: $(date -u '+%Y-%m-%d %H:%M UTC')"

titulo "Lo que NO llegó (porque no está en Git)"
faltan=0
while IFS= read -r compose; do
  d="$(dirname "$compose")"
  # env_file: .env   (forma corta de Compose)
  for f in $(sed -nE 's/^[[:space:]]*env_file:[[:space:]]*([^[:space:]#]+).*/\1/p' "$compose"); do
    if [ ! -e "$d/$f" ]; then
      printf '  ✘ %s pide %s y no existe en la copia limpia\n' "${compose#./}" "$f"
      faltan=$((faltan+1))
    fi
  done
done < <(find "${SOLO:-.}" -name 'compose*.y*ml' -not -path '*/.git/*' 2>/dev/null)
[ "$faltan" -eq 0 ] && echo "  (ningún archivo de Compose pide un .env que falte)"
echo
echo "Ahora sigue el README de la copia limpia AL PIE DE LA LETRA, sin usar lo que sabes."
echo "Anota en tu acta (plantillas/acta-de-auditoria.md) cada paso: lo que decía, lo que hiciste y lo que pasó."
