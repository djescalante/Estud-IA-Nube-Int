#!/usr/bin/env bash
# Entrega del equipo Pedal · Pruebas de aceptación de BiciBarrio.
# Uso: bash verificar.sh            (por defecto http://localhost:9100)
#      URL=http://localhost:9100 bash verificar.sh
export MSYS_NO_PATHCONV=1
URL="${URL:-http://localhost:9100}"
fallas=0
prueba() { # NOMBRE ESPERADO OBTENIDO
  if [ "$2" = "$3" ]; then printf '  ✔ %s (%s)\n' "$1" "$3"; else printf '  ✘ %s: esperaba %s y llegó %s\n' "$1" "$2" "${3:-nada}"; fallas=$((fallas+1)); fi
}
cod() { curl -s -o /tmp/bb_cuerpo -w '%{http_code}' --max-time 10 "$@"; }
pedir() { cod -X POST "$URL/prestamos" -H 'Content-Type: application/json' -d "{\"usuario\":\"$1\",\"estacion\":\"$2\"}"; }

# Cada vuelta usa un vecino distinto, para que la regla «un préstamo por persona» no choque
vecino="vecino-$(date +%s)-$RANDOM"

echo "Probando $URL"
prueba "B1 · /salud responde" 200 "$(cod "$URL/salud")"
cod "$URL/estaciones" >/dev/null
prueba "B2 · las estaciones incluyen la Biblioteca" sí "$(grep -q 'Biblioteca' /tmp/bb_cuerpo && echo sí || echo no)"
prueba "B3 · la cancha no tiene bicicletas" 409 "$(pedir "$vecino" cancha)"
prueba "B4 · un préstamo en el parque se crea" 201 "$(pedir "$vecino" parque)"
prueba "B5 · el préstamo dura máximo 120 minutos" 120 "$(grep -oE '"max_minutos": ?[0-9]+' /tmp/bb_cuerpo | grep -oE '[0-9]+$')"
prueba "B6 · la misma persona no puede pedir otra" 409 "$(pedir "$vecino" biblioteca)"

if [ "$fallas" -eq 0 ]; then echo "Resultado: 6 de 6 pruebas pasan."; else echo "Resultado: $fallas prueba(s) fallan."; exit 1; fi
