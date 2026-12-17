#!/usr/bin/env bash
# Clase 10 · Mira a Argo CD trabajar hasta que el entorno quede quieto
# Muestra una línea cada vez que algo cambia (sincronía, salud, commit o pods listos).
#
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/esperar.sh desarrollo                    → hasta que quede Synced y Healthy
#   bash scripts/esperar.sh desarrollo Degraded           → hasta que quede Synced y Degraded
#   bash scripts/esperar.sh desarrollo Healthy 3f2a9c1    → además, con ESE commit aplicado
#   MAX=300 bash scripts/esperar.sh produccion            → espera hasta 300 s (por defecto 240)
# Ctrl+C para dejar de mirar (no cambia nada).
entorno="${1:-}"
quiere="${2:-Healthy}"
commit="${3:-}"
max="${MAX:-240}"
[ -n "$entorno" ] || { echo "Uso: bash scripts/esperar.sh desarrollo|produccion [Healthy|Degraded] [COMMIT]"; exit 2; }
app="villa-nube-$entorno"

leer() { kubectl -n argocd get application "$app" -o jsonpath="$1" 2>/dev/null; }
anterior=""; t=0
while :; do
  s=$(leer '{.status.sync.status}'); h=$(leer '{.status.health.status}'); r=$(leer '{.status.sync.revision}' | cut -c1-7)
  listos=$(kubectl -n "$entorno" get deployment villa-nube -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
  pide=$(kubectl -n "$entorno" get deployment villa-nube -o jsonpath='{.spec.replicas}' 2>/dev/null)
  if [ -z "$s" ]; then
    linea="(Argo CD todavía no revisa esta aplicación)"
  else
    linea="$s · $h · commit ${r:--} · pods listos ${listos:-0}/${pide:-?}"
  fi
  if [ "$linea" != "$anterior" ]; then
    printf "  %4ss  %s\n" "$t" "$linea"; anterior="$linea"
  fi
  if [ "$s" = "Synced" ] && [ "$h" = "$quiere" ] && { [ -z "$commit" ] || [ "$r" = "$(echo "$commit" | cut -c1-7)" ]; }; then
    echo "  ✔ $entorno quedó $s y $h (commit $r) en $t s"
    exit 0
  fi
  if [ "$t" -ge "$max" ]; then
    echo "  ✘ Pasaron $max s y $entorno sigue: $linea"
    echo "    Revisa: bash scripts/estado.sh  y  kubectl -n $entorno get pods"
    exit 1
  fi
  sleep 3; t=$((t+3))
done
