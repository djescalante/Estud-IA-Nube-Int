#!/usr/bin/env bash
# Clase 10 · Corre las pruebas de aceptación de Villa Nube contra un entorno
# Son las mismas P1 a P4 de la Clase 3 (clases/clase-06/villa-nube/scripts/verificar.sh):
#   P1 /salud · P2 /listo · P3 radicar y consultar · P4 la regla del documento vencido
#
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/probar-entorno.sh desarrollo
#   bash scripts/probar-entorno.sh produccion
#
# Abre un túnel temporal (kubectl port-forward) al Service del entorno, prueba y lo cierra.
# El túnel escoge un pod LISTO del Service.
set -uo pipefail
cd "$(dirname "$0")/.."

entorno="${1:-}"
case "$entorno" in
  desarrollo) puerto=8091 ;;
  produccion) puerto=8092 ;;
  *) echo "Uso: bash scripts/probar-entorno.sh desarrollo|produccion"; exit 2 ;;
esac

verificar="../clase-06/villa-nube/scripts/verificar.sh"
[ -f "$verificar" ] || { echo "✘ No encuentro $verificar. ¿Hiciste git pull en la carpeta del curso?"; exit 1; }

if ! kubectl -n "$entorno" get service villa-nube >/dev/null 2>&1; then
  echo "✘ El entorno $entorno todavía no tiene el Service villa-nube. Mira: bash scripts/estado.sh"
  exit 1
fi

kubectl -n "$entorno" port-forward service/villa-nube "$puerto:80" >/dev/null 2>&1 &
tunel=$!
trap 'kill $tunel 2>/dev/null' EXIT
for _ in $(seq 1 20); do
  curl -s -o /dev/null "http://127.0.0.1:$puerto/salud" && break
  sleep 0.5
done

echo "Entorno: $entorno"
URL="http://127.0.0.1:$puerto" bash "$verificar"
