#!/usr/bin/env bash
# Entrega del equipo Página · Pruebas de aceptación del catálogo.
# Uso: bash verificar.sh            (por defecto http://localhost:9200)
export MSYS_NO_PATHCONV=1
URL="${URL:-http://localhost:9200}"
fallas=0
prueba() { # NOMBRE ESPERADO OBTENIDO
  if [ "$2" = "$3" ]; then printf '  ✔ %s (%s)\n' "$1" "$3"; else printf '  ✘ %s: esperaba %s y llegó %s\n' "$1" "$2" "${3:-nada}"; fallas=$((fallas+1)); fi
}
cod() { curl -s -o /tmp/bl_cuerpo -w '%{http_code}' --max-time 10 "$@"; }

echo "Probando $URL"
prueba "L1 · la página responde" 200 "$(cod "$URL/")"
prueba "L2 · la página dice Biblioteca La Esquina" sí "$(grep -q 'Biblioteca La Esquina' /tmp/bl_cuerpo && echo sí || echo no)"
prueba "L3 · el catálogo (libros.json) responde" 200 "$(cod "$URL/libros.json")"
prueba "L4 · el catálogo tiene los 8 libros" 8 "$(grep -c '"titulo"' /tmp/bl_cuerpo)"
prueba "L5 · los prestados se marcan (3)" 3 "$(grep -c '"disponible": false' /tmp/bl_cuerpo)"

if [ "$fallas" -eq 0 ]; then echo "Resultado: 5 de 5 pruebas pasan."; else echo "Resultado: $fallas prueba(s) fallan."; exit 1; fi
