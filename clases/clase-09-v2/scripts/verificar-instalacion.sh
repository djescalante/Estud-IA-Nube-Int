#!/usr/bin/env bash
# Clase 9 (versión 2) · ¿Está todo listo? Uso: bash scripts/verificar-instalacion.sh
source "$(dirname "$0")/comun.sh"
fallas=0

echo "Revisando lo que necesitas para la Clase 9"
if command -v git >/dev/null; then ok "git: $(git --version | awk '{print $3}')"; else mal "Falta git"; fallas=$((fallas+1)); fi
if docker version >/dev/null 2>&1; then ok "Docker responde"; else mal "Docker no responde: abre Docker Desktop (o usa Codespaces o las salidas guardadas)"; fallas=$((fallas+1)); fi
if docker compose version >/dev/null 2>&1; then ok "Docker Compose: $(docker compose version --short)"; else mal "Falta Docker Compose v2"; fallas=$((fallas+1)); fi
if command -v curl >/dev/null; then ok "curl instalado"; else mal "Falta curl (usa Git Bash en Windows)"; fallas=$((fallas+1)); fi
for puerto in 9000 9100 9200 9300; do
  if timeout 3 bash -c "echo > /dev/tcp/127.0.0.1/$puerto" 2>/dev/null; then
    mal "El puerto $puerto está ocupado. ¿Quedó encendido un laboratorio de otra clase? (docker ps)"; fallas=$((fallas+1))
  else
    ok "El puerto $puerto está libre"
  fi
done

if [ "$fallas" -eq 0 ]; then
  echo; echo "Todo listo para la Clase 9."
else
  echo; echo "Hay $fallas cosa(s) por resolver. Sin Docker puedes hacer la clase con las salidas guardadas (ejercicios/salidas/)."
  exit 1
fi
