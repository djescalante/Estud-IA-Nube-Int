# Salidas guardadas de la Clase 10

Lo que mostró la terminal en un **ensayo real de toda la clase** (16 de diciembre de 2026), corrido por GitHub Actions con minikube v1.39.0, Kubernetes v1.37.0 y Argo CD v3.6.7. El ensayo lo hace `scripts/ensayo-completo.sh` y se repite cada vez que cambia la carpeta `clases/clase-10` (workflow `.github/workflows/clase-10-gitops.yml`).

Úsalas si no pudiste instalar (pista B) o para comparar con lo que ves tú. Escribe en tu evidencia «analizado con salidas guardadas»: es válido.

**Dos diferencias con tu computador:**

- En el ensayo, el «repositorio de entrega» es una rama temporal del repositorio del curso (se borra al final), por eso `conectar-repo.sh` dice `Estud-IA-Nube-Int`. Tú usas tu `villa-nube-entrega`.
- Los commits con autor `github-actions[bot]` son los que hace el workflow **Promover versión**. En el ensayo no hubo botón de aprobación: la decisión de rechazar la 1.2.0 y la de aprobar la 1.1.0 se anotan con `#`.

| Archivo | Ejercicio | Qué muestra |
|---|---|---|
| `00-instalacion.txt` | Alistamiento | `verificar-instalacion.sh` antes de instalar Argo CD |
| `01-instalar-argocd.txt` | 2 · paso 4 | La instalación de Argo CD y sus pods |
| `02-crear-repo.txt` | 2 · pasos 1 y 2 | La plantilla convertida en repositorio y lo que arma kustomize |
| `03-primer-sync.txt` | 2 · pasos 5 a 8 | Las dos aplicaciones, el primer sync, el estado y las pruebas de producción |
| `04-promover-1-2-0.txt` | 3 | La promoción de la 1.2.0: *Healthy* en Argo CD y la P3 en rojo |
| `05-revertir-con-git.txt` | 4 · parte A | `git revert` y la vuelta a la 1.0.0 |
| `06-version-1-1-0-degraded.txt` | 4 · parte B | La 1.1.0 sin su variable: *Degraded* y el registro del pod |
| `07-arreglo-en-git.txt` | 4 · parte C | La configuración arreglada en Git |
| `08-produccion-sin-configuracion.txt` | 4 · parte D | Producción *Degraded*, la ciudadanía atendida por la 1.0.0 y el arreglo |
| `09-autorreparacion.txt` | 5 · paso 1 | `kubectl scale` a 5 y Argo CD de vuelta a 2 |
| `10-arreglo-a-mano.txt` | 5 · paso 2 | `kubectl set image` deshecho por Argo CD |
| `11-historial.txt` | 5 · paso 3 | El historial de Git y el de Argo CD |
| `resumen.txt` | — | Versiones y estado final |
