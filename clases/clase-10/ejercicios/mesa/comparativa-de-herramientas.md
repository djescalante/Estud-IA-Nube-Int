# Mesa del arquitecto · Parte A: ¿con qué se entrega un cambio?

*Ejercicio 6, parte A.* Hoy usaste **GitHub Actions** (empuja: *push*) y **Argo CD** (jala: *pull*). Hay otras herramientas que hacen lo mismo o parecido. No tienes que saber usarlas: tienes que poder **escoger** con criterio.

## Las herramientas

| Herramienta | Tipo | Dónde vive | Qué hace bien | Qué cuesta |
|---|---|---|---|---|
| **GitHub Actions** | Pipeline (*push*) | En GitHub | Junto al código; miles de acciones listas; entornos con aprobación | Minutos gratis limitados en privados; para tocar la nube necesita credenciales (mejor con OIDC, Clase 5) |
| **AWS CodePipeline + CodeBuild** | Pipeline (*push*) nativo de AWS | En tu cuenta de AWS | Integrado con IAM, ECR, ECS, CloudFormation; aprobaciones manuales con SNS | Solo AWS; se paga por pipeline activo y minutos de construcción |
| **Google Cloud Build + Cloud Deploy** | Pipeline (*push*) nativo de Google Cloud | En tu proyecto de Google Cloud | Construye con un `cloudbuild.yaml` corto; Cloud Deploy promueve entre entornos con aprobación | Solo Google Cloud |
| **Azure Pipelines** | Pipeline (*push*) | En Azure DevOps | Entornos con aprobaciones y *checks*; muy usado en empresas con Microsoft | Otra plataforma que administrar |
| **Argo CD** | GitOps (*pull*) | Dentro del clúster de Kubernetes | Compara clúster y Git todo el tiempo, *self-heal*, página web clara | Solo Kubernetes; una pieza más que operar y actualizar |
| **Flux** | GitOps (*pull*) | Dentro del clúster de Kubernetes | Liviano, sin página web, se maneja todo con archivos; bueno para muchos clústeres | Solo Kubernetes; menos visual |

Los ejemplos de configuración de cada una están en la guía temática `docs/guia-entrega-continua.md` (sección 7).

## Tres situaciones · ¿qué escogerían y por qué?

Para cada una, escriban la herramienta (o la combinación) y **un criterio** que los hizo decidir: costo · quién lo mantiene · dónde están los demás servicios · cuántos entornos · si hay Kubernetes · auditoría · facilidad para volver atrás.

| # | Situación | ¿Qué escogen? | ¿Por qué? (un criterio) |
|---|---|---|---|
| 1 | **Alcaldía de un municipio pequeño.** Dos personas de TI y un contratista. Un portal en un servicio gestionado (Render o App Runner), sin Kubernetes. Todo el código ya está en GitHub. | | |
| 2 | **Banco.** 40 equipos, todo en AWS, auditoría externa dos veces al año: cada cambio a producción debe tener quién lo pidió, quién lo aprobó y qué se cambió. Usan EKS (Kubernetes en AWS). | | |
| 3 | **Startup de domicilios.** Cinco desarrolladores, tres clústeres de Kubernetes (uno por país), cambios varias veces al día. | | |

**Para pensar.** En la situación 2, ¿alcanza con una herramienta o necesitan dos (una que construye y otra que aplica)? ¿Qué hace cada una?
