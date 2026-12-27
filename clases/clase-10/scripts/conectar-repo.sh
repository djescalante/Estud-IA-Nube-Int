#!/usr/bin/env bash
# Clase 10 · Conecta Argo CD con TU repositorio de entrega
# Crea dos aplicaciones en Argo CD: villa-nube-desarrollo y villa-nube-produccion.
# Desde ese momento, Argo CD mira tu repositorio cada 30 s y deja cada namespace igual a Git.
#
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/conectar-repo.sh https://github.com/TU-USUARIO/villa-nube-entrega
#   bash scripts/conectar-repo.sh URL RAMA          (por defecto: main)
#   bash scripts/conectar-repo.sh URL RAMA RUTA/    (si los entornos están en una subcarpeta)
#
# El repositorio debe ser PÚBLICO: así Argo CD lo lee sin clave.
set -euo pipefail
cd "$(dirname "$0")/.."

url="${1:-}"
rama="${2:-main}"
ruta="${3:-}"
if [ -z "$url" ]; then
  echo "Uso: bash scripts/conectar-repo.sh https://github.com/TU-USUARIO/villa-nube-entrega"
  exit 2
fi
url="${url%/}"           # sin / al final
case "$url" in
  https://*) ;;
  *) echo "✘ Usa la dirección https del repositorio (https://github.com/...), no la de ssh (git@...)."; exit 2 ;;
esac

if ! kubectl get namespace argocd >/dev/null 2>&1; then
  echo "✘ Argo CD no está instalado. Primero:  bash argocd/instalar-argocd.sh"
  exit 1
fi

# ¿Git lo puede leer sin clave? (lo mismo que hará Argo CD)
if ! GIT_TERMINAL_PROMPT=0 git ls-remote "$url" "$rama" >/dev/null 2>&1; then
  echo "✘ No pude leer $url (rama $rama) sin clave."
  echo "  ¿Es público? ¿La dirección está bien escrita? ¿Ya hiciste git push?"
  exit 1
fi

sed -e "/^#/d" -e "s#REPO_URL#$url#g" -e "s#RAMA#$rama#g" -e "s#RUTA#$ruta#g" argocd/aplicaciones.yaml.plantilla \
  | kubectl apply -f -
echo
echo "✔ Argo CD ahora mira $url (rama $rama)."
echo "  En unos segundos:  bash scripts/estado.sh"
