# Ejercicio 3 · De la afirmación a la prueba

Estas cuatro frases podrían estar en el README o en la defensa de Villa Nube. Para cada una,
busca la prueba en las salidas guardadas de clases anteriores y responde:

1. **¿Qué prueba la respalda?** (archivo de salida)
2. **Versión, entrada y salida:** ¿qué versión corrió, qué se le dio y qué devolvió?
3. **¿Es la misma configuración que la frase describe?**
4. **Veredicto:** respaldada · respaldada con un alcance menor · sin prueba · contradicha
5. **Reescribe la frase** para que diga solo lo que la evidencia muestra.

| # | Afirmación | Dónde buscar |
|---|---|---|
| A | «Si una copia de la API se cae, los ciudadanos no ven errores.» | `clases/clase-08/ejercicios/salidas/16-copia-trafico.txt` y `14-copia-alertas.txt` |
| B | «Si un despliegue sale mal, volvemos a la versión anterior en menos de un minuto y sin perder datos.» | `clases/clase-06/ejercicios/salidas/04-reversion-1.1.0.txt` y `11-migracion-no-se-revierte.txt` |
| C | «El WAF bloquea la inyección SQL.» | `clases/clase-07/ejercicios/salidas/08-waf-bloquea.txt` y `09-waf-solo-anota.txt` |
| D | «Villa Nube está monitoreada 24/7, con trazas de cada petición.» | `clases/clase-08/adr/ADR-004-ejemplo-villa-nube.md` |

> Una afirmación no es falsa por no tener prueba: es **sin prueba**. Tu trabajo no es atacar al
> autor sino decir con precisión qué está respaldado y qué no.

## Respuestas

<details>
<summary>Ábrelas después de intentarlo</summary>

**A · Respaldada con un alcance menor.** El 8 de diciembre, con api-1 apagada, 70 segundos de
tráfico dieron `200×162 201×162 400×32` y ningún 5xx; la alerta `CopiaDeApiCaida` sonó. Pero es el
laboratorio de Compose con **dos** copias detrás de nginx, y se probó con **una** copia caída.
Frase honesta: «En el laboratorio con dos copias, con una apagada durante 70 segundos, no hubo
errores del servidor y sonó la alerta.»

**B · Contradicha en los datos y con otra configuración.** La reversión de la 1.1.0 se probó en
**minikube** (Kubernetes, tres réplicas), no en el Compose que usa el proyecto. Y la salida 11
muestra que, después de la 2.0.0 que cambia la base de datos, volver a la 1.0.0 deja a la API
respondiendo `500` al radicar: el código vuelve, la base de datos no. Nadie midió «menos de un
minuto». Frase honesta: «En Kubernetes, `kubectl rollout undo` devuelve el código anterior; si la
versión cambió la base de datos, la reversión no la devuelve y hay que tener la migración inversa.»

**C · Depende de la configuración ejecutada.** Con `MODSEC_RULE_ENGINE=On` los cinco ataques
reciben `403` (salida 08). Con `DetectionOnly`, los mismos ataques **pasan** con `200`/`201` y solo
quedan anotados (salida 09). La frase es cierta solo si se comprueba qué modo está corriendo.
Frase honesta: «Con el WAF en modo On, los cinco ataques de prueba se bloquearon (403). Revisamos el
modo con `bash scripts/probar-waf.sh`, que lo imprime en la primera línea.»

**D · Sin prueba, y contradicha por la propia decisión del equipo.** El ADR-004 eligió la opción 2:
registros JSON, Prometheus y tres alertas; **las trazas quedaron apagadas** y la réplica de la base
de datos es un punto ciego. Nadie está mirando de noche: las alertas son las que avisan.
Frase honesta: «Tres alertas avisan si radicar falla o se vuelve lento, o si una copia se cae. Las
trazas están preparadas pero apagadas.»

</details>
