# Registro de promociones · Villa Nube (ejemplo)

> Ejemplo resuelto con los datos del ensayo real de la clase (`ejercicios/salidas/`). Tus commits, tiempos y fechas serán distintos.

**Repositorio:** https://github.com/estudiante-ejemplo/villa-nube-entrega
**Ensayado con:** ☐ mi minikube  ☐ Codespaces  ☒ salidas guardadas (`ejercicios/salidas/`)

## 1 · Las promociones

| # | Versión | Entorno | ¿Qué pasó en Argo CD? (sincronía y salud) | ¿Qué dijeron las pruebas (P1 a P4)? | Decisión | Commit |
|---|---|---|---|---|---|---|
| 1 | 1.0.0 | desarrollo y produccion | Synced y Healthy en 18 s, sin correr kubectl | Producción: 5 pasaron, 0 fallaron | Primer sync | `a54e5bc` |
| 2 | 1.2.0 | desarrollo | Synced y Healthy en 12 s | Desarrollo: P1 y P2 bien; **P3 y P4 con 500** | ☐ Aprobar ☒ Rechazar producción. Revertí desarrollo con `git revert` | `27018de` → revert `e00a1d1` |
| 3 | 1.1.0 | desarrollo | Synced pero **Degraded** a los 126 s: el pod nuevo en 0/1, el viejo atendiendo | Falta `CANAL_ATENCION` (registro del pod). La agregué en `entornos/desarrollo/configuracion.yaml`: Healthy y 5 de 5 | Arreglo en Git | `56b6e9b`, arreglo `a1ecab0` |
| 4 | 1.1.0 | produccion | **Degraded**: promoví la versión sin su configuración. La ciudadanía siguió atendida por la 1.0.0 | Antes del arreglo: 5 de 5 con `"version":"1.0.0"`. Después: 5 de 5 con 1.1.0 | ☒ Aprobar. Arreglo de configuración en Git | `c40520c`, arreglo `425abe4` |

## 2 · La aprobación

- ¿Quién estaba en la lista de revisores de `produccion`? Yo (estudiante-ejemplo). En un equipo real sería otra persona.
- ¿Qué miraste **antes** de aprobar o rechazar? `probar-entorno.sh desarrollo`. Con la 1.2.0, Argo CD decía Healthy pero la P3 dio 500: rechacé. Con la 1.1.0, Healthy y 5 de 5: aprobé… y se me olvidó revisar que producción tuviera la variable.
- Copia el mensaje del commit de producción: «Promover villa-nube 1.1.0 a produccion · Motivo: Canal de atención · Pidió: estudiante-ejemplo · Aprobó: estudiante-ejemplo».

## 3 · Volver atrás

- ¿Qué commit revertiste? `27018de` (la 1.2.0 en desarrollo). Argo CD tardó 54 s: 45 s hasta revisar Git y unos 9 s de arranque del pod.
- ¿Qué **no** se devuelve con un `git revert`? Los datos. Si una versión cambia el esquema de la base de datos (la 2.0.0), volver a la imagen anterior no deshace ese cambio.

## 4 · El cambio a mano

- ¿Qué cambiaste con `kubectl` y qué hizo Argo CD? `kubectl scale` a 5 réplicas en producción: en menos de 20 s volvió a 2. `kubectl set image` a 1.0.0: en menos de 20 s volvió a 1.1.0.
- ¿En qué situación real te gustaría que Argo CD **no** deshiciera un cambio a mano? En una emergencia de noche, si el arreglo urgente no puede esperar un commit y una aprobación. Pero lo correcto sería pausar el self-heal de esa aplicación a propósito, anotarlo en el registro de incidentes y llevar el cambio a Git ese mismo día.
