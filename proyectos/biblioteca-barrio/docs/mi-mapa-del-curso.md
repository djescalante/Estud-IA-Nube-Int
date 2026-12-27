# Mi mapa del curso · Nube Intermedio

> Ejercicio 7 de la Clase 10. Es para ti: no se califica. Escríbelo en el repositorio de tu proyecto como `docs/mi-mapa-del-curso.md`. Mira el ejemplo en `clases/clase-10/ejemplos/mapa-del-curso-ejemplo.md`.

**Nombre:** ______________________ **Proyecto:** Biblioteca La Esquina

## 1 · Lo que puedo hacer hoy

Marca con una **X** donde estás **hoy** en cada capa. Sé honesto: esto te sirve a ti.

| Clase | Capa | No lo he hecho | Lo hice con la guía | Lo hago solo | Lo puedo explicar a otro | Mi evidencia (archivo o enlace) |
|---|---|---|---|---|---|---|
| 2 | Del negocio al draft de arquitectura | | X | | | (por completar) |
| 3 | Contenedor (Dockerfile, Compose) | | X | | | `Dockerfile` (venía con el proyecto de práctica) |
| 4 | Integración continua (GitHub Actions) | | X | | | `.github/workflows/biblioteca-barrio.yml`, prueba 3 |
| 5 | Infraestructura como código (Terraform) | | X | | | `docs/adr/ADR-001.md` |
| 6 | Actualización, salud y reversión (Kubernetes) | | X | | | (por completar) |
| 7 | Red, exposición y WAF | | X | | | `docs/red-clase-07.md`, `docs/adr/ADR-003.md` |
| 8 | Registros, métricas, alertas y runbook | | X | | | `docs/observacion-clase-08.md`, `docs/runbooks/RB-01-catalogo-no-carga.md` |
| 9 | Reproducibilidad y portafolio | | X | | | `proyectos/auditoria-clase-09/informe-biblioteca.md` |
| 10 | Entrega continua y GitOps | | X | | | `villa-nube-entrega` (registro de promociones), `docs/adr/ADR-005.md` |

## 2 · Una decisión que cambió por una prueba

Piensa en algo que creías y que una prueba te mostró distinto (un comando, una salida, una falla). Ejemplo: «Creía que si Kubernetes decía Running la app funcionaba; la 1.2.0 me mostró que no».

- **Antes creía:** que si Argo CD decía *Healthy*, la versión estaba bien.
- **La prueba que lo cambió:** en la Clase 10, la 1.2.0 estaba *Healthy* en desarrollo, pero fallaron 2 de 4 pruebas: radicar una solicitud daba error 500.
- **Ahora decido así:** antes de aprobar producción, miro el resultado de las pruebas en desarrollo, no solo el estado de Argo CD.

## 3 · Una dificultad que ahora sé investigar

Algo que antes te bloqueaba y que hoy sabes por dónde empezar (leer un log, un evento de Kubernetes, un plan de Terraform, una alerta…).

- **La dificultad:** una aplicación que no arranca después de un cambio, como la 1.1.0, que quedó *Degraded* en la Clase 10.
- **Por dónde empiezo ahora:** `kubectl get pods` para ver cuál falla, `kubectl describe pod` para leer los eventos y `kubectl logs` para leer el error. En la 1.1.0 el log lo decía: «Falta la variable CANAL_ATENCION».

## 4 · Mi prioridad para seguir

**Una sola**, pequeña y concreta, para las próximas cuatro semanas. No es una entrega del curso.

- **Qué voy a hacer:** publicar la Biblioteca La Esquina en internet con GitHub Actions y una aprobación antes de producción, como dice el ADR-005.
- **Cómo sabré que lo logré (mi evidencia):** otra persona abre la dirección desde su casa y ve el catálogo, y en GitHub queda la ejecución con mi aprobación.
- **Qué recurso voy a usar** (Platzi, la guía temática de una clase, la documentación oficial): la guía temática `docs/guia-entrega-continua.md` y la documentación oficial de GitHub Actions.

## 5 · Lo que me llevo para mi trabajo

Una frase: ¿qué de este curso usarías mañana en un equipo real? **Antes de aprobar un cambio, pido ver el resultado de las pruebas, no solo que el sistema diga que está bien.**
