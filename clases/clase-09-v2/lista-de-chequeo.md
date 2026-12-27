# Clase 9 (versión 2) · Lista de chequeo de la auditoría

Úsala con el caso que le tocó a tu equipo, desde una **entrada limpia** (una copia recién descargada,
sin tu `.env` ni tus imágenes). En cada punto marca una sola casilla y escribe la evidencia:
el comando que corriste y lo que viste, o el archivo y la línea que leíste.

- **Comprobado:** lo hice funcionar o lo vi fallar yo, siguiendo el README.
- **Solo leído:** el archivo existe y dice lo correcto, pero no lo ejecuté.
- **Fuera de alcance:** no se puede revisar hoy (por ejemplo, la CI de un fork que no existe o una cuenta de nube). Anota qué revisaste en su lugar.
- **Falta:** no está, o lo seguí y no funcionó.

| # | Punto | Pregunta que respondes | Comprobado | Solo leído | Fuera de alcance | Falta | Evidencia |
|---|---|---|---|---|---|---|---|
| 1 | Arranque | ¿Lo arranqué siguiendo solo el README, sin preguntarle al autor? | | | | | |
| 2 | Imagen | ¿La imagen tiene versión (no `latest`) y la base tiene versión fija? | | | | | |
| 3 | CI | ¿Hay un flujo que corre las pruebas de este proyecto en cada cambio? ¿Su última corrida pasó? | | | | | |
| 4 | IaC | ¿El entorno (Compose, Terraform, manifiestos) está escrito, o se armó a mano? | | | | | |
| 5 | Configuración | ¿Hay un `.env` de ejemplo y el README dice cómo crear el real? ¿Lo ejecutado usa la configuración que describe el README? | | | | | |
| 6 | Secretos | ¿Ningún secreto está en Git? (busca en el código y en el historial reciente) | | | | | |
| 7 | Pruebas | ¿Hay un comando que repite las pruebas? ¿Pasan siempre o solo a veces? | | | | | |
| 8 | Reversión | ¿Dice cómo volver a la versión anterior? ¿Hay una prueba de eso? ¿Qué pasa con los datos y la configuración? | | | | | |
| 9 | Telemetría | ¿Cómo sé si está sano? ¿Hay registros, métricas, alertas o runbook? ¿Los vi funcionar? | | | | | |

**Antes de cerrar la revisión**, responde en el acta:

1. ¿Qué versión revisaste? (commit, etiqueta o imagen)
2. ¿Qué afirmación del README seguiste hasta su prueba, y qué encontraste?
3. ¿Cuál es el **defecto más importante**? Prioriza los de validación, acceso, reversión o documentación antes que las funciones nuevas.
4. ¿Qué pudiste comprobar **sin ayuda** del autor, y en qué necesitaste preguntarle?

> `bash scripts/auditar.sh CARPETA` revisa los archivos por ti y te deja pistas, pero un ✔ suyo
> solo dice que algo está escrito. «Comprobado» es solo lo que tú arrancaste.
