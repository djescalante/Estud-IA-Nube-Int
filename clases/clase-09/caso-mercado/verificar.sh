#!/usr/bin/env bash
# Clase 9 · Pruebas de aceptación de Mercado Raíces (las mismas que cita el README versión B).
# Uso: bash verificar.sh            (por defecto http://localhost:9000)
#      URL=http://localhost:9100 bash verificar.sh
export MSYS_NO_PATHCONV=1
URL="${URL:-http://localhost:9000}"
fallas=0
prueba() { # NOMBRE ESPERADO OBTENIDO
  if [ "$2" = "$3" ]; then printf '  ✔ %s (%s)\n' "$1" "$3"; else printf '  ✘ %s: esperaba %s y llegó %s\n' "$1" "$2" "$3"; fallas=$((fallas+1)); fi
}
# pedir URL [opciones de curl] → guarda la respuesta en $cuerpo y el código HTTP en $codigo.
# No usa archivos temporales: en Git Bash (Windows) curl y grep no ven el mismo /tmp.
pedir() {
  local r; r="$(curl -s -w '\n%{http_code}' --max-time 10 "$@")"
  codigo="${r##*$'\n'}"; cuerpo="${r%$'\n'*}"
}

echo "Probando $URL"
pedir "$URL/salud"
prueba "M1 · /salud responde" 200 "$codigo"
pedir "$URL/productos"
prueba "M2 · el catálogo trae Papa criolla" sí "$(printf '%s' "$cuerpo" | grep -q 'Papa criolla' && echo sí || echo no)"
pedir -X POST "$URL/pedidos" -H 'Content-Type: application/json' -d '{"cliente":"Prueba","items":[{"producto":"papa-criolla","cantidad":1}]}'
prueba "M3 · un pedido pequeño se rechaza" 422 "$codigo"
printf '%s' "$cuerpo" | grep -o 'Pedido mínimo[^"]*' | sed 's/^/      mensaje: /'
pedir -X POST "$URL/pedidos" -H 'Content-Type: application/json' -d '{"cliente":"Prueba","items":[{"producto":"papa-criolla","cantidad":10}]}'
prueba "M4 · un pedido válido se crea" 201 "$codigo"
id="$(printf '%s' "$cuerpo" | grep -oE '"id": ?"[0-9a-f]+"' | grep -oE '[0-9a-f]{8}' | head -1)"
pedir "$URL/pedidos/${id:-0}"
prueba "M5 · el pedido creado se puede consultar" 200 "$codigo"

if [ "$fallas" -eq 0 ]; then echo "Resultado: 5 de 5 pruebas pasan."; else echo "Resultado: $fallas prueba(s) fallan."; exit 1; fi
