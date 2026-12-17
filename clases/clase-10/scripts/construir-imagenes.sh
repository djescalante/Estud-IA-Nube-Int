#!/usr/bin/env bash
# Clase 10 · Las versiones de Villa Nube dentro de minikube
# Son las mismas de la Clase 6 (1.0.0, 1.1.0, 1.2.0 y 2.0.0). Si ya las construiste
# en la Clase 6 y no borraste minikube, ya las tienes: este script lo revisa primero.
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/construir-imagenes.sh
set -e
cd "$(dirname "$0")/.."
hay=$(minikube image ls 2>/dev/null | grep -c "villa-nube:" || true)
if [ "$hay" -ge 4 ] && [ "${1:-}" != "--de-nuevo" ]; then
  echo "✔ Ya tienes $hay versiones de villa-nube en minikube:"
  minikube image ls | grep "villa-nube:" | sort
  echo "  (para construirlas otra vez: bash scripts/construir-imagenes.sh --de-nuevo)"
  exit 0
fi
bash ../clase-06/scripts/construir-imagenes.sh --todas
