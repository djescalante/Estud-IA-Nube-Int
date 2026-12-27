#!/usr/bin/env bash
# Clase 9 · Una prueba que pasa una vez no prueba mucho. Repite verificar.sh varias veces y cuenta.
# Uso: bash repetir.sh [VECES]      (por defecto 10)
export MSYS_NO_PATHCONV=1
VECES="${1:-10}"; pasan=0
cd "$(dirname "$0")"
for i in $(seq 1 "$VECES"); do
  if salida="$(bash verificar.sh 2>&1)"; then pasan=$((pasan+1)); printf '  vuelta %2d: 5 de 5\n' "$i"
  else printf '  vuelta %2d: falla → %s\n' "$i" "$(echo "$salida" | grep '✘' | sed 's/^ *✘ //' | head -1)"; fi
done
echo "Resultado: $pasan de $VECES vueltas pasan completas."
[ "$pasan" -eq "$VECES" ]
