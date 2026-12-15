#!/usr/bin/env bash
# Clase 9 · Ensayo completo: hace la auditoría del caso Mercado Raíces de principio a fin, desde
# una entrada limpia, y guarda lo que muestra la terminal en ejercicios/salidas/ (para quien no
# puede ejecutarlo). Lo corre el pipeline en cada cambio. Tarda unos 4 minutos.
# Uso: bash scripts/ensayo-completo.sh
set -uo pipefail
source "$(dirname "$0")/comun.sh"
S="$CLASE/scripts"
SALIDAS="$CLASE/ejercicios/salidas"
mkdir -p "$SALIDAS"
errores=0

guardar() { # ARCHIVO TÍTULO  (lee la salida por la entrada estándar; quita las rutas de este computador)
  { echo "# $2"; echo "# Ensayo real del laboratorio · $(date -u '+%Y-%m-%d %H:%M UTC')"; echo
    sed -e "s#$CLASE/entrada-limpia/curso/#(copia limpia)/#g" -e "s#$CURSO/#(curso)/#g" -e "s#$CURSO#(curso)#g" -e 's#^.*ensayo-completo.sh: line [0-9]*: #bash: #'; } > "$SALIDAS/$1"
  echo "  → $1"
}
revisar() { # DESCRIPCIÓN CONDICIÓN
  if eval "$2"; then ok "$1"; else mal "$1"; errores=$((errores+1)); fi
}
paso() { echo "\$ $*"; eval "$*" 2>&1; echo "(código de salida: $?)"; }

titulo "0 · ¿Está todo instalado?"
bash "$S/verificar-instalacion.sh" 2>&1 | guardar 00-instalacion.txt "bash scripts/verificar-instalacion.sh"

titulo "1 · Entrada limpia"
SOLO=clases/clase-09/caso-mercado bash "$S/entrada-limpia.sh" 2>&1 | tee /tmp/c9_limpia | guardar 01-entrada-limpia.txt "bash scripts/entrada-limpia.sh"
LIMPIA="$CLASE/entrada-limpia/curso/clases/clase-09/caso-mercado"
revisar "la copia limpia existe" "[ -d '$LIMPIA' ]"
revisar "la copia limpia NO trae .env (no está en Git)" "[ ! -e '$LIMPIA/.env' ]"
revisar "entrada-limpia avisa que compose.yaml pide un .env que no llegó" "grep -q 'pide .env y no existe' /tmp/c9_limpia"

cd "$LIMPIA" || exit 1
docker compose down -v >/dev/null 2>&1

titulo "2 · Seguir el README versión A al pie de la letra"
{ paso "cd /Users/laura/Documents/nube/mercado"
  echo; echo "# La ruta es del computador de quien escribió el README. Sigo desde la carpeta del caso:"
  paso "docker compose up -d --build"
} | tee /tmp/c9_a | guardar 02-version-a-falla.txt "Siguiendo README-version-a.md desde una entrada limpia"
revisar "la ruta personal no existe en otro computador" "grep -q 'No such file\|No existe\|no such file' /tmp/c9_a"
revisar "Compose se detiene porque falta .env" "grep -q 'env file' /tmp/c9_a"
revisar "no quedó nada corriendo" "[ -z \"\$(docker compose ps -q)\" ]"

titulo "3 · Revisión estática de las dos versiones"
bash "$S/auditar.sh" . README-version-a.md 2>&1 | tee /tmp/c9_aud_a | guardar 03-auditar-version-a.txt "bash scripts/auditar.sh caso-mercado caso-mercado/README-version-a.md"
bash "$S/auditar.sh" . README-version-b.md 2>&1 | tee /tmp/c9_aud_b | guardar 03-auditar-version-b.txt "bash scripts/auditar.sh caso-mercado caso-mercado/README-version-b.md"
revisar "la versión A tiene hallazgos (✘)" "grep -q '✘' /tmp/c9_aud_a"
revisar "la versión B no tiene hallazgos (✘ 0)" "grep -q '✘ 0' /tmp/c9_aud_b"

titulo "4 · Seguir el README versión B al pie de la letra"
{ paso "cp .env.ejemplo .env"
  paso "docker compose up -d --build --wait --quiet-pull 2>&1 | grep -vE 'Waiting|Creating|Starting|^#|^ *=>|load|transferring|DONE|naming|exporting|writing|resolve' "
  paso "docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'"
  paso "bash verificar.sh"
} | tee /tmp/c9_b | guardar 04-version-b.txt "Siguiendo README-version-b.md desde una entrada limpia"
revisar "la API queda (healthy)" "grep -q 'healthy' /tmp/c9_b"
revisar "las 5 pruebas de aceptación pasan" "grep -q '5 de 5 pruebas pasan' /tmp/c9_b"

titulo "5 · ¿Qué configuración se ejecutó? (la que dice el README o otra)"
cp .env /tmp/c9_env_bueno
{ echo "# Con la configuración que describe el README (copiada de .env.ejemplo):"
  paso "cat .env | grep -v '^#'"
  paso "bash verificar.sh"
  echo; echo "# El mismo commit y la misma imagen, con el .env que alguien tenía en su computador:"
  sed -i.bak 's/^PEDIDO_MINIMO=.*/PEDIDO_MINIMO=0/' .env
  docker compose up -d --wait >/dev/null 2>&1
  paso "docker compose exec -T mercado printenv PEDIDO_MINIMO"
  paso "bash verificar.sh"
} | tee /tmp/c9_conf | guardar 05-configuracion-distinta.txt "La misma versión con dos configuraciones"
revisar "con PEDIDO_MINIMO=0 la prueba M3 falla (el pedido pequeño entra)" "grep -q 'M3 · un pedido pequeño se rechaza: esperaba 422 y llegó 201' /tmp/c9_conf"
cp /tmp/c9_env_bueno .env; rm -f .env.bak
docker compose up -d --wait >/dev/null 2>&1

titulo "6 · Falla y recuperación: ¿los pedidos sobreviven a un reinicio?"
{ echo "# Creo un pedido válido y anoto su número"
  echo "\$ curl -s -X POST localhost:9000/pedidos -d '{\"cliente\":\"Tienda La 14\",\"items\":[{\"producto\":\"cafe\",\"cantidad\":2}]}'"
  pedido="$(curl -s -X POST localhost:9000/pedidos -H 'Content-Type: application/json' -d '{"cliente":"Tienda La 14","items":[{"producto":"cafe","cantidad":2}]}')"
  echo "$pedido"
  id="$(echo "$pedido" | grep -oE '"id": ?"[0-9a-f]+"' | grep -oE '[0-9a-f]{8}')"
  echo "\$ curl -s -o /dev/null -w '%{http_code}' localhost:9000/pedidos/$id"; codigo "localhost:9000/pedidos/$id"; echo
  echo; echo "# La API se cae y Docker la vuelve a levantar (simulado con restart)"
  paso "docker compose restart mercado >/dev/null 2>&1 && docker compose up -d --wait >/dev/null 2>&1"
  echo "\$ curl -s localhost:9000/pedidos/$id"; curl -s "localhost:9000/pedidos/$id"; echo
  paso "curl -s -o /dev/null -w '%{http_code}\n' localhost:9000/salud"
} | tee /tmp/c9_reinicio | guardar 06-reinicio-pierde-pedidos.txt "Falla y recuperación: reinicio de la API"
revisar "después del reinicio la API vuelve (salud 200)" "tail -3 /tmp/c9_reinicio | grep -q '^200'"
revisar "después del reinicio el pedido ya no existe (limitación declarada en el README B)" "grep -q 'Pedido no encontrado' /tmp/c9_reinicio"

titulo "7 · Repetir la prueba: antes y después de la corrección"
{ echo "# Antes de la corrección: dos procesos de gunicorn (como trae el Dockerfile del proyecto)"
  docker compose -f compose.yaml -f fallas/dos-procesos.yaml up -d --wait >/dev/null 2>&1
  paso "docker compose top mercado | grep -c 'gunicorn'"
  paso "bash repetir.sh 10"
  echo; echo "# Después de la corrección (compose.yaml: --workers 1)"
  docker compose up -d --wait >/dev/null 2>&1
  paso "docker compose top mercado | grep -c 'gunicorn'"
  paso "bash repetir.sh 10"
} | tee /tmp/c9_repetir | guardar 08-repetir-prueba.txt "Repetir la prueba M5 antes y después de la corrección"
revisar "con dos procesos alguna vuelta falla" "grep -q 'Resultado: [0-9] de 10' /tmp/c9_repetir"
revisar "con un proceso las 10 vueltas pasan" "grep -q 'Resultado: 10 de 10' /tmp/c9_repetir"

titulo "8 · Identificar la versión candidata"
{ paso "git log -1 --format='commit %h · %ad · %s' --date=format:'%Y-%m-%d %H:%M'"
  paso "docker image inspect mercado-raices:0.4.0 --format 'imagen {{slice .Id 7 19}} · creada {{slice .Created 0 16}}'"
  paso "docker compose exec -T mercado pip list 2>/dev/null | grep -iE '^(flask|gunicorn) '"
  echo; echo "# Para la defensa: esta pareja (commit + imagen) es la que se muestra. Se marca con una etiqueta:"
  echo "\$ git tag -a v0.4.0-candidata -m 'Versión para la defensa'   (no se ejecuta en el ensayo)"
} | tee /tmp/c9_version | guardar 09-version-candidata.txt "Qué versión exacta se va a defender"
revisar "la versión candidata tiene commit e imagen" "grep -q '^commit' /tmp/c9_version && grep -q '^imagen ' /tmp/c9_version"

titulo "9 · Apagar"
docker compose down -v 2>&1 | tail -2
cd "$CLASE" && rm -rf "$CLASE/entrada-limpia"

titulo "Resultado del ensayo"
if [ "$errores" -eq 0 ]; then
  echo "Todo se comportó como dice la guía." | tee "$SALIDAS/resumen.txt"
else
  echo "$errores comprobación(es) no salieron como dice la guía." | tee "$SALIDAS/resumen.txt"; exit 1
fi
