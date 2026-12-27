#!/usr/bin/env bash
# Clase 10 · Ensayo completo de la clase (lo corre GitHub Actions; también sirve en Codespaces)
# Recorre TODO lo que hace un estudiante y guarda lo que muestra la terminal en ejercicios/salidas/:
#   instalación, Argo CD, primer sync, la promoción de 1.2.0 que se detiene antes de producción,
#   la reversión con git revert, 1.1.0 Degraded, el arreglo de configuración en Git, producción
#   sin configuración, la autorreparación y el arreglo «a mano» que Argo CD deshace.
#
# Necesita: minikube encendido, las imágenes construidas y un repositorio GitHub donde pueda
# hacer push de una rama temporal. Variables:
#   ENSAYO_PUSH_URL   URL con permiso de escritura (en Actions: https://x-access-token:TOKEN@github.com/OWNER/REPO)
#   ENSAYO_LEER_URL   la misma URL pública, sin clave (la que lee Argo CD)
#   ENSAYO_RAMA       rama temporal (se crea y se borra al final)
# Uso, desde la carpeta clases/clase-10:
#   bash scripts/ensayo-completo.sh
set -euo pipefail
cd "$(dirname "$0")/.."
CLASE="$(pwd)"
SAL="$CLASE/ejercicios/salidas"
mkdir -p "$SAL"
: "${ENSAYO_PUSH_URL:?falta ENSAYO_PUSH_URL}" "${ENSAYO_LEER_URL:?falta ENSAYO_LEER_URL}" "${ENSAYO_RAMA:?falta ENSAYO_RAMA}"

REPO=/tmp/villa-nube-entrega
actual=""
archivo() { actual="$SAL/$1"; echo "══ $1 · $2"; printf '# %s\n# Ensayo real de la Clase 10 · %s\n\n' "$2" "$(date -u '+%Y-%m-%d %H:%M UTC')" | tee "$actual"; }
nota()    { printf '\n# %s\n' "$*" | tee -a "$actual"; }
# correr "texto que se muestra" comando...   → muestra "$ texto", corre el comando y guarda todo
correr()  { local m="$1"; shift; printf '$ %s\n' "$m" | tee -a "$actual"; "$@" 2>&1 | sed "s#$ENSAYO_PUSH_URL#https://github.com/…#g" | tee -a "$actual"; return "${PIPESTATUS[0]}"; }
# como correr, pero un fallo es parte del ensayo (no lo detiene)
correr_puede_fallar() { correr "$@" || printf '(código de salida %s)\n' "$?" | tee -a "$actual"; }
en_repo() { (cd "$REPO" && "$@"); }
subir()   { en_repo git push -q "$ENSAYO_PUSH_URL" "HEAD:$ENSAYO_RAMA" >/dev/null 2>&1; }
commit_corto() { en_repo git rev-parse --short=7 HEAD; }

borrar_rama() { git push -q "$ENSAYO_PUSH_URL" --delete "$ENSAYO_RAMA" >/dev/null 2>&1 || true; }
trap borrar_rama EXIT

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 00-instalacion.txt "Antes de la clase: verificar la instalación"
correr_puede_fallar "bash scripts/verificar-instalacion.sh" bash scripts/verificar-instalacion.sh

archivo 01-instalar-argocd.txt "Ejercicio 2 · Instalar Argo CD en minikube"
correr "bash argocd/instalar-argocd.sh" bash argocd/instalar-argocd.sh

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 02-crear-repo.txt "Ejercicio 2 · Tu repositorio de entrega desde la plantilla"
correr "bash scripts/crear-mi-repo.sh ../../../villa-nube-entrega" bash scripts/crear-mi-repo.sh "$REPO"
correr "cd villa-nube-entrega && ls" en_repo ls
correr "cat entornos/produccion/kustomization.yaml | grep -v '^#'" en_repo sh -c "grep -v '^#' entornos/produccion/kustomization.yaml"
correr "kubectl kustomize entornos/desarrollo | grep -E 'namespace:|image:|replicas:' " en_repo sh -c "kubectl kustomize entornos/desarrollo | grep -E 'namespace:|image:|replicas:'"
nota "git push -u origin main  (en el ensayo: una rama temporal del repositorio del curso)"
# El token del ensayo no puede subir workflows (.github/workflows): en la rama temporal van sin ellos.
# Argo CD no los necesita; el workflow promover.yml se revisa con actionlint en el job «revisar».
en_repo git rm -rq .github
en_repo git commit -q --amend --no-edit
subir
COMMIT_INICIAL=$(commit_corto)

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 03-primer-sync.txt "Ejercicio 2 · Conectar Argo CD y ver el primer sync"
correr "bash scripts/conectar-repo.sh https://github.com/TU-USUARIO/villa-nube-entrega" bash scripts/conectar-repo.sh "$ENSAYO_LEER_URL" "$ENSAYO_RAMA"
correr "bash scripts/esperar.sh desarrollo Healthy $COMMIT_INICIAL" bash scripts/esperar.sh desarrollo Healthy "$COMMIT_INICIAL"
correr "bash scripts/esperar.sh produccion Healthy $COMMIT_INICIAL" bash scripts/esperar.sh produccion Healthy "$COMMIT_INICIAL"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "kubectl get applications -n argocd" kubectl get applications -n argocd
correr "kubectl get pods -n desarrollo" kubectl get pods -n desarrollo
correr "kubectl get pods -n produccion" kubectl get pods -n produccion
correr "bash scripts/probar-entorno.sh produccion" bash scripts/probar-entorno.sh produccion

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 04-promover-1-2-0.txt "Ejercicio 3 · Promover 1.2.0: desarrollo cambia, producción espera"
nota "Lo que hace el job «Promover a desarrollo» del workflow:"
correr "bash scripts/promover.sh desarrollo 1.2.0" en_repo bash scripts/promover.sh desarrollo 1.2.0
correr "git diff" en_repo git --no-pager diff
en_repo git add -A
en_repo git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "Promover villa-nube 1.2.0 a desarrollo" -m "Motivo: Prueba de la Clase 10"
subir
C=$(commit_corto)
correr "git log --oneline -1" en_repo git --no-pager log --oneline -1
nota "El job «Promover a produccion» queda esperando aprobación. Mientras tanto, Argo CD aplica desarrollo:"
correr "bash scripts/esperar.sh desarrollo Healthy $C" bash scripts/esperar.sh desarrollo Healthy "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
nota "Healthy en Argo CD. ¿Funciona para la ciudadanía? Antes de aprobar, probamos desarrollo:"
correr_puede_fallar "bash scripts/probar-entorno.sh desarrollo" bash scripts/probar-entorno.sh desarrollo
correr "bash scripts/probar-entorno.sh produccion" bash scripts/probar-entorno.sh produccion
nota "Decisión: RECHAZAR la promoción a producción (Reject). Producción sigue en 1.0.0 y nunca vio la 1.2.0."

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 05-revertir-con-git.txt "Ejercicio 4 · Volver atrás es un commit: git revert"
correr "git log --oneline -3" en_repo git --no-pager log --oneline -3
correr "git revert --no-edit HEAD" en_repo git -c user.name="Estudiante" -c user.email="estudiante@ejemplo.invalid" revert --no-edit HEAD
correr "git show --stat HEAD" en_repo git --no-pager show --stat --format='%h %s%n%b' HEAD
correr "git push" subir
C=$(commit_corto)
correr "bash scripts/esperar.sh desarrollo Healthy $C" bash scripts/esperar.sh desarrollo Healthy "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "bash scripts/probar-entorno.sh desarrollo" bash scripts/probar-entorno.sh desarrollo

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 06-version-1-1-0-degraded.txt "Ejercicio 4 · Predice antes de ver: 1.1.0 en desarrollo"
correr "bash scripts/promover.sh desarrollo 1.1.0" en_repo bash scripts/promover.sh desarrollo 1.1.0
en_repo git add -A
en_repo git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "Promover villa-nube 1.1.0 a desarrollo" -m "Motivo: Prueba de la Clase 10"
subir
C=$(commit_corto)
correr "MAX=300 bash scripts/esperar.sh desarrollo Degraded $C" env MAX=300 bash scripts/esperar.sh desarrollo Degraded "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "kubectl get pods -n desarrollo" kubectl get pods -n desarrollo
POD=$(kubectl -n desarrollo get pods -l app=villa-nube --sort-by=.metadata.creationTimestamp -o jsonpath='{.items[-1:].metadata.name}')
correr "kubectl logs -n desarrollo $POD | grep ERROR | tail -2" sh -c "kubectl logs -n desarrollo $POD | grep ERROR | tail -2"
nota "Producción no se enteró: sigue en 1.0.0 atendiendo."
correr "bash scripts/probar-entorno.sh produccion" bash scripts/probar-entorno.sh produccion

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 07-arreglo-en-git.txt "Ejercicio 4 · El arreglo también es un commit: la configuración de desarrollo"
nota "Quitamos el # de las dos líneas de CANAL_ATENCION en entornos/desarrollo/configuracion.yaml"
en_repo sed -i -e 's/^            # - name: CANAL_ATENCION/            - name: CANAL_ATENCION/' \
               -e 's/^            #   value: "ventanilla-virtual"/              value: "ventanilla-virtual"/' entornos/desarrollo/configuracion.yaml
correr "git diff" en_repo git --no-pager diff
en_repo git add -A
en_repo git -c user.name="Estudiante" -c user.email="estudiante@ejemplo.invalid" commit -q -m "desarrollo: CANAL_ATENCION para la 1.1.0"
subir
C=$(commit_corto)
correr "bash scripts/esperar.sh desarrollo Healthy $C" bash scripts/esperar.sh desarrollo Healthy "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "bash scripts/probar-entorno.sh desarrollo" bash scripts/probar-entorno.sh desarrollo

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 08-produccion-sin-configuracion.txt "Ejercicio 4 · Promover 1.1.0 a producción… sin su configuración"
correr "bash scripts/promover.sh produccion 1.1.0" en_repo bash scripts/promover.sh produccion 1.1.0
en_repo git add -A
en_repo git -c user.name="github-actions[bot]" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" \
  commit -q -m "Promover villa-nube 1.1.0 a produccion" -m "Motivo: Prueba de la Clase 10"
subir
C=$(commit_corto)
correr "MAX=300 bash scripts/esperar.sh produccion Degraded $C" env MAX=300 bash scripts/esperar.sh produccion Degraded "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "kubectl get pods -n produccion" kubectl get pods -n produccion
nota "¿La ciudadanía se quedó sin servicio? maxUnavailable: 0 → los pods 1.0.0 siguen atendiendo:"
correr "bash scripts/probar-entorno.sh produccion" bash scripts/probar-entorno.sh produccion
nota "La versión se promovió; la configuración que necesitaba, no. Arreglo: el mismo cambio en produccion."
en_repo sed -i -e 's/^            # - name: CANAL_ATENCION/            - name: CANAL_ATENCION/' \
               -e 's/^            #   value: "ventanilla-virtual"/              value: "ventanilla-virtual"/' entornos/produccion/configuracion.yaml
correr "git diff --stat" en_repo git --no-pager diff --stat
en_repo git add -A
en_repo git -c user.name="Estudiante" -c user.email="estudiante@ejemplo.invalid" commit -q -m "produccion: CANAL_ATENCION para la 1.1.0"
subir
C=$(commit_corto)
correr "bash scripts/esperar.sh produccion Healthy $C" bash scripts/esperar.sh produccion Healthy "$C"
correr "bash scripts/estado.sh" bash scripts/estado.sh
correr "bash scripts/probar-entorno.sh produccion" bash scripts/probar-entorno.sh produccion

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 09-autorreparacion.txt "Ejercicio 5 · Alguien cambia el clúster a mano: más copias"
correr "kubectl scale deployment villa-nube -n produccion --replicas=5" kubectl scale deployment villa-nube -n produccion --replicas=5
correr "kubectl get deployment villa-nube -n produccion" kubectl get deployment villa-nube -n produccion
sleep 20
correr "(20 segundos después) kubectl get deployment villa-nube -n produccion" kubectl get deployment villa-nube -n produccion
correr "kubectl get events -n produccion --field-selector reason=ScalingReplicaSet | tail -3" \
  sh -c "kubectl get events -n produccion --field-selector reason=ScalingReplicaSet --sort-by=.lastTimestamp | tail -3"
correr "bash scripts/estado.sh" bash scripts/estado.sh

archivo 10-arreglo-a-mano.txt "Ejercicio 5 · El «arreglo rápido» del viernes: cambiar la versión sin Git"
correr "kubectl set image deployment/villa-nube api=villa-nube:1.0.0 -n produccion" kubectl set image deployment/villa-nube api=villa-nube:1.0.0 -n produccion
correr "kubectl get deployment villa-nube -n produccion -o jsonpath='{..image}'" sh -c "kubectl get deployment villa-nube -n produccion -o jsonpath='{.spec.template.spec.containers[0].image}'; echo"
sleep 20
correr "(20 segundos después) kubectl get deployment villa-nube -n produccion -o jsonpath='{..image}'" sh -c "kubectl get deployment villa-nube -n produccion -o jsonpath='{.spec.template.spec.containers[0].image}'; echo"
correr "bash scripts/esperar.sh produccion Healthy" bash scripts/esperar.sh produccion Healthy
correr "bash scripts/estado.sh" bash scripts/estado.sh
nota "Argo CD deshizo el cambio a mano: lo único que cuenta es lo que dice Git."

# ──────────────────────────────────────────────────────────────────────────────────────
archivo 11-historial.txt "Ejercicio 5 · El historial: quién cambió qué, cuándo y por qué"
correr "git log --format='%h  %an  %s'" en_repo git --no-pager log --format='%h  %an  %s'
correr "git log --oneline -- entornos/produccion" en_repo git --no-pager log --oneline -- entornos/produccion
correr "kubectl get application villa-nube-produccion -n argocd -o jsonpath='{range .status.history[*]}{.id} {.revision} {.deployedAt}{\"\\n\"}{end}'" \
  sh -c "kubectl get application villa-nube-produccion -n argocd -o jsonpath='{range .status.history[*]}{.id} {.revision} {.deployedAt}{\"\\n\"}{end}' | awk '{print \$1, substr(\$2,1,7), \$3}'"

archivo resumen.txt "Resumen del ensayo"
{
  echo "Argo CD: $(kubectl -n argocd get deployment argocd-server -o jsonpath='{.spec.template.spec.containers[0].image}')"
  echo "minikube: $(minikube version --short 2>/dev/null) · Kubernetes: $(kubectl version 2>/dev/null | grep -i server | awk '{print $3}')"
  echo
  bash scripts/estado.sh
  echo
  echo "Archivos de este ensayo:"
  ls "$SAL" | grep -v -e README -e resumen
} | tee -a "$actual"
echo "✔ Ensayo completo"
