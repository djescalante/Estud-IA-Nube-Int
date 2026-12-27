#!/usr/bin/env bash
# Clase 10 · Abre la página de Argo CD en tu navegador
# Uso, desde la carpeta clases/clase-10 (deja esta terminal abierta mientras la usas):
#   bash scripts/abrir-argocd.sh
# Luego entra a http://localhost:8080 con el usuario admin y la clave que aparece abajo.
# En Codespaces: pestaña PORTS → puerto 8080 → el globo (Open in Browser).
# Para cerrar: Ctrl+C.
set -euo pipefail
clave=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' 2>/dev/null | base64 -d 2>/dev/null || true)
if [ -z "$clave" ]; then
  echo "✘ No encontré la clave inicial. ¿Instalaste Argo CD?  bash argocd/instalar-argocd.sh"
  exit 1
fi
echo "Página:  http://localhost:8080"
echo "Usuario: admin"
echo "Clave:   $clave"
echo
echo "(Esta clave es solo para tu laboratorio. Deja esta terminal abierta; Ctrl+C para cerrar.)"
kubectl -n argocd port-forward svc/argocd-server 8080:80
