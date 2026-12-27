#!/usr/bin/env bash
# Clase 10 · Crea tu repositorio de entrega a partir de la plantilla
# Copia clases/clase-10/plantilla-entrega a una carpeta NUEVA (fuera de la carpeta del curso),
# la convierte en un repositorio Git con la rama main y hace el primer commit.
#
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/crear-mi-repo.sh                         → crea ../../../villa-nube-entrega
#   bash scripts/crear-mi-repo.sh RUTA                    → la crea donde digas
#   bash scripts/crear-mi-repo.sh RUTA URL_DE_GITHUB      → además la conecta y hace git push
#
# Antes de usar la URL: crea en GitHub un repositorio VACÍO y PÚBLICO llamado villa-nube-entrega
# (sin README, sin .gitignore, sin licencia). La guía de la Clase 10 lo muestra paso a paso.
set -euo pipefail
cd "$(dirname "$0")/.."
curso="$(cd ../.. && pwd)"

destino="${1:-$curso/../villa-nube-entrega}"
url="${2:-}"

if [ -e "$destino" ]; then
  echo "✘ $destino ya existe. Bórrala o escoge otra ruta:"
  echo "  bash scripts/crear-mi-repo.sh ../../../otra-carpeta"
  exit 1
fi

mkdir -p "$destino"
cp -r plantilla-entrega/. "$destino/"
destino="$(cd "$destino" && pwd)"
cd "$destino"

git init -q
git checkout -q -b main 2>/dev/null || git branch -M main
git add -A
git commit -q -m "Villa Nube: desarrollo y produccion en 1.0.0"
echo "✔ Repositorio creado en: $destino"
git log --oneline -1

if [ -n "$url" ]; then
  url="${url%/}"
  git remote add origin "$url"
  git push -u origin main
  echo
  echo "✔ Subido a $url"
  echo "  Siguiente: bash scripts/conectar-repo.sh $url   (desde clases/clase-10)"
else
  echo
  echo "Siguiente: crea el repositorio vacío y público en GitHub y luego, en $destino:"
  echo "  git remote add origin https://github.com/TU-USUARIO/villa-nube-entrega"
  echo "  git push -u origin main"
fi
