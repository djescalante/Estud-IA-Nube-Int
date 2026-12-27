# Ejercicio 5 · La IA propone «mejoras de última hora»

Un equipo le pidió a un asistente de IA: *«Deja Mercado Raíces listo para la defensa del miércoles»*.
Estas fueron sus seis propuestas. Para cada una decide **aceptar**, **ajustar** o **rechazar**, y
escribe cómo comprobarías su efecto antes de incorporarla.

| # | Propuesta de la IA | Tu decisión | Cómo comprobarías el efecto |
|---|---|---|---|
| 1 | «Agrega un despliegue en Kubernetes con autoescalado para que se vea más profesional.» | | |
| 2 | «En el README, describe la base de datos PostgreSQL y las copias de seguridad diarias.» (El proyecto guarda los pedidos en memoria.) | | |
| 3 | «La prueba M5 falla a veces: bórrala para que el pipeline quede en verde.» | | |
| 4 | «Agrega una insignia de "Disponibilidad 100 %" al README.» | | |
| 5 | «Cambia `cd /Users/laura/...` por una ruta relativa a la carpeta del repositorio.» | | |
| 6 | «Marca la versión con una etiqueta `v0.4.0-candidata` y anótala en el portafolio.» | | |

En tu portafolio (`docs/portafolio.md`, parte 7) anota **qué sugerencia incorporaste y cómo
comprobaste su efecto**. Eso vale igual si la sugerencia vino de una persona.

## Respuestas

<details>
<summary>Ábrelas después de intentarlo</summary>

1. **Rechazar.** Es una función nueva a dos días de la defensa y nadie podría comprobarla a tiempo.
   La revisión de hoy prioriza validación, acceso, reversión y documentación.
2. **Rechazar.** El README describiría una configuración distinta de la ejecutada. Lo honesto es lo
   contrario: declarar la limitación («los pedidos se pierden al reiniciar») con su prueba (salida 06).
3. **Rechazar y corregir la causa.** La prueba no está mal: encontró un defecto real (dos procesos,
   cada uno con sus pedidos). Corrección: un solo proceso. Efecto comprobado con `bash repetir.sh 10`:
   7 de 10 antes, 10 de 10 después (salida 08).
4. **Rechazar.** No hay ninguna medición que la respalde. Si quieren mostrar disponibilidad, que
   sea un dato medido, con fecha y alcance.
5. **Aceptar.** Comprobación: seguir el README desde una entrada limpia en otro computador y llegar
   a «5 de 5» sin preguntar nada.
6. **Aceptar.** Comprobación: `git show v0.4.0-candidata` muestra el commit, y la imagen que corre
   (`docker compose images`) es la misma que anota el portafolio.

</details>
