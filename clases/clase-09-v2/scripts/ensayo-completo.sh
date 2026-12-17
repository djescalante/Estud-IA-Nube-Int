#!/usr/bin/env bash
# Clase 9 (versión 2) · Ensayo completo: hace toda la clase de principio a fin desde una entrada
# limpia —el caso del profesor y los tres casos de los equipos, antes y después de corregirlos— y
# guarda lo que muestra la terminal en ejercicios/salidas/ (para quien no puede ejecutarlo).
# Lo corre el pipeline en cada cambio. Tarda unos 8 minutos.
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
silencio() { "$@" >/dev/null 2>&1; }
arrancar() { # COMANDO  (muestra el comando como lo escribe el estudiante y solo las líneas útiles)
  echo "\$ $1"; eval "$1 --quiet-pull" 2>&1 | grep -vE "$filtro" | sed '/^[[:space:]]*$/d'; echo "(código de salida: ${PIPESTATUS[0]})"; }
filtro='Waiting|Creating|Starting|Recreat|Stopping|Removing|Running|^#|^ *=>|load|transferring|DONE|naming|exporting|writing|resolve|Built|Pulled|Network|Container|Volume|Image'

titulo "0 · ¿Está todo instalado?"
bash "$S/verificar-instalacion.sh" 2>&1 | guardar 00-instalacion.txt "bash scripts/verificar-instalacion.sh"

titulo "1 · Entrada limpia (ejercicio 2)"
# En el pipeline se descarga la copia local (lo que está confirmado en Git) en vez de GitHub,
# para ensayar exactamente el commit que se está revisando.
bash "$S/entrada-limpia.sh" "$CURSO" 2>&1 | sed "s#Entrada limpia de $CURSO#Entrada limpia de https://github.com/dlemusg/Estud-IA-Nube-Int#" \
  | tee /tmp/c9_limpia | guardar 01-entrada-limpia.txt "bash scripts/entrada-limpia.sh"
L="$CLASE/entrada-limpia/curso/clases/clase-09-v2"
revisar "la copia limpia existe" "[ -d '$L' ]"
revisar "la copia limpia NO trae .env (no está en Git)" "[ ! -e '$L/caso-mercado/.env' ]"
revisar "entrada-limpia avisa que el caso del profesor pide un .env que no llegó" "grep -q 'caso-mercado/compose.yaml pide .env' /tmp/c9_limpia"
revisar "entrada-limpia avisa del .env de BiciBarrio y de Mercado (equipo Cosecha)" "grep -q 'bici-barrio/compose.yaml pide .env' /tmp/c9_limpia && grep -q 'casos/mercado/compose.yaml pide .env' /tmp/c9_limpia"
revisar "la copia limpia NO trae libros.json (Git lo ignora)" "[ ! -e '$L/casos/biblioteca/sitio/libros.json' ]"

# =====================================================================  El caso del profesor
cd "$L/caso-mercado" || exit 1
silencio docker compose down -v

titulo "2 · Seguir el README versión A al pie de la letra"
{ paso "cd /Users/laura/Documents/nube/mercado"
  echo; echo "# La ruta es del computador de quien escribió el README. Sigo desde la carpeta del caso:"
  paso "docker compose up -d --build"
} | tee /tmp/c9_a | guardar 02-version-a-falla.txt "Siguiendo README-version-a.md desde una entrada limpia"
revisar "la ruta personal no existe en otro computador" "grep -q 'No such file\|No existe\|no such file' /tmp/c9_a"
revisar "Compose se detiene porque falta .env" "grep -q 'env file' /tmp/c9_a"

titulo "3 · Revisión estática de las dos versiones"
bash "$S/auditar.sh" . README-version-a.md 2>&1 | tee /tmp/c9_aud_a | guardar 03-auditar-version-a.txt "bash scripts/auditar.sh caso-mercado caso-mercado/README-version-a.md"
bash "$S/auditar.sh" . README-version-b.md 2>&1 | tee /tmp/c9_aud_b | guardar 03-auditar-version-b.txt "bash scripts/auditar.sh caso-mercado caso-mercado/README-version-b.md"
revisar "la versión A tiene hallazgos (✘)" "grep -q '✘ [1-9]' /tmp/c9_aud_a"
revisar "la versión B no tiene hallazgos (✘ 0)" "grep -q '✘ 0' /tmp/c9_aud_b"

titulo "4 · Seguir el README versión B al pie de la letra"
{ paso "cp .env.ejemplo .env"
  arrancar "docker compose up -d --build --wait"
  paso "docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'"
  paso "bash verificar.sh"
} | tee /tmp/c9_b | guardar 04-version-b.txt "Siguiendo README-version-b.md desde una entrada limpia"
revisar "la API queda (healthy)" "grep -q 'healthy' /tmp/c9_b"
revisar "las 5 pruebas de aceptación pasan" "grep -q '5 de 5 pruebas pasan' /tmp/c9_b"

titulo "5 · La misma versión con dos configuraciones (microtaller)"
cp .env /tmp/c9_env_bueno
{ echo "# Con la configuración que describe el README (copiada de .env.ejemplo):"
  paso "grep -v '^#' .env"
  paso "bash verificar.sh"
  echo; echo "# El mismo commit y la misma imagen, con el .env que alguien tenía en su computador:"
  sed -i.bak 's/^PEDIDO_MINIMO=.*/PEDIDO_MINIMO=0/' .env
  silencio docker compose up -d --wait
  paso "docker compose exec -T mercado printenv PEDIDO_MINIMO"
  paso "bash verificar.sh"
} | tee /tmp/c9_conf | guardar 05-configuracion-distinta.txt "La misma versión con dos configuraciones"
revisar "con PEDIDO_MINIMO=0 la prueba M3 falla (el pedido pequeño entra)" "grep -q 'M3 · un pedido pequeño se rechaza: esperaba 422 y llegó 201' /tmp/c9_conf"
cp /tmp/c9_env_bueno .env; rm -f .env.bak

titulo "6 · Repetir la prueba: antes y después de la corrección (ejercicio 5)"
{ echo "# Antes de la corrección: dos procesos de gunicorn (como trae el Dockerfile del proyecto)"
  silencio docker compose -f compose.yaml -f fallas/dos-procesos.yaml up -d --wait
  paso "docker compose top mercado | grep -c 'gunicorn'"
  paso "bash repetir.sh 10"
  echo; echo "# Después de la corrección (compose.yaml: --workers 1)"
  silencio docker compose up -d --wait
  paso "docker compose top mercado | grep -c 'gunicorn'"
  paso "bash repetir.sh 10"
} | tee /tmp/c9_repetir | guardar 06-repetir-prueba.txt "Repetir la prueba M5 antes y después de la corrección"
revisar "con dos procesos alguna vuelta falla" "grep -q 'Resultado: [0-9] de 10' /tmp/c9_repetir"
revisar "con un proceso las 10 vueltas pasan" "grep -q 'Resultado: 10 de 10' /tmp/c9_repetir"
silencio docker compose down -v

# =====================================================================  Caso 1 · BiciBarrio
cd "$L/casos/bici-barrio" || exit 1
silencio docker compose down -v

titulo "7 · BiciBarrio: seguir el README al pie de la letra"
{ paso "docker compose up -d --build"
  echo; echo "# El README no dice cómo crear el .env. Para poder seguir, el auditor adivina (y lo anota):"
  paso "cp .env.ejemplo .env"
  arrancar "docker compose up -d --build --wait"
  echo; echo "# El README dice que responde en el puerto 3000:"
  paso "curl -s -o /dev/null -w '%{http_code}\n' --max-time 5 http://localhost:3000/salud"
  echo; echo "# ¿Dónde está publicada de verdad?"
  paso "docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'"
  paso "curl -s http://localhost:9100/salud"
} | tee /tmp/c9_bb1 | guardar 10-bici-seguir-readme.txt "BiciBarrio · siguiendo el README desde una entrada limpia"
revisar "BiciBarrio: sin el paso del .env, Compose se detiene" "grep -q 'env file' /tmp/c9_bb1"
revisar "BiciBarrio: el puerto 3000 del README no responde (000)" "grep -q '^000' /tmp/c9_bb1"
revisar "BiciBarrio: la API responde en el 9100 y corre con la etiqueta latest" "grep -q '\"estado\":\"ok\"' /tmp/c9_bb1 && grep -q 'bici-barrio:latest' /tmp/c9_bb1"

titulo "8 · BiciBarrio: pruebas, configuración y repetición"
{ paso "bash verificar.sh"
  echo; echo "# ¿Con qué configuración corre? Se lo pregunto al sistema, no al README:"
  paso "docker compose exec -T bici printenv MAX_MINUTOS"
} | tee /tmp/c9_bb2 | guardar 11-bici-verificar.txt "BiciBarrio · las pruebas y la configuración que corre"
revisar "BiciBarrio: B5 falla porque MAX_MINUTOS=12" "grep -q 'B5 · el préstamo dura máximo 120 minutos: esperaba 120 y llegó 12' /tmp/c9_bb2"
{ echo "# Empiezo de cero (reiniciar borra los préstamos en memoria) y repito las pruebas 6 veces"
  silencio docker compose restart; silencio docker compose up -d --wait
  paso "bash repetir.sh 6"
  echo; echo "# ¿Qué cambió entre la vuelta 4 y la 5? Miro las estaciones:"
  paso "curl -s http://localhost:9100/estaciones"
} | tee /tmp/c9_bb3 | guardar 12-bici-repetir.txt "BiciBarrio · repetir las pruebas 6 veces"
revisar "BiciBarrio: desde la vuelta 5 falla B4 (el parque se queda sin bicicletas)" "grep -q 'vuelta  5: falla → B4' /tmp/c9_bb3 && grep -q '\"id\":\"parque\",\"nombre\":\"Parque principal\",\"bicis\":0' /tmp/c9_bb3"
{ echo "# Presto una bicicleta y anoto el número del préstamo"
  silencio docker compose restart; silencio docker compose up -d --wait
  paso "curl -s -X POST http://localhost:9100/prestamos -H 'Content-Type: application/json' -d '{\"usuario\":\"ana\",\"estacion\":\"biblioteca\"}'"
  echo; echo "# La API se cae y Docker la vuelve a levantar (simulado con restart)"
  paso "docker compose restart >/dev/null 2>&1 && docker compose up -d --wait >/dev/null 2>&1"
  paso "curl -s -X POST http://localhost:9100/prestamos/1/devolucion"
  paso "curl -s http://localhost:9100/estaciones"
} | tee /tmp/c9_bb4 | guardar 13-bici-reinicio.txt "BiciBarrio · ¿el préstamo sobrevive a un reinicio?"
revisar "BiciBarrio: después del reinicio el préstamo ya no existe" "grep -q 'Préstamo no encontrado' /tmp/c9_bb4"
bash "$S/auditar.sh" . 2>&1 | tee /tmp/c9_bb5 | guardar 14-bici-auditar.txt "bash scripts/auditar.sh entrada-limpia/curso/clases/clase-09-v2/casos/bici-barrio"
revisar "BiciBarrio: auditar.sh marca latest y el .env sin instrucción" "grep -q 'latest' /tmp/c9_bb5 && grep -q 'no dice cómo crearlo' /tmp/c9_bb5"

titulo "9 · BiciBarrio: la corrección y la misma prueba repetida"
{ echo "# Corrección 1 (configuración): la junta acordó 120 minutos"
  sed -i 's/^MAX_MINUTOS=12$/MAX_MINUTOS=120/' .env.ejemplo
  paso "grep MAX_MINUTOS .env.ejemplo"
  paso "cp .env.ejemplo .env"
  arrancar "docker compose up -d --wait"
  paso "bash verificar.sh"
  echo; echo "# Corrección 2 (la prueba): verificar.sh devuelve la bicicleta al final, para poder repetirla"
  python3 - <<'PY'
p='verificar.sh'; s=open(p).read()
s=s.replace('prueba "B4 · un préstamo en el parque se crea" 201 "$(pedir "$vecino" parque)"\n',
 'prueba "B4 · un préstamo en el parque se crea" 201 "$(pedir "$vecino" parque)"\nid="$(grep -oE \'"id": ?"[0-9]+"\' /tmp/bb_cuerpo | grep -oE \'[0-9]+\')"\n')
s=s.replace('\nif [ "$fallas" -eq 0 ]; then echo "Resultado: 6 de 6',
 'prueba "B7 · la bicicleta se devuelve" 200 "$(cod -X POST "$URL/prestamos/${id:-0}/devolucion")"\n\nif [ "$fallas" -eq 0 ]; then echo "Resultado: 7 de 7')
open(p,'w').write(s)
PY
  sed -i 's/vuelta %2d: 6 de 6/vuelta %2d: 7 de 7/' repetir.sh
  paso "git diff --stat"
  silencio docker compose restart; silencio docker compose up -d --wait
  paso "bash repetir.sh 6"
} | tee /tmp/c9_bb6 | guardar 15-bici-correccion.txt "BiciBarrio · corrección y prueba repetida"
revisar "BiciBarrio corregido: 6 de 6 pruebas con MAX_MINUTOS=120" "grep -q 'Resultado: 6 de 6 pruebas pasan' /tmp/c9_bb6"
revisar "BiciBarrio corregido: las 6 vueltas pasan completas" "grep -q 'Resultado: 6 de 6 vueltas pasan completas' /tmp/c9_bb6"
silencio docker compose down -v

# =====================================================================  Caso 2 · Biblioteca La Esquina
cd "$L/casos/biblioteca" || exit 1
silencio docker compose down -v

titulo "10 · Biblioteca: seguir el README al pie de la letra"
{ echo '$ cd C:\Users\camila\Documentos\biblioteca'; cd 'C:\Users\camila\Documentos\biblioteca' 2>&1 | sed 's/^.*line [0-9]*: /bash: /'; echo "(código de salida: 1)"
  echo; echo "# Es una ruta de Windows del computador de quien lo escribió. Sigo desde la carpeta del caso:"
  arrancar "docker compose up -d --build --wait"
  paso "docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'"
  echo; echo "# «Abre http://localhost:9200 y verás el catálogo con sus 8 libros». La página pide libros.json:"
  paso "curl -s http://localhost:9200/ | grep -E '<h1>|catalogo.js'"
  paso "curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9200/libros.json"
} | tee /tmp/c9_bl1 | guardar 20-biblioteca-seguir-readme.txt "Biblioteca La Esquina · siguiendo el README desde una entrada limpia"
revisar "Biblioteca: arranca (healthy) pero libros.json responde 404" "grep -q 'healthy' /tmp/c9_bl1 && grep -q '^404' /tmp/c9_bl1"
{ paso "bash verificar.sh"
} | tee /tmp/c9_bl2 | guardar 21-biblioteca-verificar.txt "Biblioteca La Esquina · las pruebas (el README no las menciona)"
revisar "Biblioteca: L3, L4 y L5 fallan" "grep -q 'Resultado: 3 prueba(s) fallan' /tmp/c9_bl2"
bash "$S/auditar.sh" . 2>&1 | tee /tmp/c9_bl3 | guardar 22-biblioteca-auditar.txt "bash scripts/auditar.sh entrada-limpia/curso/clases/clase-09-v2/casos/biblioteca"
revisar "Biblioteca: auditar.sh marca la ruta personal y la imagen base sin versión" "grep -q 'rutas de un computador personal' /tmp/c9_bl3 && grep -q 'base no tiene versión fija: nginx' /tmp/c9_bl3"

titulo "11 · Biblioteca: la causa, la corrección y una afirmación"
{ echo "# ¿Por qué no llegó libros.json?"
  paso "ls sitio"
  paso "git check-ignore -v sitio/libros.json"
  echo; echo "# Corrección: generar el catálogo y reconstruir la imagen (el paso que faltaba en el README)"
  paso "bash generar-catalogo.sh"
  arrancar "docker compose up -d --build --wait"
  paso "bash verificar.sh"
  echo; echo "# Afirmación: «el catálogo se actualiza solo cada vez que se presta un libro»."
  echo "# La bibliotecaria marca «Cien años de soledad» como prestado en la hoja de cálculo:"
  paso "sed -i 's/^Cien años de soledad;Gabriel García Márquez;si/Cien años de soledad;Gabriel García Márquez;no/' datos/catalogo.csv"
  paso "curl -s http://localhost:9200/libros.json | grep -c '\"disponible\": false'"
  echo "# Sigue diciendo 3: la página no cambia hasta generar el catálogo y reconstruir la imagen."
  paso "git checkout -- datos/catalogo.csv"
} | tee /tmp/c9_bl4 | guardar 23-biblioteca-correccion.txt "Biblioteca La Esquina · causa, corrección y la afirmación «se actualiza solo»"
revisar "Biblioteca: Git ignora sitio/libros.json" "grep -q '.gitignore:2:sitio/libros.json' /tmp/c9_bl4"
revisar "Biblioteca corregida: 5 de 5 pruebas" "grep -q 'Resultado: 5 de 5 pruebas pasan' /tmp/c9_bl4"
revisar "Biblioteca: «se actualiza solo» queda contradicha (sigue en 3)" "grep -A1 'grep -c' /tmp/c9_bl4 | grep -q '^3$'"
silencio docker compose down -v

# =====================================================================  Caso 3 · Mercado Raíces (equipo Cosecha)
cd "$L/casos/mercado" || exit 1
silencio docker compose down -v

titulo "12 · Mercado (Cosecha): seguir el README al pie de la letra"
{ paso "cp .env.ejemplo .env"
  arrancar "docker compose up -d --build --wait"
  paso "bash verificar.sh"
  echo; echo "# El README dice 20 000 pesos. ¿Qué corre?"
  paso "docker compose exec -T mercado printenv PEDIDO_MINIMO"
} | tee /tmp/c9_mc1 | guardar 30-mercado-seguir-readme.txt "Mercado Raíces (equipo Cosecha) · siguiendo el README desde una entrada limpia"
revisar "Mercado: arranca, pero M3 falla (201) porque PEDIDO_MINIMO=2000" "grep -q 'M3 · un pedido pequeño se rechaza: esperaba 422 y llegó 201' /tmp/c9_mc1 && grep -q '^2000$' /tmp/c9_mc1"
bash "$S/auditar.sh" . 2>&1 | tee /tmp/c9_mc2 | guardar 31-mercado-auditar.txt "bash scripts/auditar.sh entrada-limpia/curso/clases/clase-09-v2/casos/mercado"
revisar "Mercado: auditar.sh encuentra el token en .env.ejemplo" "grep -q 'WHATSAPP_TOKEN' /tmp/c9_mc2"

titulo "13 · Mercado (Cosecha): la reversión «ya probada» y el reinicio"
{ echo "# El README: «se vuelve a la versión anterior, la 0.3.0, en un solo comando. Ya está probado»"
  paso "git tag"
  paso "docker image ls mercado-raices --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.CreatedSince}}'"
  echo "# No hay etiqueta ni imagen 0.3.0. Sigo el README:"
  arrancar "MERCADO_VERSION=0.3.0 docker compose up -d --wait"
  paso "docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}'"
  echo; echo "# «Funcionó». ¿De dónde salió la 0.3.0?"
  paso "docker image ls mercado-raices --format 'table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.CreatedSince}}'"
  echo "# La 0.3.0 se creó DESPUÉS de la 0.4.1: Compose la construyó en ese momento con el código de hoy."
  echo "# ¿Tiene el mismo contenido? Comparo la huella de las capas de las dos imágenes:"
  paso "docker image inspect mercado-raices:0.4.1 --format '{{json .RootFS.Layers}}' | sha256sum | cut -c1-12"
  paso "docker image inspect mercado-raices:0.3.0 --format '{{json .RootFS.Layers}}' | sha256sum | cut -c1-12"
  echo "# La misma huella: es el mismo código con otra etiqueta. La «reversión» no volvió a nada."
  silencio docker compose up -d --wait
} | tee /tmp/c9_mc3 | guardar 32-mercado-reversion.txt "Mercado Raíces (equipo Cosecha) · la reversión que dice estar probada"
revisar "Mercado: la 0.3.0 tiene las mismas capas que la 0.4.1" "[ \"\$(docker image inspect -f '{{json .RootFS.Layers}}' mercado-raices:0.3.0)\" = \"\$(docker image inspect -f '{{json .RootFS.Layers}}' mercado-raices:0.4.1)\" ]"
{ echo "# Creo un pedido válido y anoto su número"
  pedido="$(curl -s -X POST localhost:9300/pedidos -H 'Content-Type: application/json' -d '{"cliente":"Tienda La 14","items":[{"producto":"cafe","cantidad":2}]}')"
  echo "\$ curl -s -X POST localhost:9300/pedidos -d '{\"cliente\":\"Tienda La 14\",\"items\":[{\"producto\":\"cafe\",\"cantidad\":2}]}'"
  echo "$pedido"
  id="$(echo "$pedido" | grep -oE '"id": ?"[0-9a-f]+"' | grep -oE '[0-9a-f]{8}')"
  echo; echo "# La API se cae y Docker la vuelve a levantar (simulado con restart)"
  paso "docker compose restart mercado >/dev/null 2>&1 && docker compose up -d --wait >/dev/null 2>&1"
  echo "\$ curl -s localhost:9300/pedidos/$id"; curl -s "localhost:9300/pedidos/$id"; echo
} | tee /tmp/c9_mc4 | guardar 33-mercado-reinicio.txt "Mercado Raíces (equipo Cosecha) · ¿el pedido sobrevive a un reinicio?"
revisar "Mercado: después del reinicio el pedido ya no existe" "grep -q 'Pedido no encontrado' /tmp/c9_mc4"

titulo "14 · Mercado (Cosecha): la corrección y la misma prueba repetida"
{ echo "# Corrección: el pedido mínimo que dice el README, y el token fuera del repositorio"
  sed -i 's/^PEDIDO_MINIMO=2000$/PEDIDO_MINIMO=20000/; s/^WHATSAPP_TOKEN=.*/WHATSAPP_TOKEN=pon-aqui-el-token-real-solo-en-tu-.env/' .env.ejemplo
  paso "git diff .env.ejemplo"
  paso "cp .env.ejemplo .env"
  arrancar "docker compose up -d --wait"
  paso "docker compose exec -T mercado printenv PEDIDO_MINIMO"
  paso "bash verificar.sh"
} | tee /tmp/c9_mc5 | guardar 34-mercado-correccion.txt "Mercado Raíces (equipo Cosecha) · corrección y prueba repetida"
revisar "Mercado corregido: 5 de 5 pruebas" "grep -q 'Resultado: 5 de 5 pruebas pasan' /tmp/c9_mc5"
silencio docker compose down -v

titulo "15 · Apagar"
cd "$CLASE" && rm -rf "$CLASE/entrada-limpia"
ok "copia limpia borrada"

titulo "Resultado del ensayo"
if [ "$errores" -eq 0 ]; then
  echo "Todo se comportó como dice la guía." | tee "$SALIDAS/resumen.txt"
else
  echo "$errores comprobación(es) no salieron como dice la guía." | tee "$SALIDAS/resumen.txt"; exit 1
fi
