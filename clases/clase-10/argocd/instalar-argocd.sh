#!/usr/bin/env bash
# Clase 10 · Instala Argo CD dentro de tu minikube
# Uso, desde la carpeta clases/clase-10:
#   bash argocd/instalar-argocd.sh
#
# Qué hace (tarda de 2 a 5 minutos la primera vez: descarga las imágenes de Argo CD):
#   1. crea el namespace "argocd" e instala la versión fija ARGOCD_VERSION
#   2. ajustes de laboratorio:
#        - revisa Git cada 30 s (por defecto son 2 o 3 minutos)
#        - la página web sin HTTPS (solo dentro de tu computador), para entrar sin advertencias
#        - apaga tres piezas que hoy no usamos (inicio de sesión con Google/GitHub,
#          notificaciones y generador de aplicaciones) para ahorrar memoria
#   3. espera a que todo quede listo
# Es seguro correrlo dos veces: si ya está instalado, solo vuelve a aplicar lo mismo.
set -euo pipefail

# Versión fija (Clase 9: lo que no tiene versión no se puede reproducir)
ARGOCD_VERSION="${ARGOCD_VERSION:-v3.6.7}"
URL="https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"

if ! kubectl get nodes >/dev/null 2>&1; then
  echo "✘ kubectl no ve el clúster. Enciende minikube:  minikube start"
  exit 1
fi

echo "1 · Instalando Argo CD ${ARGOCD_VERSION}"
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f - >/dev/null
# --server-side: los manifiestos de Argo CD son grandes y así lo recomienda su documentación
kubectl apply -n argocd --server-side --force-conflicts -f "$URL" >/dev/null
echo "  ✔ manifiestos aplicados"

echo "2 · Ajustes de laboratorio"
kubectl -n argocd patch configmap argocd-cm --type merge \
  -p '{"data":{"timeout.reconciliation":"30s","timeout.reconciliation.jitter":"0s"}}' >/dev/null
kubectl -n argocd patch configmap argocd-cmd-params-cm --type merge \
  -p '{"data":{"server.insecure":"true"}}' >/dev/null
for d in argocd-dex-server argocd-notifications-controller argocd-applicationset-controller; do
  kubectl -n argocd scale deployment "$d" --replicas=0 >/dev/null 2>&1 || true
done
# Los ajustes se leen al arrancar: reiniciamos las piezas que los usan
kubectl -n argocd rollout restart deployment argocd-repo-server argocd-server >/dev/null
kubectl -n argocd rollout restart statefulset argocd-application-controller >/dev/null
echo "  ✔ revisar Git cada 30 s · página sin HTTPS · piezas sin usar apagadas"

echo "3 · Esperando a que Argo CD quede listo (hasta 5 minutos)"
kubectl -n argocd rollout status deployment argocd-redis --timeout=300s >/dev/null
kubectl -n argocd rollout status deployment argocd-repo-server --timeout=300s >/dev/null
kubectl -n argocd rollout status deployment argocd-server --timeout=300s >/dev/null
kubectl -n argocd rollout status statefulset argocd-application-controller --timeout=300s >/dev/null
echo "  ✔ Argo CD listo"
sleep 5   # deja terminar las copias viejas que reemplazó el reinicio
echo
kubectl -n argocd get pods --field-selector=status.phase=Running
echo
echo "Siguiente paso: conecta tu repositorio →  bash scripts/conectar-repo.sh https://github.com/TU-USUARIO/villa-nube-entrega"
