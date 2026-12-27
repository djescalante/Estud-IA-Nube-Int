# Clase 9 (versión 2) · Guía del estudiante y ejercicios

Auditoría y reproducibilidad · Nube Intermedio · Semana 5. Hoy no aprendes una herramienta nueva: aprendes a revisar si un proyecto lo puede arrancar y entender **otra persona**. No necesitas un proyecto propio: todo se hace con **material de la clase**, tres entregas de equipos ficticios que traen problemas a propósito. Todo corre en tu computador con **Docker Compose** y no necesitas cuenta de nube.

## Antes de empezar

### El problema de hoy

Llevas ocho clases construyendo con el profesor: un contenedor, un pipeline, un despliegue con reversión, infraestructura como código, una red con borde y alertas. Ahora imagina que te llega el proyecto de **otro equipo** y te piden: «revísalo antes de que lo use la junta del barrio».

- ¿Lo arrancas siguiendo su README, sin escribirle a nadie?
- Su README dice «las pruebas pasan». ¿Con qué versión? ¿Con qué configuración? ¿Pasan siempre o pasaron una vez?
- Dice «nunca se pierde un préstamo». ¿Cómo lo compruebas tú?

Hoy respondemos tres preguntas:

1. **¿Otra persona puede reconstruirlo?** Una **entrada limpia**: descargar el proyecto en una carpeta nueva y seguir el README al pie de la letra.
2. **¿Lo que dice el README está probado?** Seguir una afirmación hasta su prueba y revisar **versión, entrada y salida**.
3. **¿Qué se corrige primero?** Encontrar el defecto más importante, corregirlo y comprobarlo con **la misma prueba** que lo mostró.

### La idea central: de la afirmación a la prueba

Cada frase de un README es una **afirmación**. Para que otra persona confíe en ella, tiene que poder seguirla hasta una **prueba** que pueda repetir:

![De la afirmación a la prueba](img/afirmacion-prueba.png)

Si falta alguna de las piezas, la afirmación queda **sin prueba**. Y si la prueba corrió con otra versión u otra configuración, prueba otra cosa. Esto no es desconfianza: es lo que hace cualquier equipo antes de poner algo en producción o de recibir un sistema de otro equipo.

### Te llevas

- La experiencia de seguir dos README del mismo proyecto: uno que se detiene en el primer paso y otro que llega a «5 de 5».
- Un defecto encontrado al **repetir** una prueba, corregido y comprobado.
- La auditoría en equipo de **una entrega del curso** (BiciBarrio, Biblioteca La Esquina o Mercado Raíces del equipo Cosecha) desde una entrada limpia, con un acta.
- Una **corrección crítica** hecha por tu equipo y comprobada repitiendo la misma prueba.
- La comparación con otra sala que revisó la misma entrega: qué encontró cada una y por qué.

**Cómo vamos a trabajar.** Primero lo hace el profesor, luego lo haces con él y después en equipo, con una de las entregas. Hoy no se agregan funciones nuevas: la revisión prioriza defectos de **validación, acceso, reversión o documentación**. Si algo falla, copia en el chat el comando que escribiste y la primera línea que dice `Error`.

### Alistamiento (antes de la clase)

Hazlo en casa: construir las imágenes la primera vez tarda unos minutos y en clase no hay tiempo de esperar.

**Paso A · Actualiza la carpeta del curso**

Estás en la carpeta donde clonaste el curso, `estudia-nube`.

```bash
cd estudia-nube
git pull
ls clases
```

Debes ver: en la lista aparece `clase-09-v2`.

**Si no sale así.** `git status` te dice si tienes cambios sin guardar que impiden el `pull`. Si los tienes y no los necesitas, pregúntale al profesor antes de borrarlos.

- [ ] Ves `clase-09-v2`.

**Paso B · Revisa que tengas todo**

Estás en `estudia-nube`. Abre Docker Desktop y espera a que diga que está corriendo.

```bash
cd clases/clase-09-v2
bash scripts/verificar-instalacion.sh
```

Revisa git, Docker, Docker Compose, curl y que los puertos 9000, 9100, 9200 y 9300 estén libres. No cambia nada.

Debes ver: ocho líneas con ✔ y al final `Todo listo para la Clase 9.`

**Si no sale así.** Cada ✘ dice qué falta. El más común es `El puerto 9000 está ocupado`: escribe `docker ps`, mira qué contenedor usa ese puerto y apágalo desde la carpeta de su clase con `docker compose down`.

- [ ] Dice `Todo listo para la Clase 9.`

**Paso C · Descarga de antemano lo que se construye**

Estás en `clases/clase-09-v2`. Estos comandos crean los `.env` de tu carpeta de trabajo y construyen las imágenes de los cuatro casos, para que en clase no esperes. **No arrancan nada.**

```bash
for c in caso-mercado casos/bici-barrio casos/mercado; do cp $c/.env.ejemplo $c/.env; done
docker compose -f caso-mercado/compose.yaml build
docker compose -f casos/bici-barrio/compose.yaml build
docker compose -f casos/biblioteca/compose.yaml build
docker compose -f casos/mercado/compose.yaml build
```

Debes ver: al final de cada `build`, una línea parecida a `Built`.

**Si no sale así.** Si dice `env file ... not found`, te faltó la primera línea. Si se queda descargando, revisa tu internet y vuelve a escribir el mismo comando: continúa donde quedó. Estos `.env` son de tu carpeta de trabajo; en la copia limpia del ejercicio 4 **no** van a estar, y eso es parte de la auditoría.

- [ ] Las cuatro imágenes quedaron construidas.

**Paso D · Lee y responde**

- [ ] Leíste **«Reproducibilidad en 10 minutos»** (justo abajo) y respondiste sus cuatro preguntas.
- [ ] Opcional: Platzi M1 a M5, solo lo que necesites retomar, y M6 para ver un runbook.

**No puedo usar Docker.** Usa **Codespaces** (la guía está en `docs/guia-codespaces.md`). Si tampoco funciona, haz la clase con las **salidas guardadas** en `ejercicios/salidas/`: son lo que mostró la terminal en un ensayo real de toda la clase, también de las tres entregas antes y después de corregirlas. Cada ejercicio te dice cuál leer. En el ejercicio 4 puedes ser el **registrador** de tu equipo: el que lleva el acta mientras otra persona comparte pantalla.

### Reproducibilidad en 10 minutos (léelo antes de la clase)

Si nunca has revisado un proyecto ajeno, esta sección es para ti. Son seis ideas. Al final hay cuatro preguntas. Si quieres más ejemplos y el equivalente en AWS, Azure y Google Cloud, lee la guía temática `docs/guia-reproducibilidad.md`.

**1 · «En mi computador funciona» no es una prueba**

El computador de quien hizo el proyecto tiene cosas que el repositorio no tiene: su `.env`, imágenes que ya construyó, un archivo que generó a mano, una variable que exportó hace dos semanas y olvidó. Una **entrada limpia** es una carpeta nueva donde solo llega lo que está en Git. Si el proyecto arranca ahí siguiendo el README, es **reproducible**.

**2 · El README es una receta, y se prueba cocinándola**

Un README útil responde, en orden: qué necesito instalar (con versión), qué comandos escribo (copiables, desde qué carpeta), qué debo ver si salió bien, y qué hago si algo falla. Las rutas personales (`/Users/laura/...`, `C:\Users\...`), los puertos equivocados y los pasos que «todo el mundo sabe» son las fallas más comunes.

**3 · Versión, entrada y salida**

Una prueba solo dice algo si sabes **qué versión** corrió (commit, etiqueta o imagen), **qué le diste** (configuración, datos) y **qué devolvió**. «Probado y funcionando (ver captura)» no tiene ninguna de las tres.

**4 · Una prueba que pasa una vez no prueba mucho**

Algunos defectos aparecen a veces o a partir de cierta vez: cuando la petición cae en otro proceso, cuando la prueba deja algo ocupado, cuando el contenedor se reinicia. Repetir la prueba seis o diez veces es barato y encuentra cosas.

**5 · Declarar el alcance es parte de la evidencia**

No siempre puedes comprobarlo todo: no tienes acceso a la nube de otro equipo, o una prueba tarda una hora. Eso está bien si lo **escribes**: «revisé el arranque local y las pruebas; la integración continua quedó fuera». Una limitación dicha por el equipo es una decisión. Descubierta por otro, es un problema.

**6 · Reportar es mostrar evidencia, no opinar**

«El README está mal» no ayuda a nadie. «Seguimos el paso 1 del README y Compose se detuvo con `env file .env not found`; falta el paso `cp .env.ejemplo .env`» sí: dice **qué** pasó, **dónde** y **cómo** lo viste. Así se escribe un hallazgo.

**Comprueba que entendiste** (las respuestas están al final de la guía)

1. Un README dice `docker compose up` y tú recibes `env file .env not found`. En el computador del autor funciona. ¿Qué pasó?
2. «Probamos la reversión y funciona», dice un equipo. ¿Qué tres datos le pedirías?
3. Una prueba pasó las primeras 4 veces y falló desde la quinta. ¿El proyecto está bien, mal o no se sabe? ¿Qué harías?
4. No puedes ejecutar un proyecto porque usa la cuenta de AWS de su autor. ¿Tu auditoría queda vacía?

### Las 9 palabras de hoy

| Palabra | Qué significa | En el caso de hoy |
| --- | --- | --- |
| Reproducible | Otra persona obtiene el mismo resultado siguiendo los mismos pasos | Arrancar Mercado Raíces con el README B y llegar a «5 de 5» |
| Entrada limpia | Una copia recién descargada, sin nada de tu computador | `bash scripts/entrada-limpia.sh` |
| Auditoría | Revisar un sistema contra una lista acordada y dejar evidencia de lo revisado | `lista-de-chequeo.md` y el acta del equipo |
| Afirmación de confiabilidad | Una frase sobre cómo se comporta el sistema, sobre todo ante fallas | «Nunca se pierde un préstamo» |
| Evidencia | Lo que muestra que una afirmación es cierta: un comando que se repite o una salida con fecha | `ejercicios/salidas/04-version-b.txt` |
| Alcance | Lo que la revisión cubre y lo que no, dicho de antemano | «La integración continua queda fuera» |
| Hallazgo crítico | El defecto que más le impide a otra persona usar o confiar en el sistema | «Sin `libros.json` la página no muestra ningún libro» |
| Prueba intermitente | Una prueba que a veces pasa y a veces no, con el mismo código | M5 con dos procesos: 7 de 10 |
| Corrección comprobada | Un cambio que quita la causa, comprobado con la misma prueba que mostró el defecto | B5: «llegó 12» antes, «120» después |

### Los comandos de hoy

Todos se escriben desde `clases/clase-09-v2` (los de `docker compose`, `verificar.sh` y `repetir.sh`, desde la carpeta del caso).

| Comando | Qué hace | ¿Cambia algo? |
| --- | --- | --- |
| `bash scripts/entrada-limpia.sh` | Descarga el curso en una carpeta nueva y dice qué versión es y qué no llegó | Crea `entrada-limpia/` |
| `bash scripts/auditar.sh CARPETA [README]` | Revisa los archivos contra la lista de chequeo. **No arranca nada** | No |
| `cp .env.ejemplo .env` | Crea la configuración local (no se sube a Git) | **Sí** |
| `docker compose up -d --build --wait` | Construye y enciende el caso, y espera a que esté sano | **Sí** |
| `docker compose ps` | Qué corre, con qué imagen y en qué puerto | No |
| `docker compose exec SERVICIO printenv VARIABLE` | Muestra la configuración que **de verdad** está corriendo | No |
| `bash verificar.sh` | Las pruebas de aceptación de la entrega | Crea datos de prueba |
| `bash repetir.sh 6` | Repite `verificar.sh` seis veces y cuenta cuántas pasan completas | Crea datos de prueba |
| `docker compose restart` | Simula que la API se cae y Docker la vuelve a levantar | **Sí** |
| `docker compose down` | Apaga el caso | **Sí** |

### El laboratorio

Está en `clases/clase-09-v2` del repositorio del curso, github.com/dlemusg/Estud-IA-Nube-Int. Todos los casos son inventados: no uses datos personales reales.

| Carpeta | Qué tiene |
| --- | --- |
| `lista-de-chequeo.md` | Los nueve puntos de la auditoría: arranque, imagen, CI, IaC, configuración, secretos, pruebas, reversión y telemetría |
| `caso-mercado/` | El caso del profesor: Mercado Raíces con **dos README**, la versión A y la versión B |
| `casos/bici-barrio/` | Entrega del **equipo Pedal**: préstamo de bicicletas de la junta de acción comunal (puerto 9100) |
| `casos/biblioteca/` | Entrega del **equipo Página**: catálogo web de la biblioteca comunitaria (puerto 9200) |
| `casos/mercado/` | Entrega del **equipo Cosecha**: pedidos de la cooperativa campesina (puerto 9300) |
| `scripts/` | Entrada limpia, revisión estática (`auditar.sh`) y el ensayo completo |
| `ejercicios/` | Las afirmaciones de Villa Nube, la propuesta de la IA y las **salidas guardadas** |
| `plantillas/` | El acta de auditoría y el informe de sala |

> Las tres entregas tienen problemas **a propósito**, como los que aparecen en los proyectos reales. No hay una sola respuesta correcta: hay hallazgos con evidencia y hallazgos sin evidencia.

## Ejercicio 1 · ¿Lo podría arrancar otra persona?

*En parejas · apertura · 10 minutos.*

**Qué vas a aprender:** a notar todo lo que un proyecto necesita y que no está escrito en ningún lado.

**Paso 1.** Abre en el navegador, en GitHub (no en tu computador), el README versión A del caso del profesor: `clases/clase-09-v2/caso-mercado/README-version-a.md`. Léelo como si nunca hubieras visto el proyecto. ¿Cuál es el primer paso donde tendrías que adivinar algo? ______________________

**Paso 2.** Escribe tres cosas que el computador de quien lo escribió tiene y que alguien que descarga el repositorio **no** tendría. Piensa en archivos, variables, imágenes, cuentas, carpetas y datos. ______________________

**Paso 3.** El README dice «Volvemos a la versión anterior en menos de un minuto, sin perder ningún pedido». Tu pareja pregunta: «¿cómo lo compruebo yo, sin el autor?». ¿Qué le responderías? ______________________

**Para entender.** Casi todos los proyectos tienen algo en el paso 2: el `.env`, una imagen construida a mano, un archivo generado, una variable exportada. No es un error grave tenerlo; el error es que **no esté escrito**. Hoy lo vas a encontrar en el caso del profesor y en la entrega que le toque a tu equipo.

## Ejercicio 2 · Sigue conmigo: una entrada limpia

*Individual, al mismo tiempo que el profesor · 25 minutos.* Marca la casilla cuando veas el resultado.

**Qué vas a aprender:** a descargar un proyecto como lo haría otra persona, a seguir un README al pie de la letra y a distinguir lo que **comprobaste** de lo que solo **leíste**.

**Paso 1 · La entrada limpia**

```bash
cd estudia-nube/clases/clase-09-v2
bash scripts/entrada-limpia.sh
```

```text
== Entrada limpia de https://github.com/dlemusg/Estud-IA-Nube-Int ==
  Carpeta:  (curso)/clases/clase-09-v2/entrada-limpia/curso
  Versión:  0e1227f · 2026-12-16 18:55 · Clase 9 v2: guía del estudiante, salidas legibles y su índice
  Rama:     main
  Etiqueta: (ninguna: anota el commit de arriba como la versión revisada)
  Revisado: 2026-12-16 23:56 UTC

== Lo que NO llegó (porque no está en Git) ==
  ✘ clases/clase-09-v2/casos/mercado/compose.yaml pide .env y no existe en la copia limpia
  ✘ clases/clase-09-v2/casos/bici-barrio/compose.yaml pide .env y no existe en la copia limpia
  ✘ clases/clase-09-v2/caso-mercado/compose.yaml pide .env y no existe en la copia limpia
```

- [ ] Anotaste el **commit**: es la versión que estás revisando. El tuyo será otro (el del día de la clase), y la rama, `main`.
- [ ] Ves que los `.env` **no llegaron**: Git no los sube. Esa es la diferencia entre el computador de quien escribe y el de cualquier otra persona.

**Para entender · qué hizo el script.** Descargó el curso desde GitHub en `entrada-limpia/curso`, como lo haría otra persona, y comparó lo que piden los archivos de Compose de esta clase con lo que llegó. No te cambia de carpeta: sigues en `clases/clase-09-v2`. Esta misma copia limpia la vas a usar en el ejercicio 4 con tu equipo.

**Si no sale así.** Si dice que no pudo descargar, revisa tu internet y que `git remote -v` (en la carpeta del curso) muestre `github.com/dlemusg/Estud-IA-Nube-Int`. Si la carpeta `entrada-limpia/` ya existía de un intento anterior, el script la reemplaza.

**Predice antes de ver.** El README versión A dice `docker compose up -d --build`. ¿Qué va a pasar en la copia limpia? ______________________

**Paso 2 · Sigue el README versión A al pie de la letra**

Empiezas en `clases/clase-09-v2`. Con el primer `cd` entras a la **copia limpia** del caso; compruébalo con `pwd`: la ruta debe contener `entrada-limpia/curso`.

Lees el README A con `cat` y escribes sus comandos **tal como están**, aunque ya sepas que uno va a fallar. Así trabaja un auditor: no corrige por su cuenta, anota lo que pasa.

```bash
cd entrada-limpia/curso/clases/clase-09-v2/caso-mercado
cat README-version-a.md
cd /Users/laura/Documents/nube/mercado
docker compose up -d --build
```

```text
bash: cd: /Users/laura/Documents/nube/mercado: No such file or directory

env file (copia limpia)/clases/clase-09-v2/caso-mercado/.env not found: stat ...: no such file or directory
```

- [ ] La ruta es del computador de quien escribió el README: en el tuyo no existe.
- [ ] Compose se detiene antes de construir nada, porque falta el `.env`.
- [ ] Anotaste en tu cuaderno los dos mensajes tal como salieron.

**Para entender.** El autor de la versión A no mintió: en **su** computador funciona, porque tiene la carpeta `/Users/laura/...` y un `.env` que creó hace semanas. El README describe su computador, no el proyecto. Fíjate que el error dice exactamente qué falta; un buen auditor anota ese mensaje en el acta tal como salió.

**Paso 3 · La revisión estática**

```bash
cd ../../../../..       # sales de la copia limpia y vuelves a tu clases/clase-09-v2
bash scripts/auditar.sh caso-mercado caso-mercado/README-version-a.md
```

```text
== 1 · Arranque ==
  ✘ el README usa rutas de un computador personal:
      línea 12:cd /Users/laura/Documents/nube/mercado
  ✘ el README no dice qué versión describe
== 5 · Configuración y secretos ==
  ✔ hay un .env de ejemplo
  ✘ Compose necesita .env y el README no dice cómo crearlo
== 6 · Pruebas ==
  ✘ el README cita una captura en vez de un comando que otra persona pueda repetir
== 7 · Reversión ==
  ✔ el README habla de reversión
  ? ¿cita una prueba de esa reversión, con versión y fecha? ¿cubre datos y configuración?  (revisar a mano)
== Afirmaciones para seguir hasta su prueba ==
  ? línea 6:API de pedidos para la cooperativa Mercado Raíces. Está lista para producción, es confiable y
  ? línea 24:Volvemos a la versión anterior en menos de un minuto, sin perder ningún pedido.
  ? línea 28:La API está monitoreada 24/7.
== Resumen ==
  ✔ 13   ✘ 4   ? 5
```

- [ ] Cuentas cuatro ✘ y tres afirmaciones para seguir.

El ensayo muestra también las secciones con ✔ que aquí se omiten: lo importante son las ✘ y las ?.

Los cinco `..` te sacan de la copia limpia (`caso-mercado` → `clase-09-v2` → `clases` → `curso` → `entrada-limpia` → tu `clase-09-v2`). Compruébalo con `pwd`: debe terminar en `clases/clase-09-v2`, sin `entrada-limpia`.

**Si no sale así.** `No such file or directory` quiere decir que no estás en la carpeta `clases/clase-09-v2`. Escribe `pwd`, y si hace falta, `cd` hasta ella.

**Para entender · lo que `auditar.sh` no hace.** Solo **lee archivos**. Un ✔ suyo dice que algo está escrito, no que funciona: «hay un Dockerfile» no prueba que la imagen se construya. Por eso la lista de chequeo tiene dos columnas distintas, **comprobado** y **solo leído**.

**Paso 4 · Sigue el README versión B al pie de la letra**

```bash
cd entrada-limpia/curso/clases/clase-09-v2/caso-mercado
cat README-version-b.md
cp .env.ejemplo .env
docker compose up -d --build --wait
docker compose ps
bash verificar.sh
```

```text
SERVICE   IMAGE                  STATUS                   PORTS
mercado   mercado-raices:0.4.0   Up 5 seconds (healthy)   0.0.0.0:9000->8080/tcp

Probando http://localhost:9000
  ✔ M1 · /salud responde (200)
  ✔ M2 · el catálogo trae Papa criolla (sí)
  ✔ M3 · un pedido pequeño se rechaza (422)
      mensaje: Pedido mínimo: 20000 pesos
  ✔ M4 · un pedido válido se crea (201)
  ✔ M5 · el pedido creado se puede consultar (200)
Resultado: 5 de 5 pruebas pasan.
```

- [ ] Llegaste a «5 de 5» sin preguntarle nada a nadie.
- [ ] La salida es **igual** a la que el README B dice que debes ver.

**Qué hace cada comando.** `cp` crea el `.env` en la copia limpia (el paso que al A le faltaba); `up -d --build --wait` construye, enciende y **espera** a que el contenedor esté sano; `ps` muestra qué imagen y etiqueta corren; `verificar.sh` hace las cinco pruebas de aceptación.

**Si no sale así.** `port is already allocated` quiere decir que otro contenedor usa el 9000: `docker ps` para ver cuál y apágalo. Si una prueba falla, mira los registros con `docker compose logs mercado | tail -20` y copia la primera línea con `Error`.

**Paso 5 · Compara los dos README**

Abre los dos lado a lado. El código es el mismo. Anota tres diferencias que hacen que B se pueda reconstruir: ______________________

**Piensa como arquitecto.** El README B tiene una tabla «Lo que está comprobado y lo que no», y en ella dice que los pedidos **se pierden** al reiniciar y que la reversión **no está comprobada**. ¿Eso lo hace peor o mejor que el A, que dice «sin perder ningún pedido»? ¿A cuál le confiarías la cooperativa?

> **Sin Docker:** lee `01-entrada-limpia.txt`, `02-version-a-falla.txt`, `03-auditar-version-a.txt`, `03-auditar-version-b.txt` y `04-version-b.txt`.

**Paso 6 · Apaga y vuelve**

```bash
docker compose down
cd ../../../../..       # vuelves a tu clases/clase-09-v2 (no la copia limpia)
pwd
```

Debes ver: `pwd` termina en `clases/clase-09-v2` y la ruta **no** contiene `entrada-limpia`. **No borres** `entrada-limpia/`: la usas en el ejercicio 4.

- [ ] El caso está apagado (`docker ps` no muestra `mercado`).

## Ejercicio 3 · De la afirmación a la prueba

*Primero el profesor (microtaller, 8 minutos), después en parejas (12 minutos).*

**Qué vas a aprender:** a seguir una afirmación hasta su prueba revisando versión, entrada y salida, y a reconocer cuando una prueba describe una configuración distinta de la que se ejecutó.

**Paso 1 · Lo que muestra el profesor: la misma versión, dos configuraciones**

Con el mismo commit y la misma imagen, el profesor cambia solo el `.env` (`PEDIDO_MINIMO=0`, como lo tenía alguien en su computador para probar rápido) y repite las pruebas:

```text
$ docker compose exec -T mercado printenv PEDIDO_MINIMO
0
$ bash verificar.sh
  ✔ M1 · /salud responde (200)
  ✔ M2 · el catálogo trae Papa criolla (sí)
  ✘ M3 · un pedido pequeño se rechaza: esperaba 422 y llegó 201
  ✔ M4 · un pedido válido se crea (201)
  ✔ M5 · el pedido creado se puede consultar (200)
Resultado: 1 prueba(s) fallan.
```

**Para entender.** Si esa persona hubiera escrito en su README «los pedidos pequeños se rechazan» habría estado describiendo una configuración **distinta** de la que ejecutó. ¿Cómo lo reconoces? Preguntándole al sistema que corre, no al README: `printenv`, `docker compose ps`, la versión que responde. Si la evidencia no dice con qué configuración corrió, anótalo como duda. Lo vas a necesitar en el ejercicio 4.

> **Sin Docker:** lee `05-configuracion-distinta.txt`.

**Paso 2 · En parejas: cuatro afirmaciones de Villa Nube**

Vas a hacer con cuatro frases lo mismo que el profesor acaba de hacer con «rechaza pedidos pequeños». Villa Nube es el caso que recorrimos en las clases 4 a 8: sus pruebas están en las salidas guardadas de esas clases.

1. **Abre el archivo.** Desde `clases/clase-09-v2`:

```bash
cat ejercicios/afirmaciones/README.md
```

   Cada afirmación dice **dónde buscar** su prueba: un archivo de una clase anterior.

2. **Reparte el trabajo.** Cada persona de la pareja toma dos afirmaciones (A y B, o C y D). Al final se cuentan lo que encontraron.

3. **Para cada afirmación, responde en este orden:**
   1. **¿Hay prueba?** Abre el archivo que indica. ¿Hay un comando que se pueda repetir o una salida guardada? Si no hay nada, ya tienes el veredicto: **sin prueba**.
   2. **¿Qué versión, qué entrada y qué salida?** Busca en la salida el commit, la imagen o la etiqueta; la configuración (variables, modo, número de copias); y el resultado tal como salió. Anota lo que falte.
   3. **¿Es la misma configuración que la afirmación?** Compara lo que dice la frase con lo que corrió la prueba. Ejemplo: la frase habla de producción y la prueba corrió en modo de solo detección.
   4. **¿Qué veredicto?** Usa esta regla:
      - La prueba muestra **todo** lo que dice la frase → **respaldada**.
      - La prueba muestra **una parte** (menos copias, menos tiempo, otra condición) → **respaldada con un alcance menor**.
      - No hay prueba, o la prueba no corrió → **sin prueba**.
      - La prueba muestra **lo contrario** de una parte de la frase → **contradicha** (en esa parte).
   5. **Escribe la frase honesta:** cómo dirías la afirmación para que la evidencia la respalde completa.

4. **Llena la tabla:**

| | Prueba | Versión, entrada y salida | ¿Misma configuración? | Veredicto | Frase honesta |
|---|---|---|---|---|---|
| A · copia caída sin errores | | | | | |
| B · reversión en menos de un minuto sin perder datos | | | | | |
| C · el WAF bloquea inyección SQL | | | | | |
| D · monitoreada 24/7 con trazas | | | | | |

**Así se ve una fila llena** (con el ejemplo del paso 1, no con las de Villa Nube):

| | Prueba | Versión, entrada y salida | ¿Misma configuración? | Veredicto | Frase honesta |
|---|---|---|---|---|---|
| «Rechaza pedidos pequeños» | M3 de `verificar.sh` | el commit de hoy · `PEDIDO_MINIMO=0` · 201 | No: la frase supone el mínimo de 20 000 | Contradicha con esa configuración | «Con `PEDIDO_MINIMO=20000`, un pedido por debajo del mínimo se rechaza con 422 (prueba M3)» |

**Predice antes de ver.** ¿Cuál crees que sale peor librada? ______________________

**Piensa como arquitecto.** La frase B tiene dos partes, «menos de un minuto» y «sin perder datos». Una evidencia puede respaldar una parte y contradecir otra. ¿Cómo escribirías el veredicto para que nadie lo lea como «todo mal»?

5. **Compara** con las respuestas, que están al final del archivo de afirmaciones dentro de un bloque plegado. Ábrelas solo cuando hayas llenado las cuatro filas.

## Ejercicio 4 · Auditoría en equipo de una entrega del curso

*En equipos de tres, en salas · 45 minutos.*

**Qué vas a aprender:** a revisar un proyecto ajeno con una lista acordada, a respetar el alcance y a escribir lo que comprobaste sin ayuda, con evidencia.

**A qué sala vas y qué entrega te toca.** El profesor reparte las salas. Cada entrega la revisan varias salas por separado; al final comparan lo que encontraron.

| Salas | Entrega | Carpeta | Puerto |
|---|---|---|---|
| 1, 4, 7, 10 | **BiciBarrio** · equipo Pedal | `casos/bici-barrio` | 9100 |
| 2, 5, 8, 11 | **Biblioteca La Esquina** · equipo Página | `casos/biblioteca` | 9200 |
| 3, 6, 9, 12 | **Mercado Raíces** · equipo Cosecha | `casos/mercado` | 9300 |

**Los tres papeles.** Rótenlos si quieren, pero que siempre haya uno de cada uno:

| Papel | Qué hace |
|---|---|
| **Lector** | Lee el README en voz alta, paso por paso, y dice qué escribir **exactamente como está**. No corrige nada. |
| **Operador** | Comparte pantalla y escribe los comandos en su copia limpia. Lee en voz alta lo que sale. |
| **Registrador** | Lleva el acta: cada paso, lo que pasó y la evidencia. Puede hacerlo sin Docker. |

**Cómo se reparte el tiempo:** 3 minutos de alcance, 12 siguiendo el README, 12 de lista de chequeo, 10 para una afirmación y 8 para los hallazgos.

**La regla de hoy:** nadie le puede preguntar al equipo que hizo la entrega (no existe). Si tienen que **adivinar** algo para seguir, lo anotan: es un paso que falta en su README.

**Paso 0 · Abran el acta y escriban el alcance (3 minutos)**

El registrador, desde `clases/clase-09-v2`:

```bash
cp plantillas/acta-de-auditoria.md entrada-limpia/acta-SALA-N.md
```

Cambia `N` por el número de la sala. Abre el archivo en tu editor y llena el encabezado: caso, sala, papeles, fecha y hora, **versión revisada** (el commit que mostró la entrada limpia del ejercicio 2), cómo lo descargaron y el alcance. Para hoy, el alcance es el mismo para todas las salas:

> Se revisa el arranque local con Docker Compose desde una entrada limpia, las pruebas de `verificar.sh` y las afirmaciones del README. La integración continua queda fuera (la entrega vive en el repositorio del curso) y no hay nube.

- [ ] El encabezado del acta está lleno.

**Paso 1 · Sigan su README al pie de la letra (12 minutos)**

El operador entra a la entrega **en la copia limpia** (la del ejercicio 2), desde `clases/clase-09-v2`:

```bash
cd entrada-limpia/curso/clases/clase-09-v2/casos/CARPETA
cat README.md
```

Cambia `CARPETA` por `bici-barrio`, `biblioteca` o `mercado`. Compruébalo con `pwd`: debe contener `entrada-limpia/curso`.

1. El lector lee un paso y el operador hace **exactamente** lo que dice, sin corregir nada. Si dice `cd C:\Users\...`, lo escribe y anotan que falló.
2. Después de cada paso, el registrador agrega una fila en la tabla de la **sección 1** del acta.
3. Si el README se detiene y necesitan adivinar para seguir (crear un archivo, cambiar un puerto), lo hacen **y lo anotan como adivinado**. Así llegan a las pruebas.

**Así se ve la tabla de la sección 1 bien llena** (con el caso del profesor, no con el de ustedes):

| Paso del README | Lo que hicimos | Lo que pasó | ¿Tuvimos que adivinar? |
|---|---|---|---|
| 1 · `cd /Users/laura/...` | Lo escribimos tal cual | `No such file or directory` | Sí: seguimos desde la carpeta del caso |
| 2 · `docker compose up -d --build` | Lo escribimos | `env file ... .env not found` | Sí: copiamos `.env.ejemplo` como `.env` porque lo vimos en la carpeta |
| 3 · «abre localhost:9000/salud» | `curl localhost:9000/salud` | `{"estado":"ok", ...}` | No |

- [ ] Cada paso del README tiene su fila, también los que fallaron.

**Para preguntarle al sistema, no al README.** Estos comandos no cambian nada y responden lo que el README a veces no dice:

| Pregunta | Comando (desde la carpeta de la entrega) |
|---|---|
| ¿Qué corre, con qué imagen y en qué puerto? | `docker compose ps` |
| ¿Con qué configuración corre? | `docker compose exec SERVICIO printenv` (el servicio es `bici`, `biblioteca` o `mercado`) |
| ¿Qué archivos ignora Git? | `cat .gitignore` y `git check-ignore -v RUTA` |
| ¿Qué imágenes y etiquetas hay, y cuándo se crearon? | `docker image ls` |
| ¿Hay etiquetas de versión en el repositorio? | `git tag` |

**Paso 2 · Lista de chequeo (12 minutos)**

*2.1 · Una ayuda para empezar.* Desde `clases/clase-09-v2` (en otra terminal, o con `cd` de vuelta):

```bash
bash scripts/auditar.sh entrada-limpia/curso/clases/clase-09-v2/casos/CARPETA
```

   Les deja pistas ✔, ✘ y ?. Recuerden: lo que `auditar.sh` marca con ✔ va en **solo leído**, a menos que ustedes lo hayan visto funcionar.

![Las cuatro casillas de la lista de chequeo](img/cuatro-casillas.png)

*2.2 · Recorran los nueve puntos.* Peguen la tabla de `lista-de-chequeo.md` en la sección 2 del acta. Para cada punto, hagan la revisión de esta tabla, marquen **una sola** casilla y escriban la evidencia (el comando y lo que vieron, o el archivo y la línea):

| # | Punto | Cómo lo revisan | Comprobado si… |
|---|---|---|---|
| 1 | Arranque | Miren su tabla de la sección 1 | Llegaron al final sin adivinar |
| 2 | Imagen | Abran el `Dockerfile` y el `compose.yaml`: busquen `FROM` y `image:` | La construyeron ustedes y la etiqueta no es `latest` |
| 3 | CI | Fuera de alcance hoy | Escriban qué revisarían si existiera |
| 4 | IaC | Busquen `compose.yaml` | Lo usaron para levantar el entorno |
| 5 | Configuración | Busquen `.env.ejemplo` y el paso que lo copia; con la entrega arriba, `docker compose exec SERVICIO printenv` | El valor que corre es el que dice el README |
| 6 | Secretos | `git grep -n -i -E "password|secret|token|api_key"` en la carpeta de la entrega | No encontraron ninguno real (los de ejemplo sí se permiten) |
| 7 | Pruebas | `bash verificar.sh` y después `bash repetir.sh 6` (si la entrega lo trae) | Pasaron todas las veces |
| 8 | Reversión | Busquen en el README cómo volver atrás | La siguieron y vieron la versión anterior funcionando |
| 9 | Telemetría | Busquen `/salud`, registros (`docker compose logs`), alertas o runbook | Vieron un registro o una señal de salud funcionar |

**Así se ve una fila bien llena:**

| # | Punto | … | Comprobado | Solo leído | Fuera de alcance | Falta | Evidencia |
|---|---|---|---|---|---|---|---|
| 5 | Configuración | … | | | | ✘ | El README no dice cómo crear el `.env`; sin él, Compose falla con `env file .env not found` (paso 2 de la sección 1) |

- [ ] Los nueve puntos tienen **una** casilla y su evidencia.

**Paso 3 · Una afirmación hasta su prueba (10 minutos)**

1. Escojan **una** frase de las que el README «garantiza» o promete y cópienla tal cual en la sección 3 del acta.
2. Hagan las mismas preguntas del ejercicio 3: ¿hay prueba?, ¿versión, entrada y salida?, ¿misma configuración?, ¿qué veredicto?
3. **Ejecuten** una prueba que la compruebe. Ideas, según la frase:

| Si la frase dice… | Pruébenlo con… |
|---|---|
| «las pruebas siempre dan el mismo resultado» | `bash repetir.sh 6` |
| «nunca se pierde» o «queda guardado aunque se reinicie» | Creen un dato, `docker compose restart`, `docker compose up -d --wait` y búsquenlo otra vez |
| un valor de configuración (minutos, pesos) | `docker compose exec SERVICIO printenv` y la prueba de `verificar.sh` que lo usa |
| «se actualiza solo» | Cambien el dato de origen y miren si la página cambia |
| «se vuelve a la versión anterior, ya probado» | Sigan el comando y miren con `docker image ls` qué versión corre y cuándo se creó |
| «funciona en cualquier computador» | Su tabla de la sección 1: ¿funcionó en el de ustedes sin adivinar? |

4. Escriban el veredicto con una frase de por qué y la **frase honesta**.

- [ ] La sección 3 está llena, con veredicto y evidencia.

**Paso 4 · Hallazgos y el crítico (8 minutos)**

1. **Hagan la lista.** Cada ✘ de la sección 2, cada «sí, tuvimos que adivinar» de la sección 1 y cada afirmación contradicha es un posible hallazgo. Escríbanlos en la tabla de la sección 4 con su tipo y cómo lo comprobaron.
2. **Ordénenlos.** Primero los de **validación, acceso, reversión o documentación**; las funciones que faltan, al final.
3. **Marquen uno como crítico:** el que más le impediría a la junta, a la biblioteca o a la cooperativa **usar o confiar** en la entrega. Escríbanlo debajo de la tabla.
4. **Llenen la sección 5:** lo que pudieron comprobar **sin adivinar**.

**Así se ve un hallazgo bien escrito:**

| # | Hallazgo | Tipo | Gravedad | Cómo lo comprobamos |
|---|---|---|---|---|
| 1 | El README no dice cómo crear el `.env`, y sin él Compose no arranca | Documentación | Crítico | Paso 2 de la sección 1: `env file .env not found` |

   Fíjense que dice **qué** pasó, **dónde** y **cómo** lo vieron. «El README está mal» no ayuda a corregir nada.

- [ ] El acta tiene un hallazgo crítico con su evidencia.

**Para entender · la mentoría de hoy.** Los problemas que más aparecen en proyectos reales y qué hacer con cada uno:

| Encuentran | Qué sugerir |
|---|---|
| Rutas personales (`/Users/...`, `C:\Users\...`) | Rutas relativas a la carpeta del repositorio, o decir desde qué carpeta se escribe cada comando |
| Falta el `.env`, una imagen o un archivo generado | Un `.env.ejemplo` y el paso que lo copia; el paso que genera el archivo; si no se puede reconstruir algo, decir qué **sí** se reconstruye |
| El README dice un puerto o un valor distinto del que corre | Preguntarle al sistema (`ps`, `printenv`) y corregir el que esté mal: el README o la configuración |
| Una prueba que pasa a veces, o solo las primeras veces | Repetirla, encontrar la causa (en el código **o en la prueba**) y corregirla, no borrarla |
| La reversión «probada» sin versión anterior real | Etiquetar las versiones y probar la reversión de verdad, o escribir que **no** está comprobada |
| El README describe algo que no se probó | Que la documentación diga solo el comportamiento comprobado, y lo demás como pendiente o limitación |

**Piensa como arquitecto.** Para seguir, su equipo tuvo que adivinar un paso y «funcionó». ¿Lo marcan como comprobado? ¿Por qué el acta distingue lo que pudieron comprobar **sin adivinar**?

> **Sin Docker:** sigan el README leyendo y usen las salidas guardadas de su entrega: BiciBarrio `10` a `14`, Biblioteca `20` a `22`, Mercado `30` a `33`. Marquen en **solo leído** lo que no ejecutaron ustedes; es una auditoría válida si el acta lo dice.

## Ejercicio 5 · Corrección crítica

*Primero el caso con el profesor (7 minutos), la propuesta de la IA en parejas (6 minutos) y después la corrección en equipo (12 minutos).*

**Qué vas a aprender:** que repetir una prueba encuentra defectos, que la corrección se comprueba repitiendo la misma prueba, y a decidir qué propuestas de última hora aceptar.

**Paso 1 · El caso del profesor: una prueba que pasa a veces**

Al preparar esta clase, el ensayo encontró algo: la prueba M5 («el pedido creado se puede consultar») a veces fallaba. El Dockerfile de Mercado Raíces arranca **dos procesos** de gunicorn y cada uno guarda sus pedidos en su propia memoria: si el pedido se crea en uno y la consulta cae en el otro, responde 404.

El profesor lo muestra en su `clases/clase-09-v2` (no en la copia limpia):

```bash
cd caso-mercado
cp .env.ejemplo .env
docker compose -f compose.yaml -f fallas/dos-procesos.yaml up -d --wait
bash repetir.sh 10
```

El segundo `-f` agrega un archivo que cambia **solo** una cosa: arranca dos procesos en vez de uno. `repetir.sh 10` corre las cinco pruebas diez veces y cuenta cuántas vueltas pasan completas.

La corrección está en `compose.yaml` (`--workers 1`, con un comentario que explica por qué). Se repite la **misma** prueba:

```bash
docker compose up -d --wait
bash repetir.sh 10
```

```text
# Con dos procesos
  vuelta  1: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  vuelta  2: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  vuelta  3: 5 de 5
  vuelta  4: 5 de 5
  vuelta  5: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  ...
Resultado: 3 de 10 vueltas pasan completas.

# Con un proceso (la corrección)
Resultado: 10 de 10 vueltas pasan completas.
```

- [ ] Viste fallar M5 con dos procesos (el número de vueltas puede ser distinto de 3: es al azar).
- [ ] Con un proceso, 10 de 10.

**Para entender.** Fíjate en tres cosas. La prueba no estaba mal: **encontró** el defecto; borrarla habría escondido el problema. La corrección no agrega nada nuevo: quita una causa. Y el efecto se comprueba con la misma prueba de antes, no con una nueva. Ojo: un solo proceso arregla la consulta, pero los pedidos siguen en memoria. Eso se declara como limitación.

> **Sin Docker:** lee `06-repetir-prueba.txt`. Al terminar, el profesor escribe `docker compose down` y `cd ..`.

**Paso 2 · La propuesta de la IA (en parejas)**

Abre `ejercicios/ia/propuesta-de-la-ia.md`: un asistente propuso seis «mejoras de última hora» para la entrega de BiciBarrio. Para cada una:

1. Pregúntate: **¿quita la causa de un defecto que ya encontramos, o agrega algo nuevo?**
2. Pregúntate: **¿puedo comprobar su efecto hoy con una prueba que ya tengo?**
3. Decide: **aceptar** (corrige un defecto y se comprueba hoy), **ajustar** (la idea sirve pero hay que achicarla) o **rechazar** (agrega algo grande o no se puede comprobar hoy).
4. Escribe en una línea cómo comprobarías su efecto.

| # | Propuesta (en pocas palabras) | ¿Corrige o agrega? | ¿Se comprueba hoy? | Decisión | Cómo comprobaría su efecto |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |

**Paso 3 · La corrección de su equipo (en la sala, 12 minutos)**

Vuelvan a la sala, con el acta y la entrega **en la copia limpia**.

1. **Lean el hallazgo crítico** del acta.
2. **Reprodúzcanlo.** Repitan el comando de «Cómo lo comprobamos» y confirmen que ven el mismo problema. Anoten la salida: es el **antes**.
3. **Decidan si cabe hoy.** Tienen unos 10 minutos. Correcciones que caben: agregar un paso al README, corregir un valor de `.env.ejemplo`, quitar una ruta personal, fijar la versión de una imagen, corregir una prueba que deja datos ocupados, escribir una limitación. Si no cabe (por ejemplo, guardar los datos en una base de datos), vayan al punto 6.
4. **Corrijan** quitando la causa, sin agregar funciones nuevas. Editen los archivos de la copia limpia con su editor.
5. **Repitan la misma prueba** que mostró el problema. Si cambiaron `.env.ejemplo`, vuelvan a copiarlo y a encender: `cp .env.ejemplo .env` y `docker compose up -d --wait`. Si cambiaron el sitio o la imagen: `docker compose up -d --build --wait`. Anoten la salida: es el **después**.
6. **Escriban el resultado** en la sección 6 del acta: qué cambiaron, qué prueba repitieron, el antes y el después. Si no cupo, escriban qué sí funciona y qué queda como limitación.
7. Para ver todo lo que cambiaron: `git diff`. Esa es la evidencia de la corrección.

<details>
<summary>¿Se quedaron sin pistas? Ábranlas solo si llevan 5 minutos sin avanzar</summary>

- **BiciBarrio:** comparen lo que la junta acordó (README) con lo que corre (`printenv MAX_MINUTOS`). Y miren qué le pasa al parque después de 4 vueltas de `repetir.sh`: ¿la prueba devuelve la bicicleta? Para que la prueba se pueda repetir, agreguen a `verificar.sh`, justo después de la línea de B4:
  `id="$(grep -oE '"id": ?"[0-9]+"' /tmp/bb_cuerpo | grep -oE '[0-9]+')"`
  y antes de `if [ "$fallas" -eq 0 ]`:
  `prueba "B7 · la bicicleta se devuelve" 200 "$(cod -X POST "$URL/prestamos/${id:-0}/devolucion")"`
- **Biblioteca:** ¿qué archivo pide la página que no llegó a la copia limpia? `cat .gitignore`. Y lean qué hace `generar-catalogo.sh`.
- **Mercado (Cosecha):** comparen el pedido mínimo que dice el README con `printenv PEDIDO_MINIMO`. Y lean `.env.ejemplo` línea por línea: ¿todo lo que hay ahí se puede publicar?

</details>

- [ ] Repitieron la prueba que mostró el problema y anotaron el antes y el después.

> **Sin Docker:** las correcciones del ensayo están en `15-bici-correccion.txt`, `23-biblioteca-correccion.txt` y `34-mercado-correccion.txt`. Léanlas **después** de decidir su propia corrección.

**Piensa como arquitecto.** Un compañero dice: «la prueba de BiciBarrio solo falla desde la quinta vez; en la vida real nadie la corre cinco veces». ¿Es un defecto de la API, de la prueba o de los dos? ¿Qué le pasaría a la junta el sábado en que se prestan las seis bicicletas?

## Ejercicio 6 · Mesa del arquitecto: informe de sala y contraste

*Todo el grupo · 30 minutos.*

**Qué vas a aprender:** a reportar una auditoría con evidencia en tres minutos, y a ver que dos revisiones del mismo sistema pueden llegar a conclusiones distintas por lo que cada una comprobó.

**Paso 1 · Preparen el informe (en la sala, 5 minutos).** Copien la plantilla:

```bash
cp plantillas/informe-de-sala.md entrada-limpia/informe-SALA-N.md
```

Llénenla con frases cortas, **solo con lo que está en el acta**. Decidan quién lo lee y quién muestra la evidencia en pantalla (una salida, un `git diff`).

**Paso 2 · Los informes (en la sesión principal, 20 minutos).** Por cada entrega:

1. Una sala lee su informe: **3 minutos**.
2. Otra sala que revisó la misma entrega dice en **un minuto** qué encontró distinto: un hallazgo que la primera no vio, o algo que marcó como comprobado y la otra como solo leído.
3. El profesor pregunta y el grupo responde (2 minutos):
   - ¿Le confiarían esta entrega a la junta, a la biblioteca o a la cooperativa? ¿Con qué condición?
   - ¿Qué hallazgo es de **documentación** y cuál de **validación**? ¿Cuál cuesta más si llega a producción?

**Paso 3 · La pregunta de cierre (5 minutos).** Las tres entregas tenían algo en común: el README prometía más de lo que estaba probado. Si tú fueras el arquitecto que recibe estas entregas, ¿qué **una** regla pondrías para que no vuelva a pasar? Escríbela en el chat. Ejemplos: «ningún README sale sin una entrada limpia de otra persona», «cada afirmación del README cita su prueba».

## Ejercicio 7 · Exit ticket

*Individual · 5 minutos.*

Responde en el chat o en el formulario:

1. La entrega que auditó tu equipo y la **versión** que revisaron (el commit): ______________________
2. El hallazgo crítico y cómo lo comprobaron: ______________________
3. La corrección que hicieron y la prueba que repitieron (antes → después): ______________________
4. Una afirmación que el README hacía y que **no** pudieron comprobar, y por qué: ______________________

**Antes de la Clase 10:**

- [ ] `git pull` en la carpeta del curso y lee la guía de la Clase 10.
- [ ] Guarda tu acta y tu informe de sala (están en `entrada-limpia/`, que **no** se sube a Git): cópialos a una carpeta tuya o súbelos al formulario del curso antes de borrar la copia limpia.
- [ ] Apaga lo que quedó encendido: `docker ps` y `docker compose down` en cada carpeta que aparezca.
- [ ] Opcional: Platzi M6, para ver cómo se escribe un runbook.

## Comandos, problemas frecuentes y retos

### Problemas frecuentes

| Síntoma | Causa probable | Qué hacer |
| --- | --- | --- |
| `env file ... .env not found` | No copiaste el `.env` en esa carpeta | `cp .env.ejemplo .env` (en la copia limpia también) |
| `port is already allocated` | Otro laboratorio usa ese puerto | `docker ps` y apágalo con `docker compose down` en su carpeta |
| `curl: (7) Failed to connect` o `000` | La entrega no está encendida, o está en otro puerto | `docker compose ps` dice en qué puerto está publicada |
| `entrada-limpia/` no tiene la carpeta `clase-09-v2` | Tu carpeta del curso no estaba actualizada | `git pull` en la carpeta del curso y vuelve a correr `entrada-limpia.sh` |
| `auditar.sh` marca ✘ en algo que sí existe | Busca nombres comunes; la entrega usa otros | Revísalo a mano y anota en el acta por qué es ✔ |
| `repetir.sh` da 10 de 10 con `dos-procesos.yaml` | Mala suerte (o buena): es al azar | Repite con `bash repetir.sh 20` |
| Cambiaste `.env.ejemplo` y no cambia nada | El contenedor lee `.env`, no el ejemplo | `cp .env.ejemplo .env` y `docker compose up -d --wait` |
| Cambiaste el sitio y la página sigue igual | Los archivos viajan dentro de la imagen | `docker compose up -d --build --wait` |

### Retos (si terminas antes)

1. **Audita una segunda entrega.** Toma otra de las tres y haz solo el paso 1 del ejercicio 4. ¿Hasta dónde llegas sin adivinar?
2. **Escribe el README B de tu entrega.** Con lo que encontraste, reescribe el README de la entrega como el README B del caso del profesor: pasos que se copian, lo que debes ver y una tabla «Lo que está comprobado y lo que no». Pruébalo desde otra entrada limpia.
3. **Una reversión de verdad para Cosecha.** Construye una `mercado-raices:0.3.0` real (por ejemplo, con otro mensaje en `/salud`), sube a la 0.4.1 y vuelve. Escribe qué se revirtió y qué no (los pedidos).
4. **Un punto más para `auditar.sh`.** Agrega una revisión que te habría servido hoy (por ejemplo, avisar si `.gitignore` ignora un archivo que la página pide). Pruébala con las tres entregas.

### Respuestas de «Reproducibilidad en 10 minutos»

1. En el computador del autor existe un `.env` que creó hace tiempo y que Git ignora. En tu copia no llegó. Falta un `.env.ejemplo` y el paso `cp .env.ejemplo .env` en el README.
2. Qué **versión** se desplegó y a cuál se volvió (¿existía de verdad esa versión anterior?), con qué **configuración y datos** (¿la versión nueva cambió la base de datos?) y qué **salida** mostró que funcionó (y cuánto tardó, si lo afirman).
3. **No** está bien: con el mismo código, algo cambia a partir de la quinta vez. Busca qué deja cada vuelta (datos ocupados, archivos, conexiones), corrige la causa (en el código o en la prueba) y repite la misma prueba.
4. No. Revisas lo que sí puedes: el README, el código, las salidas guardadas o los registros con fecha. Y escribes el alcance: «sin acceso a la cuenta; revisé los registros del día X». Eso también es evidencia.

**Más a fondo.** Reproducibilidad, versiones, pruebas intermitentes, auditoría y cómo se llama cada cosa en AWS, Azure y Google Cloud: `docs/guia-reproducibilidad.md`.

> Material de apoyo generado con asistencia de IA y revisado por el profesor del curso.
