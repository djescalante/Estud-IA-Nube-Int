# Entrega continua y GitOps, sin miedo

Guía temática de apoyo a la Clase 10. Explica con más calma y más ejemplos lo que se usa en clase (entornos, promoción, aprobaciones, GitOps y Argo CD), y cómo se hace lo mismo con los pipelines propios de AWS, Google Cloud y Azure. No necesitas haberla leído para la clase; sirve para repasar, para profundizar, para los retos y para seguir después del curso.

## 1 · ¿Por qué importa cómo llega un cambio a producción?

En las clases anteriores aprendiste a **construir** (Clase 3), a **validar** (Clase 4), a **describir la infraestructura** (Clase 5), a **actualizar y volver atrás** (Clase 6), a **exponer** (Clase 7) y a **observar** (Clase 8). Falta una pregunta que une todo:

> ¿Cómo pasa una versión del computador de quien la escribió al servicio que usa la ciudadanía, **sin depender de la memoria de una persona** y **dejando rastro de cada paso**?

Si la respuesta es «Laura corre unos comandos», el sistema tiene tres problemas:

1. **Nadie sabe con certeza qué está corriendo.** Lo que dice el repositorio y lo que hay en el clúster pueden ser distintos.
2. **No hay rastro.** ¿Quién cambió la versión? ¿Por qué? ¿Quién lo autorizó?
3. **Volver atrás es adivinar.** «¿Cuál era la versión de antes?»

**Un ejemplo cotidiano.** En un restaurante, el menú impreso dice «bandeja paisa con aguacate». Un viernes se acaba el aguacate y el cocinero, para no parar, lo cambia por tajadas. Nadie actualiza el menú. El lunes llega el aguacate, pero el ayudante nuevo sigue sirviendo tajadas porque «así se hizo el viernes». ¿Qué vale: el menú o lo que sale de la cocina? En un buen restaurante, **el menú manda**, y si algo cambia, **se cambia el menú primero**. Eso es GitOps.

## 2 · Integración continua, entrega continua y despliegue continuo

Tres palabras que se parecen y se confunden:

| Término | Qué significa | En el curso |
|---|---|---|
| **Integración continua (CI)** | Cada cambio se valida automáticamente (pruebas, construcción) apenas llega al repositorio | Clase 4: el workflow que prueba Villa Nube |
| **Entrega continua (CD, *delivery*)** | Cada cambio validado queda **listo** para ir a producción; ir o no es una decisión (a veces humana) | Clase 10: desarrollo automático, producción con aprobación |
| **Despliegue continuo (CD, *deployment*)** | Cada cambio validado **llega solo** a producción, sin aprobación humana | Lo que hacen equipos con muchas pruebas y canary (Clase 6) |

Las dos CD se escriben igual. Cuando alguien diga «CD», pregunta: ¿llega solo o alguien decide?

**No es mejor una que otra.** El despliegue continuo exige pruebas muy buenas, despliegues progresivos y reversión automática. Para la mayoría de equipos que empiezan, **entrega continua con una aprobación bien informada** es el paso correcto.

## 3 · Entornos y promoción

### Qué es un entorno

Un **entorno** es una copia del sistema con un propósito. Los más comunes:

| Entorno | Para qué | Quién lo usa |
|---|---|---|
| **desarrollo** (*dev*) | Probar rápido, romper sin miedo | El equipo |
| **pruebas** o **staging** | Una copia lo más parecida posible a producción para la prueba final | El equipo, QA, a veces usuarios piloto |
| **producción** (*prod*) | El servicio real | La ciudadanía, los clientes |

En la Clase 5 creaste entornos con Terraform y *workspaces*. En la Clase 10 son **namespaces** de Kubernetes, uno por entorno, en el mismo clúster. En una empresa real, producción suele estar en **otro clúster** o incluso en **otra cuenta de nube**, para que un error en desarrollo no la pueda tocar.

### Promover: el mismo artefacto, entorno por entorno

**Promover** es llevar **la misma versión** que ya se probó en un entorno al siguiente. La palabra clave es *la misma*:

- ✔ Se construye la imagen `villa-nube:1.2.0` **una vez**, se prueba en desarrollo y **esa misma** imagen pasa a producción.
- ✘ Se construye una imagen para desarrollo y **otra** para producción «con el mismo código». Ya no es la misma: pudo cambiar una dependencia, la base de la imagen, una variable de construcción.

Por eso en la plantilla de la Clase 10 la promoción solo cambia **una línea**: `newTag`. La imagen no se reconstruye. Y `promover.sh` tiene una regla: **a producción solo llega lo que ya está en desarrollo**.

### Lo que es igual y lo que cambia: base y entornos

Si copias los manifiestos completos para cada entorno, tarde o temprano se diferencian sin que nadie lo note (*drift*, como en la Clase 5). La solución es separar:

```
base/                    lo que es IGUAL en todos los entornos
entornos/desarrollo/     solo lo que CAMBIA: versión, copias, variables
entornos/produccion/
```

La herramienta que usamos se llama **kustomize** y viene dentro de `kubectl`. No es un lenguaje nuevo: son archivos YAML que dicen «toma la base y cámbiale esto». Para ver el resultado final sin clúster:

```bash
kubectl kustomize entornos/produccion
```

Otra herramienta muy usada para lo mismo es **Helm** (plantillas con valores por entorno). Argo CD entiende las dos.

### La configuración también se promueve

El error más común de la Clase 10 (y de la vida real): la versión nueva necesita una variable nueva (`CANAL_ATENCION` en la 1.1.0). Se agrega en desarrollo, funciona, se promueve la versión a producción… y **se olvida la variable**. Producción queda *Degraded*.

Dos formas de evitarlo:

1. **Promover versión y configuración en el mismo cambio** (un pull request que toca los dos).
2. **Que la aplicación no arranque sin su configuración** y que la sonda de *readiness* lo detecte (como la 1.1.0): así el error se ve en el rollout y no en la ciudadanía. Con `maxUnavailable: 0`, los pods viejos siguen atendiendo.

## 4 · Aprobaciones: quién decide y con qué información

### En GitHub: *Environments*

Un *environment* de GitHub es un nombre (por ejemplo `produccion`) al que un job se asocia con `environment: produccion`. Al environment le pones **reglas de protección**:

| Regla | Qué hace | Para qué sirve |
|---|---|---|
| **Required reviewers** | El job se detiene hasta que una de las personas (o equipos) de la lista apruebe. Puedes poner hasta 6 | La aprobación humana |
| **Prevent self-review** | Quien lanzó el workflow no puede aprobarlo | Separación de funciones (bancos, sector público) |
| **Wait timer** | Espera N minutos antes de seguir | Dar tiempo a cancelar, o a que termine una observación |
| **Deployment branches and tags** | Solo ciertas ramas pueden desplegar a ese entorno | Que nadie despliegue a producción desde una rama de prueba |

Además, cada environment puede tener sus propios **secretos y variables**: la clave de producción solo la ven los jobs de producción.

**Disponibilidad.** En repositorios **públicos**, los environments con revisores funcionan en todos los planes. En repositorios **privados** depende del plan de la cuenta o la organización (en los planes gratuitos no está). Por eso en clase el repositorio de entrega es público.

Cuando el job llega a un environment con revisores, GitHub muestra la ejecución como **Waiting** y un botón **Review deployments**. Quien revisa escoge el entorno, puede escribir un comentario y pulsa **Approve and deploy** o **Reject**. La aprobación queda registrada en la ejecución y en la pestaña de *deployments* del repositorio; el workflow de la plantilla además la copia en el mensaje del commit.

### Qué significa aprobar

Una aprobación solo vale lo que vale la información de quien aprueba. «Aprobé porque el pipeline salió verde» no es una decisión: el pipeline ya lo había dicho. Antes de aprobar producción, quien revisa debería ver:

1. **Qué cambia**: la versión, la configuración, el motivo.
2. **Qué pasó en el entorno anterior**: no solo que Argo CD diga *Healthy*, sino las **pruebas de aceptación** de la operación del usuario (P1 a P4). La 1.2.0 es *Healthy* y no deja radicar.
3. **Cómo se vuelve atrás** si sale mal, y cuánto tarda.
4. **Cuándo**: ¿es un buen momento? (no un lunes a las 8 a. m. en una alcaldía, no un viernes a las 6 p. m.).

Si la persona que aprueba no lee código (caso de la alcaldía), la evidencia debe estar en palabras y resultados: «P1 a P4 pasaron en desarrollo a las 10:32 con la 1.1.0; la configuración nueva es `CANAL_ATENCION` y ya está en producción».

### ¿Y si la aprobación humana es «teatro»?

A veces lo es: alguien aprueba sin mirar porque hay veinte aprobaciones al día. Cuando eso pasa, la aprobación da una **falsa sensación de control**. Los equipos que despliegan muchas veces al día la reemplazan por controles automáticos: pruebas de aceptación en el pipeline, **canary** con métricas (Clase 6), **alertas** (Clase 8) y **reversión automática** (herramientas como Argo Rollouts o Flagger). La decisión sigue existiendo; la toma una regla que se escribió con calma, no una persona apurada.

## 5 · GitOps

### La idea

**GitOps** es operar un sistema con Git como **única fuente de verdad**: lo que dice el repositorio es lo que debe estar corriendo, y un programa se encarga, **todo el tiempo**, de que así sea.

La comunidad OpenGitOps lo resume en cuatro principios:

| Principio | En palabras simples | En la Clase 10 |
|---|---|---|
| **Declarativo** | Se describe **cómo debe quedar**, no los pasos para llegar | Los YAML de `base/` y `entornos/` |
| **Versionado e inmutable** | Ese estado deseado vive en un sistema con historial que no se reescribe | Git: cada cambio es un commit con autor y fecha |
| **Extraído automáticamente** | Un agente **trae** el estado deseado desde el repositorio | Argo CD lee el repositorio cada 30 s |
| **Reconciliado continuamente** | El agente compara lo real con lo deseado y corrige la diferencia | *self-heal*: el `kubectl scale` a mano se deshace |

### *Push* contra *pull*

| | *Push* (el pipeline empuja) | *Pull* (GitOps: el clúster jala) |
|---|---|---|
| ¿Quién aplica? | El pipeline corre `kubectl apply` | Un agente dentro del clúster (Argo CD, Flux) |
| ¿Quién tiene la llave del clúster? | El pipeline (y quien lo pueda modificar) | Solo el agente, que vive adentro |
| ¿Cuándo se compara? | Una vez, al desplegar | Siempre |
| ¿Un cambio a mano? | Sobrevive hasta el próximo despliegue (y lo borra sin avisar: el caso del viernes) | Se detecta (*OutOfSync*) y se deshace (*self-heal*) o se alerta |
| ¿Volver atrás? | Correr el despliegue anterior o `rollout undo` | `git revert` |
| ¿Sirve sin Kubernetes? | Sí, para cualquier cosa | Casi siempre es para Kubernetes |

Fíjate en la segunda fila: con GitOps, **el pipeline no necesita credenciales del clúster**. Solo escribe en Git. Eso reduce mucho lo que un atacante podría hacer si se roba el token del pipeline.

### Argo CD y Flux

Son las dos herramientas de GitOps más usadas, y las dos son proyectos graduados de la CNCF (la fundación que también cuida Kubernetes).

- **Argo CD** tiene una página web muy clara: ves cada aplicación, sus objetos, si están sincronizados y sanos, y el historial. Es la que usamos en clase.
- **Flux** no tiene página propia: todo se maneja con archivos y comandos. Es más liviano y muy usado cuando hay muchos clústeres.

## 6 · Argo CD por dentro

### La *Application*

Todo en Argo CD gira alrededor de un objeto `Application` (está en `clases/clase-10/argocd/aplicaciones.yaml.plantilla`). Dice tres cosas:

- **source**: qué mirar (repositorio, rama, carpeta).
- **destination**: dónde aplicarlo (clúster y namespace).
- **syncPolicy**: cómo. Con `automated` aplica solo cuando Git cambia; con `prune: true` borra del clúster lo que borraste de Git; con `selfHeal: true` deshace los cambios a mano.

### Dos preguntas distintas: sincronía y salud

| Estado | Pregunta que responde | Valores |
|---|---|---|
| **Sincronía** (*sync status*) | ¿El clúster es igual a Git? | `Synced`, `OutOfSync` |
| **Salud** (*health status*) | ¿Lo que corre quedó listo? | `Healthy`, `Progressing`, `Degraded`, `Missing`, `Suspended` |

Puedes estar **Synced y Degraded** a la vez (la 1.1.0 sin su variable: se aplicó lo que dice Git, pero no queda lista). Y **Synced y Healthy** con un error que solo ve el usuario (la 1.2.0). Argo CD sabe de sondas y rollouts; **no** sabe si se puede radicar. Eso lo dicen tus pruebas.

### Cada cuánto mira

Por defecto, Argo CD revisa el repositorio cada 2 o 3 minutos (`timeout.reconciliation`, más un pequeño margen al azar). En el laboratorio lo bajamos a 30 s para no esperar. En producción real se configura un **webhook**: GitHub avisa a Argo CD en el momento del `push`, y la revisión periódica queda como respaldo. El botón **Refresh** (o `scripts/sincronizar-ya.sh`) pide una revisión inmediata.

### Volver atrás: Git, no el botón

Argo CD tiene un botón **History and Rollback**. Con la sincronización automática activa **no se puede usar**, y es a propósito: si vuelves atrás en el clúster pero Git sigue diciendo la versión nueva, en 30 s Argo CD la vuelve a poner. La forma GitOps es:

```bash
git revert --no-edit <commit-de-la-promoción>
git push
```

El historial queda completo: la promoción y su reversión, cada una con autor, fecha y motivo.

**Lo que `git revert` no devuelve.** Los **datos**. Si la versión 2.0.0 renombró una columna de la base de datos (Clase 6), volver a la imagen 1.0.0 no deshace ese cambio: la 1.0.0 busca una columna que ya no existe. Los cambios de datos necesitan su propio plan (migraciones que se pueden revertir, o compatibles hacia atrás).

## 7 · Lo mismo con los pipelines de cada nube

Los conceptos son los mismos en todas partes: **construir una vez**, **promover entre entornos**, **aprobar antes de producción** y **dejar rastro**. Cambian los nombres y dónde se escribe la configuración. Los ejemplos siguientes son ilustrativos (no se ejecutan en el curso) y usan Villa Nube.

### GitHub Actions (lo que usaste)

```yaml
jobs:
  produccion:
    needs: desarrollo
    runs-on: ubuntu-latest
    environment: produccion        # ← aquí se detiene si el environment tiene revisores
    steps:
      - uses: actions/checkout@v6
      - run: bash scripts/promover.sh produccion "$VERSION"
```

### AWS: CodeBuild + CodePipeline

**CodeBuild** construye con un archivo `buildspec.yml` en el repositorio:

```yaml
version: 0.2
phases:
  pre_build:
    commands:
      - aws ecr get-login-password | docker login --username AWS --password-stdin $REGISTRO
  build:
    commands:
      - docker build -t $REGISTRO/villa-nube:$CODEBUILD_RESOLVED_SOURCE_VERSION .
  post_build:
    commands:
      - docker push $REGISTRO/villa-nube:$CODEBUILD_RESOLVED_SOURCE_VERSION
```

**CodePipeline** encadena etapas (*stages*): fuente → construcción → desplegar en desarrollo → **aprobación manual** → desplegar en producción. La aprobación es una acción de la categoría `Approval` con el proveedor `Manual`; puede avisar por correo con SNS y la decide alguien con permiso en IAM. Para Kubernetes en AWS (EKS) es común combinar CodePipeline para construir con Argo CD o Flux para aplicar.

### Google Cloud: Cloud Build + Cloud Deploy

**Cloud Build** construye con un `cloudbuild.yaml`:

```yaml
steps:
  - name: gcr.io/cloud-builders/docker
    args: ["build", "-t", "us-central1-docker.pkg.dev/$PROJECT_ID/villa-nube/api:$SHORT_SHA", "."]
images:
  - us-central1-docker.pkg.dev/$PROJECT_ID/villa-nube/api:$SHORT_SHA
```

**Cloud Deploy** hace la promoción entre entornos (*targets*) con un pipeline en serie. Al *target* de producción se le pone `requireApproval: true`:

```yaml
apiVersion: deploy.cloud.google.com/v1
kind: DeliveryPipeline
metadata:
  name: villa-nube
serialPipeline:
  stages:
    - targetId: desarrollo
    - targetId: produccion
---
apiVersion: deploy.cloud.google.com/v1
kind: Target
metadata:
  name: produccion
requireApproval: true
gke:
  cluster: projects/MI-PROYECTO/locations/us-central1/clusters/villa-nube
```

Los comandos son casi la clase entera en tres líneas: `gcloud deploy releases create` (nueva versión, va a desarrollo), `gcloud deploy releases promote` (pide pasar a producción) y `gcloud deploy rollouts approve` (alguien aprueba).

### Azure: Azure Pipelines

En Azure DevOps, un pipeline YAML tiene etapas (*stages*) y trabajos de despliegue que apuntan a un **environment**:

```yaml
stages:
  - stage: Desarrollo
    jobs:
      - deployment: Desplegar
        environment: desarrollo
        strategy:
          runOnce:
            deploy:
              steps:
                - script: bash scripts/promover.sh desarrollo $(VERSION)
  - stage: Produccion
    dependsOn: Desarrollo
    jobs:
      - deployment: Desplegar
        environment: produccion     # ← las aprobaciones se configuran en el environment
        strategy:
          runOnce:
            deploy:
              steps:
                - script: bash scripts/promover.sh produccion $(VERSION)
```

Igual que en GitHub, la aprobación no se escribe en el YAML: se configura en el environment (*Approvals and checks*).

### Tabla de equivalencias

| Concepto | GitHub | AWS | Google Cloud | Azure |
|---|---|---|---|---|
| Construir y probar | GitHub Actions | CodeBuild | Cloud Build | Azure Pipelines |
| Encadenar etapas | Jobs con `needs` | CodePipeline | Cloud Deploy (*delivery pipeline*) | Stages |
| Entorno con reglas | *Environment* | Etapa + acción de aprobación | *Target* | *Environment* |
| Aprobación | *Required reviewers* | Acción `Approval` / `Manual` | `requireApproval` + `rollouts approve` | *Approvals and checks* |
| Registro de imágenes | GHCR | ECR | Artifact Registry | ACR |
| GitOps gestionado | — | EKS con complemento de Argo CD | Config Sync (GKE) | Extensión de Flux (AKS) |

## 8 · Secretos en GitOps

En la plantilla de clase, la clave de la base de datos está escrita en Git (`base/base-de-datos.yaml`). **Es un atajo de laboratorio.** En GitOps real, todo el equipo lee el repositorio, y a veces el repositorio es público: una clave en Git es una clave publicada.

Tres formas comunes de resolverlo:

| Opción | Cómo funciona | Cuándo |
|---|---|---|
| **Sealed Secrets** | Cifras el secreto con una llave pública; en Git va cifrado; solo el controlador dentro del clúster lo puede abrir | Un solo clúster, equipo pequeño |
| **SOPS** | Cifras los valores del YAML con una llave (de la nube o propia); Argo CD o Flux los descifran al aplicar | Quieres el secreto junto a la configuración |
| **External Secrets** | En Git va solo **dónde** está el secreto; el operador lo trae de AWS Secrets Manager, Google Secret Manager o Azure Key Vault | Ya usas un almacén de secretos de la nube |

## 9 · Errores comunes

| Error | Qué pasa | Cómo evitarlo |
|---|---|---|
| Arreglar producción con `kubectl` y no llevarlo a Git | Con *self-heal*, Argo CD lo deshace en segundos; sin él, el siguiente despliegue lo borra | Toda corrección termina en un commit, aunque sea de emergencia |
| Promover la versión y olvidar su configuración | Producción queda *Degraded* (o peor, funcionando mal) | Versión y configuración en el mismo cambio |
| Aprobar porque Argo CD dice *Healthy* | Se aprueba la 1.2.0 | Mirar las pruebas de la operación del usuario |
| Usar la etiqueta `latest` | No se sabe qué versión corre; Git no cambia aunque la imagen sí | Versiones fijas (`1.2.0`) o el *digest* de la imagen |
| Desactivar *self-heal* «porque estorba» | El clúster se aleja de Git sin que nadie lo note | Si algo estorba, se cambia en Git |
| Repositorio de entrega privado sin dar acceso a Argo CD | La aplicación queda en error (*repository not found*) | Credenciales de solo lectura para Argo CD (una *deploy key*) |
| Volver atrás con `rollout undo` teniendo GitOps | Argo CD vuelve a poner la versión de Git | `git revert` |
| Creer que `git revert` arregla los datos | La versión vieja no entiende el esquema nuevo | Migraciones compatibles hacia atrás |

## 10 · Lo que sigue después del curso

Si quieres seguir por este camino, estos son los siguientes pasos naturales (de menor a mayor esfuerzo):

1. **Llevar tu proyecto a un repositorio de entrega** como el de la clase, con dos entornos y aprobación.
2. **Sacar los secretos de Git** con Sealed Secrets o External Secrets.
3. **Webhook** de GitHub a Argo CD para que no espere la revisión periódica.
4. **Imagen construida por CI y versión escrita por CI**: el workflow de la Clase 4 publica la imagen en un registro y abre un pull request que cambia `newTag` en desarrollo.
5. **Despliegue progresivo** con Argo Rollouts: canary por etapas (5 %, 25 %, 100 %) que se revierte solo si suben los errores (Clases 6 y 8 juntas).
6. **Muchos entornos o clústeres** con *ApplicationSets* de Argo CD.
7. **Políticas como código** (Kyverno, OPA Gatekeeper): reglas que impiden aplicar algo que viola una norma (por ejemplo, imágenes `latest` o contenedores como root).
8. **Medir la entrega** con las cuatro métricas DORA: frecuencia de despliegue, tiempo desde el commit hasta producción, porcentaje de cambios que fallan y tiempo para recuperarse.

## 11 · Preguntas para comprobar

1. ¿Cuál es la diferencia entre entrega continua y despliegue continuo? ¿Cuál usaste hoy?
2. ¿Por qué la promoción no reconstruye la imagen?
3. Argo CD dice *Synced* y *Healthy*. ¿Qué te falta saber antes de aprobar producción?
4. ¿Por qué el pipeline de la clase no necesita credenciales del clúster?
5. Alguien corre `kubectl scale deployment villa-nube -n produccion --replicas=5`. ¿Qué pasa con *self-heal* y qué pasaría sin él?
6. ¿Por qué no se usa el botón *Rollback* de Argo CD con la sincronización automática?
7. ¿Qué no se devuelve con `git revert`?
8. En un banco, ¿qué regla de *Environments* usarías para la separación de funciones?

**Respuestas breves.** (1) En la entrega continua el cambio queda listo y alguien decide; en el despliegue continuo llega solo. Hoy, entrega continua. (2) Para que a producción llegue exactamente lo que se probó. (3) Si la operación del usuario funciona: las pruebas de aceptación. (4) Porque solo escribe en Git; quien aplica es Argo CD, desde dentro. (5) Con *self-heal*, Argo CD lo devuelve a 2 en segundos; sin él, la aplicación queda *OutOfSync* hasta que alguien sincronice. (6) Porque Git sigue diciendo la versión nueva y Argo CD la volvería a poner; se revierte en Git. (7) Los cambios de datos y de esquema. (8) *Required reviewers* con *Prevent self-review*.

## Para leer más (fuentes oficiales)

- Principios de GitOps (OpenGitOps): opengitops.dev
- Argo CD: argo-cd.readthedocs.io (conceptos, *Automated Sync Policy*, *Health*)
- Flux: fluxcd.io/flux/concepts
- kustomize: kubectl.docs.kubernetes.io/references/kustomize
- GitHub Environments: docs.github.com → *Managing environments for deployment*
- AWS CodePipeline (aprobaciones manuales): docs.aws.amazon.com/codepipeline → *Manage approval actions*
- Google Cloud Deploy (promoción y aprobación): cloud.google.com/deploy/docs
- Azure Pipelines (*Approvals and checks*): learn.microsoft.com/azure/devops/pipelines/process/approvals
- Las cuatro métricas DORA: dora.dev

> Material de apoyo generado con asistencia de IA y revisado por el profesor del curso.
