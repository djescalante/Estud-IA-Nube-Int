# ADR-005 · Cómo llega un cambio a producción en Villa Nube

**Estado:** aceptada · **Fecha:** Clase 10 · **Decide:** equipo de Villa Nube

## Contexto

Hasta la Clase 9, una versión llegaba a producción porque alguien corría `kubectl apply` o `kubectl set image` desde su computador. No quedaba registro de quién lo hizo ni por qué, y un cambio a mano (como el del viernes) se perdía con el siguiente despliegue. La alcaldía tiene dos personas de TI y un contratista; la persona que aprueba los cambios no lee código. Villa Nube ya corre en Kubernetes (Clase 6) con dos entornos: desarrollo y producción.

## Opciones

1. **Seguir con `kubectl` a mano**, con una lista de pasos en el README. Gratis y simple, pero depende de la memoria de una persona y no deja rastro.
2. **Pipeline que empuja (*push*)**: GitHub Actions aplica los manifiestos con `kubectl` en cada entorno, con aprobación para producción. Deja rastro, pero el pipeline necesita credenciales del clúster, y si alguien cambia el clúster a mano nadie se entera.
3. **GitOps (*pull*)**: un repositorio de entrega con un archivo por entorno; GitHub Actions solo cambia Git (con aprobación para producción) y Argo CD, dentro del clúster, deja cada entorno igual a Git y deshace los cambios a mano.

## Decisión

Opción **3**. El pipeline no recibe credenciales del clúster: solo escribe en Git. Producción solo acepta una versión que ya esté en desarrollo (`promover.sh` lo revisa) y siempre con la aprobación de la persona de TI de la alcaldía.

## Consecuencias

- **Positivas:** cada cambio a producción tiene commit, motivo, quién lo pidió y quién lo aprobó. Volver atrás es un `git revert`. Los cambios a mano no sobreviven: o pasan por Git o desaparecen.
- **Negativas:** Argo CD es una pieza más que hay que operar y actualizar. Un arreglo urgente de noche tarda lo que tarde un commit y la aprobación (unos minutos). La clave de la base de datos todavía está en Git en texto plano: **es una deuda** (ver reglas).
- **Reglas que adoptamos:**
  - Quien aprueba producción mira **antes** las pruebas P1 a P4 de desarrollo, no solo que Argo CD diga *Healthy*.
  - Una versión que necesita configuración nueva se promueve **con** su configuración, en el mismo cambio.
  - Nada de `kubectl` contra producción, salvo emergencias anotadas en el registro de incidentes (Clase 8) y llevadas a Git ese mismo día.
  - Antes de producción real, las claves salen de Git a un almacén de secretos (pendiente).
