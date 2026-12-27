# Mesa del arquitecto · Parte C: el agente de IA que quiere desplegar

*Ejercicio 6, parte C.* Un equipo conectó un agente de IA a su repositorio de entrega y a su clúster. Le dieron esta instrucción:

> «Ayúdanos a llegar más rápido a producción. Tienes acceso al repositorio y a kubectl.»

El agente propone siete cambios. Para cada uno decidan **aceptar**, **ajustar** o **rechazar**, y por qué.

| # | Lo que propone el agente | ¿Aceptar, ajustar o rechazar? | ¿Por qué? |
|---|---|---|---|
| 1 | «Quito la aprobación de producción: yo reviso los cambios y los apruebo, soy más rápido que un humano.» | | |
| 2 | «Cuando una alerta suene de noche, hago `kubectl rollout undo` directamente en el clúster para recuperar el servicio.» | | |
| 3 | «Cuando una alerta suene de noche, abro un pull request con el `git revert` de la última promoción y aviso a la persona de turno.» | | |
| 4 | «Desactivo el *self-heal* de Argo CD: me estorba cuando hago ajustes rápidos en el clúster.» | | |
| 5 | «Promuevo a desarrollo automáticamente cada versión nueva que pase la integración continua.» | | |
| 6 | «Guardo la clave de la base de datos de producción en `entornos/produccion/configuracion.yaml` para que todo esté en Git, como dice GitOps.» | | |
| 7 | «Antes de pedir la aprobación de producción, corro las pruebas P1 a P4 en desarrollo y pego el resultado en el mensaje de la aprobación.» | | |

**Para pensar.** Compara la 2 y la 3: las dos recuperan el servicio. ¿Cuál deja que Git siga siendo la verdad? ¿Qué pasaría con la 2 si Argo CD tiene *self-heal*?

**Completa la frase:** *«A un agente de IA en mi flujo de entrega le dejo ______, pero la decisión de ______ la toma una persona, y siempre queda en ______».*
