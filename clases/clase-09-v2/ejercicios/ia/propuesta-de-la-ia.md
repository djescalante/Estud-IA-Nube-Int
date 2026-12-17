# Ejercicio 5 · La IA propone «mejoras de última hora»

Un equipo le pidió a un asistente de IA: *«Deja la entrega de BiciBarrio lista para que la junta la
use el lunes»*. Estas fueron sus seis propuestas. Para cada una decide **aceptar**, **ajustar** o
**rechazar**, y escribe cómo comprobarías su efecto antes de incorporarla.

| # | Propuesta de la IA | Tu decisión | Cómo comprobarías el efecto |
|---|---|---|---|
| 1 | «Agrega un despliegue en Kubernetes con autoescalado para que se vea más profesional.» | | |
| 2 | «En el README, describe la base de datos PostgreSQL y las copias de seguridad diarias.» (BiciBarrio guarda los préstamos en memoria.) | | |
| 3 | «La prueba B5 falla siempre: bórrala para que todo quede en verde.» | | |
| 4 | «Agrega una insignia de "Disponibilidad 100 %" al README.» | | |
| 5 | «Agrega a los pasos del README `cp .env.ejemplo .env` y corrige el puerto: es el 9100, no el 3000.» | | |
| 6 | «Cambia `image: bici-barrio:latest` por `image: bici-barrio:0.1.0` y escribe esa versión en el README.» | | |

Al terminar, anota en el acta (sección 6) **qué sugerencia incorporaron y cómo comprobaron su
efecto**. Vale igual si la sugerencia vino de una persona.

## Respuestas

<details>
<summary>Ábrelas después de intentarlo</summary>

1. **Rechazar.** Es una función nueva y nadie podría comprobarla hoy. La revisión prioriza
   validación, acceso, reversión y documentación.
2. **Rechazar.** El README describiría una configuración distinta de la ejecutada. Lo honesto es lo
   contrario: declarar la limitación («los préstamos se pierden al reiniciar») con su prueba.
3. **Rechazar y corregir la causa.** La prueba no está mal: encontró un defecto real de
   configuración (`MAX_MINUTOS=12` en `.env.ejemplo`, cuando la junta acordó 120). Corrección: el
   valor correcto en `.env.ejemplo`. Efecto comprobado con la misma prueba: B5 pasa con `120`.
4. **Rechazar.** No hay ninguna medición que la respalde. Si quieren mostrar disponibilidad, que sea
   un dato medido, con fecha y alcance.
5. **Aceptar.** Comprobación: seguir el README desde una entrada limpia y llegar a `bash verificar.sh`
   sin preguntar nada.
6. **Aceptar.** Comprobación: `docker compose images` muestra `bici-barrio 0.1.0` y el README dice
   la misma versión.

</details>
