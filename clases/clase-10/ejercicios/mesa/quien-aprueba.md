# Mesa del arquitecto · Parte B: ¿quién aprueba?

*Ejercicio 6, parte B.* Hoy tú te aprobaste a ti mismo. En una organización real, eso casi nunca está permitido para producción. Lee los tres casos y respondan.

**Caso 1 · Banco.** La regulación pide **separación de funciones**: quien escribe un cambio no puede ser quien lo aprueba para producción. Además, un comité revisa los cambios grandes los martes.

**Caso 2 · Alcaldía.** El portal de trámites tiene picos los lunes por la mañana y en diciembre. El contratista de desarrollo trabaja de 8 a 5. La persona de TI de la alcaldía aprueba los cambios, pero no sabe leer código.

**Caso 3 · Startup.** Los desarrolladores despliegan diez veces al día. Esperar aprobación humana para cada cambio frena todo. El fundador dice: «aprobar a mano es teatro, nadie lee lo que aprueba».

## Preguntas

1. En GitHub, ¿qué opción de *Environments* usarías en el caso 1 para que quien pidió la promoción no pueda aprobarla? (Pista: mira las opciones de *Required reviewers*.) ______________________
2. En el caso 2, la persona que aprueba no lee código. ¿Qué **evidencia** le darías para que su aprobación signifique algo? (Piensa en lo que miraste antes de aprobar hoy.) ______________________
3. En el caso 2, ¿pondrías alguna regla de **cuándo** se puede promover a producción? ¿Cuál? ______________________
4. En el caso 3, ¿tiene razón el fundador? ¿Qué puede reemplazar a la aprobación humana sin perder el control? (Piensa en la Clase 6: canary, sondas, reversión automática; y en la Clase 8: alertas.) ______________________
5. ¿En cuál de los tres casos quitarías la aprobación de producción? ¿Qué pondrías en su lugar? ______________________
