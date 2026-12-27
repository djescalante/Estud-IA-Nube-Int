#!/usr/bin/env bash
# Clase 10 · ¿Qué dice Argo CD de cada entorno?
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/estado.sh
#
# Para cada entorno muestra:
#   SINCRONÍA  Synced = el clúster es igual a Git · OutOfSync = hay diferencias
#   SALUD      Healthy = todo listo · Progressing = cambiando · Degraded = algo no queda listo
#   COMMIT     el commit de Git que Argo CD aplicó (compáralo con git log --oneline)
#   VERSIÓN    la imagen que pide el Deployment
#   PODS       pods listos / pods que pide el Deployment
echo "ENTORNO      SINCRONÍA   SALUD        COMMIT    VERSIÓN   PODS"
for entorno in desarrollo produccion; do
  app="villa-nube-$entorno"
  if ! kubectl -n argocd get application "$app" >/dev/null 2>&1; then
    printf "%-12s %s\n" "$entorno" "(sin aplicación: corre scripts/conectar-repo.sh)"
    continue
  fi
  sync=$(kubectl -n argocd get application "$app" -o jsonpath='{.status.sync.status}')
  salud=$(kubectl -n argocd get application "$app" -o jsonpath='{.status.health.status}')
  rev=$(kubectl -n argocd get application "$app" -o jsonpath='{.status.sync.revision}' | cut -c1-7)
  img=$(kubectl -n "$entorno" get deployment villa-nube -o jsonpath='{.spec.template.spec.containers[0].image}' 2>/dev/null)
  listos=$(kubectl -n "$entorno" get deployment villa-nube -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
  pide=$(kubectl -n "$entorno" get deployment villa-nube -o jsonpath='{.spec.replicas}' 2>/dev/null)
  printf "%-12s %-11s %-12s %-9s %-9s %s\n" "$entorno" "${sync:--}" "${salud:--}" "${rev:--}" "${img#villa-nube:}" "${listos:-0}/${pide:--}"
done
