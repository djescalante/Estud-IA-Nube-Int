#!/usr/bin/env bash
# Clase 10 · ¿Está todo listo para la clase?
# Uso (en Git Bash, macOS, Linux o Codespaces), desde la carpeta clases/clase-10:
#   bash scripts/verificar-instalacion.sh
# Revisa Docker, minikube, kubectl, Git, el clúster, la memoria, las imágenes y Argo CD.
# No instala ni borra nada.

ok=0; mal=0
bien() { echo "  ✔ $1"; ok=$((ok+1)); }
malo() { echo "  ✘ $1"; echo "    → $2"; mal=$((mal+1)); }
info() { echo "  · $1"; }

echo "1 · Docker"
if docker info >/dev/null 2>&1; then bien "Docker responde ($(docker version --format '{{.Server.Version}}' 2>/dev/null))"
else malo "Docker no responde" "Abre Docker Desktop y espera a que diga Running. En Codespaces ya viene listo."; fi

echo "2 · minikube y kubectl"
if command -v minikube >/dev/null 2>&1; then bien "minikube instalado ($(minikube version --short 2>/dev/null))"
else malo "minikube no está instalado" "Sigue docs/guia-minikube.md (la misma instalación de la Clase 6)."; fi
if command -v kubectl >/dev/null 2>&1; then bien "kubectl instalado"
else malo "kubectl no está instalado" "Windows: winget install Kubernetes.kubectl · macOS: brew install kubectl"; fi

echo "3 · Git y GitHub"
if command -v git >/dev/null 2>&1; then bien "git instalado ($(git --version | awk '{print $3}'))"
else malo "git no está instalado" "Lo instalaste en la Clase 3: https://git-scm.com"; fi
if [ -n "$(git config --global user.name 2>/dev/null)" ]; then bien "git sabe tu nombre: $(git config --global user.name)"
else malo "git no sabe tu nombre" "git config --global user.name \"Tu Nombre\"  y  git config --global user.email tu@correo"; fi

echo "4 · El clúster"
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then bien "minikube está encendido"
else malo "minikube no está encendido" "Escribe: minikube start --driver=docker --memory=4096"; fi
listo=$(kubectl get nodes -o jsonpath='{.items[0].status.conditions[?(@.type=="Ready")].status}' 2>/dev/null)
if [ "$listo" = "True" ]; then bien "El nodo responde y está Ready"
elif [ -n "$listo" ]; then malo "El nodo todavía está arrancando (NotReady)" "Espera un minuto y vuelve a correr este script"
else malo "kubectl no ve el nodo" "Espera un minuto después de minikube start, o: kubectl config use-context minikube"; fi

echo "5 · Memoria del clúster (Argo CD necesita espacio)"
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then
  mem=$(kubectl get node minikube -o jsonpath='{.status.capacity.memory}' 2>/dev/null | sed 's/Ki$//')
  if [ -n "$mem" ] && [ "$mem" -ge 3500000 ] 2>/dev/null; then bien "minikube tiene $((mem/1024)) MB"
  elif [ -n "$mem" ]; then malo "minikube tiene solo $((mem/1024)) MB" "Recomendado 4096 MB: minikube delete && minikube start --driver=docker --memory=4096 (borra el clúster: tendrás que reconstruir las imágenes). Si tu equipo no da, usa Codespaces."
  fi
fi

echo "6 · Las imágenes de Villa Nube en minikube"
if command -v minikube >/dev/null 2>&1 && minikube status >/dev/null 2>&1; then
  imgs=$(minikube image ls 2>/dev/null | grep -c "villa-nube:")
  if [ "$imgs" -ge 4 ]; then bien "Hay $imgs versiones de villa-nube"
  else malo "Hay $imgs versiones de villa-nube (se necesitan 4)" "bash scripts/construir-imagenes.sh"; fi
fi

echo "7 · Argo CD"
if kubectl get namespace argocd >/dev/null 2>&1; then
  listos=$(kubectl -n argocd get deployment argocd-server -o jsonpath='{.status.readyReplicas}' 2>/dev/null)
  if [ "${listos:-0}" -ge 1 ]; then bien "Argo CD instalado y su servidor está listo"
  else malo "Argo CD está instalado pero su servidor no está listo" "Espera 2 minutos o vuelve a correr: bash argocd/instalar-argocd.sh"; fi
else
  info "Argo CD aún no está instalado (puedes adelantarlo en casa: bash argocd/instalar-argocd.sh)"
fi

echo
echo "Resultado: $ok bien, $mal por resolver"
if [ "$mal" -eq 0 ]; then echo "Todo listo para la Clase 10."; else echo "Copia este resultado en el chat del curso si necesitas ayuda."; fi
[ "$mal" -eq 0 ]
