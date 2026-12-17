#!/usr/bin/env bash
# Clase 10 · Pídele a Argo CD que revise Git AHORA (sin esperar los 30 s)
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/sincronizar-ya.sh
# Es lo mismo que el botón "Refresh" de la página de Argo CD. No cambia nada por sí solo:
# si Git cambió, la sincronización automática hace el resto.
for entorno in desarrollo produccion; do
  kubectl -n argocd annotate application "villa-nube-$entorno" argocd.argoproj.io/refresh=normal --overwrite >/dev/null 2>&1 \
    && echo "  ↻ villa-nube-$entorno: revisando Git"
done
