# Mi mapa del curso · Nube Intermedio (ejemplo)

> Ejemplo inventado de una estudiante que trabajó con el proyecto de práctica **Mercado Raíces**. Sirve para ver el nivel de detalle, no para copiarlo.

**Nombre:** Estudiante de ejemplo **Proyecto:** Mercado Raíces

## 1 · Lo que puedo hacer hoy

| Clase | Capa | No lo he hecho | Lo hice con la guía | Lo hago solo | Lo puedo explicar a otro | Mi evidencia |
|---|---|---|---|---|---|---|
| 2 | Del negocio al draft de arquitectura | | | X | | `docs/lienzo.md` |
| 3 | Contenedor | | | | X | `Dockerfile`, `compose.yaml` |
| 4 | Integración continua | | | X | | `.github/workflows/ci.yml`, ejecución del 3 dic. |
| 5 | Infraestructura como código | | X | | | `infra/` con plan guardado |
| 6 | Actualización, salud y reversión | | X | | | `docs/registro-cambio.md` |
| 7 | Red, exposición y WAF | | X | | | tabla de flujos |
| 8 | Registros, métricas, alertas y runbook | | | X | | `runbooks/RB-01.md` |
| 9 | Reproducibilidad y portafolio | | | X | | `docs/auditoria-clase-09.md` |
| 10 | Entrega continua y GitOps | | X | | | `villa-nube-entrega`, registro de promociones |

## 2 · Una decisión que cambió por una prueba

- **Antes creía:** que si el pipeline salía en verde, el cambio estaba bien.
- **La prueba que lo cambió:** en la Clase 10, Argo CD dijo *Healthy* con la 1.2.0, pero la P3 (radicar) falló con 500.
- **Ahora decido así:** antes de aprobar una promoción, corro la operación del usuario en el entorno anterior y pego el resultado.

## 3 · Una dificultad que ahora sé investigar

- **La dificultad:** cuando un pod no quedaba listo, borraba todo y empezaba de nuevo.
- **Por dónde empiezo ahora:** `kubectl get pods`, después `kubectl describe pod` (los eventos al final) y después `kubectl logs`. Casi siempre es configuración que falta.

## 4 · Mi prioridad para seguir

- **Qué voy a hacer:** sacar la clave de la base de datos de `compose.yaml` y del repositorio, y leerla de un archivo `.env` que no se sube.
- **Cómo sabré que lo logré:** `git grep -i clave` no encuentra nada y la entrada limpia sigue llegando a «5 de 5» con `.env.ejemplo`.
- **Qué recurso voy a usar:** Platzi M3 (variables de entorno y secretos) y `docs/guia-reproducibilidad.md`.

## 5 · Lo que me llevo para mi trabajo

Que una afirmación sin una prueba que otra persona pueda repetir no vale, aunque yo esté seguro.
