# Clase 9 · Guía del estudiante y ejercicios

Auditoría, reproducibilidad y portafolio · Nube Intermedio · Semana 5. Hoy no aprendes una herramienta nueva: revisas que lo que ya construiste lo pueda arrancar y entender **otra persona**, y ensayas la defensa del miércoles. Todo corre en tu computador con **Docker Compose** y no necesitas cuenta de nube.

## Antes de empezar

### El problema de hoy

Llevas ocho clases construyendo: un contenedor, un pipeline, un despliegue con reversión, infraestructura como código, una red con borde y alertas. Todo funciona **en tu computador**. Ahora piensa en esto:

- Tu compañera descarga tu repositorio mañana a las 7 a. m. ¿Lo arranca siguiendo tu README, sin escribirte?
- Tu README dice «las pruebas pasan». ¿Con qué versión? ¿Con qué configuración? ¿Pasan siempre o pasaron una vez?
- El miércoles tienes 5 minutos para defender tu proyecto frente a 35 personas. ¿Qué muestras, y qué evidencia tienes de cada cosa que dices?

Hoy respondemos tres preguntas:

1. **¿Otra persona puede reconstruirlo?** Una **entrada limpia**: descargar el proyecto en una carpeta nueva y seguir el README al pie de la letra.
2. **¿Lo que dice el README está probado?** Seguir una afirmación hasta su prueba y revisar **versión, entrada y salida**.
3. **¿Qué defiendo el miércoles?** Una versión candidata, una corrección crítica incorporada y una defensa ensayada.

### La idea central: de la afirmación a la prueba

Cada frase de tu README o de tu defensa es una **afirmación**. Para que otra persona confíe en ella, tiene que poder seguirla hasta una **prueba** que pueda repetir:

![De la afirmación a la prueba](img/afirmacion-prueba.png)

Si falta alguna de las piezas, la afirmación queda **sin prueba**. Y si la prueba corrió con otra versión u otra configuración, prueba otra cosa. Esto no es desconfianza: es lo que hace cualquier equipo antes de poner algo en producción o de recibir un sistema de otro equipo.

### Te llevas

- La experiencia de seguir dos README del mismo proyecto: uno que se detiene en el segundo paso y otro que llega a «5 de 5».
- Un defecto real encontrado al **repetir** una prueba, corregido y comprobado.
- Tu proyecto **auditado por otra persona** desde una entrada limpia, con un acta.
- Una **corrección crítica** incorporada, tu **versión candidata** marcada y tu **defensa ensayada** con preguntas.

**Cómo vamos a trabajar.** Primero lo hace el profesor, luego lo haces con él y después en tu proyecto, con otra persona revisándolo. Hoy no agregues funciones nuevas: la revisión prioriza defectos de **validación, acceso, reversión o documentación**. Si algo falla, copia en el chat el comando que escribiste y la primera línea que dice `Error`.

### Alistamiento (antes de la clase)

Hazlo en casa: construir la imagen la primera vez tarda unos minutos y en clase no hay tiempo de esperar.

**Paso A · Actualiza la carpeta del curso**

Estás en la carpeta donde clonaste el curso, `estudia-nube`.

```bash
cd estudia-nube
git pull
ls clases
```

Debes ver: en la lista aparece `clase-09`.

**Si no sale así.** `git status` te dice si tienes cambios sin guardar que impiden el `pull`. Si los tienes y no los necesitas, pregúntale al profesor antes de borrarlos.

- [ ] Ves `clase-09`.

**Paso B · Revisa que tengas todo**

Estás en `estudia-nube`. Abre Docker Desktop y espera a que diga que está corriendo.

```bash
cd clases/clase-09
bash scripts/verificar-instalacion.sh
```

Revisa git, Docker, Docker Compose, curl y que el puerto 9000 esté libre. No cambia nada.

Debes ver: cinco líneas con ✔ y al final `Todo listo para la Clase 9.`

**Si no sale así.** Cada ✘ dice qué falta. El más común es `El puerto 9000 está ocupado`: escribe `docker ps`, mira qué contenedor usa el 9000 y apágalo desde la carpeta de su clase con `docker compose down`.

- [ ] Dice `Todo listo para la Clase 9.`

**Paso C · Construye la imagen del caso**

Estás en `clases/clase-09`.

```bash
cd caso-mercado
cp .env.ejemplo .env
docker compose build
```

Crea tu `.env` local (Git no lo sube) y construye la imagen `mercado-raices:0.4.0`.

Debes ver: al final, una línea parecida a `mercado-raices:0.4.0  Built`.

**Si no sale así.** Si dice `env file ... not found`, te faltó el `cp`. Si se queda descargando, revisa tu internet y vuelve a escribir `docker compose build`: continúa donde quedó.

- [ ] La imagen quedó construida.

**Paso D · Alista tu proyecto**

- [ ] Tu proyecto está **subido a GitHub**, con lo de la Clase 8 incluido (evidencia, runbook, `ADR-004`). Compruébalo abriendo tu repositorio en el navegador, no en tu computador: hoy otra persona lo va a descargar desde ahí, y lo que no está en GitHub no existe para ella.
- [ ] Si tu repositorio es privado, decide si lo haces público por hoy o si agregas a tu pareja como colaboradora (en GitHub: *Settings → Collaborators*).
- [ ] Escribiste en un papel o en una nota **la afirmación de confiabilidad** que otra persona debería poder seguir hasta su prueba (la parte 6 de tu evidencia de la Clase 8). Ejemplo: «si una copia se cae, los usuarios no ven errores».
- [ ] Si tu proyecto usa la nube o claves que no puedes compartir: guarda **muestras locales o registros** (salidas, capturas con fecha) en `docs/evidencias/` para que quien te revise tenga algo que comprobar.

**Paso E · Lee y responde**

- [ ] Leíste **«Reproducibilidad en 10 minutos»** (justo abajo) y respondiste sus cuatro preguntas.
- [ ] Opcional: Platzi M1 a M5, solo lo que necesites retomar para tu proyecto, y M6 para consolidar tu runbook.

**No puedo usar Docker.** Usa **Codespaces** (la guía está en `docs/guia-codespaces.md`). Si tampoco funciona, haz la clase con las **salidas guardadas** en `ejercicios/salidas/`: son lo que mostró la terminal en un ensayo real de toda la clase. Cada ejercicio te dice cuál leer. Los ejercicios 3, 6 y 7 no necesitan Docker, y en el 4 puedes revisar un proyecto leyendo y declarando el alcance.

### Reproducibilidad en 10 minutos (léelo antes de la clase)

Si nunca has revisado un proyecto ajeno, esta sección es para ti. Son seis ideas. Al final hay cuatro preguntas. Si quieres más ejemplos y el equivalente en AWS, Azure y Google Cloud, lee la guía temática `docs/guia-reproducibilidad.md`.

**1 · «En mi computador funciona» no es una prueba**

Tu computador tiene cosas que el repositorio no tiene: tu `.env`, imágenes que ya construiste, una base de datos con datos de prueba, una variable que exportaste hace dos semanas y olvidaste. Una **entrada limpia** es una carpeta nueva donde solo llega lo que está en Git. Si el proyecto arranca ahí siguiendo el README, es **reproducible**.

**2 · El README es una receta, y se prueba cocinándola**

Un README útil responde, en orden: qué necesito instalar (con versión), qué comandos escribo (copiables, desde qué carpeta), qué debo ver si salió bien, y qué hago si algo falla. Las rutas personales (`/Users/laura/...`, `C:\Users\...`) y los pasos que «todo el mundo sabe» son las fallas más comunes.

**3 · Versión, entrada y salida**

Una prueba solo dice algo si sabes **qué versión** corrió (commit, etiqueta o imagen), **qué le diste** (configuración, datos) y **qué devolvió**. «Las pruebas pasan (ver captura)» no tiene ninguna de las tres.

**4 · Una prueba que pasa una vez no prueba mucho**

Algunos defectos aparecen a veces: cuando la petición cae en otro proceso, cuando hay dos usuarios al tiempo, cuando el contenedor se reinicia. Repetir la prueba diez veces es barato y encuentra cosas.

**5 · Declarar el alcance es parte de la evidencia**

No siempre puedes comprobarlo todo: no tienes acceso a la nube de tu compañero, o una prueba tarda una hora. Eso está bien si lo **escribes**: «revisé los registros guardados del 8 de diciembre, no ejecuté el despliegue». Una limitación dicha por ti es una decisión. Descubierta por otro, es un problema.

**6 · Defender es mostrar evidencia, no enumerar herramientas**

«Usamos Docker, GitHub Actions, Terraform y Prometheus» no le dice nada a nadie. «Cuando una copia se cae, los ciudadanos no ven errores: aquí está el tráfico de ese momento, 162 radicaciones bien y ningún 5xx» sí. Una defensa breve tiene cinco partes: **necesidad, flujo, falla y recuperación, una limitación y una decisión sobre recursos**.

**Comprueba que entendiste** (las respuestas están al final de la guía)

1. Tu README dice `docker compose up` y tu compañero recibe `env file .env not found`. En tu computador funciona. ¿Qué pasó?
2. «Probamos la reversión y funciona», dice un equipo. ¿Qué tres datos le pedirías?
3. Una prueba pasó 7 de 10 veces. ¿El proyecto está bien, mal o no se sabe? ¿Qué harías?
4. No puedes ejecutar el proyecto de tu compañera porque usa su cuenta de AWS. ¿Tu auditoría queda vacía?

### Las 9 palabras de hoy

| Palabra | Qué significa | En el caso de hoy |
| --- | --- | --- |
| Reproducible | Otra persona obtiene el mismo resultado siguiendo los mismos pasos | Arrancar Mercado Raíces con el README B y llegar a «5 de 5» |
| Entrada limpia | Una copia recién descargada, sin nada de tu computador | `bash scripts/entrada-limpia.sh` |
| Auditoría | Revisar un sistema contra una lista acordada y dejar evidencia de lo revisado | `lista-de-chequeo.md` y el acta |
| Afirmación de confiabilidad | Una frase sobre cómo se comporta el sistema, sobre todo ante fallas | «Rechaza pedidos pequeños», «vuelve sola si se cae» |
| Evidencia | Lo que muestra que una afirmación es cierta: un comando que se repite o una salida con fecha | `ejercicios/salidas/04-version-b.txt` |
| Alcance | Lo que la revisión cubre y lo que no, dicho de antemano | «Sin acceso a la nube: se revisan las salidas guardadas» |
| Versión candidata | La versión exacta que vas a defender: un commit marcado con una etiqueta y su imagen | `v0.4.0-candidata` + `mercado-raices:0.4.0` |
| Prueba intermitente | Una prueba que a veces pasa y a veces no, con el mismo código | M5 con dos procesos: 7 de 10 |
| Portafolio | El documento que cuenta tu proyecto con evidencia; el guion de tu defensa | `docs/portafolio.md` |

### Los comandos de hoy

Todos se escriben desde `clases/clase-09` (los de `docker compose`, `verificar.sh` y `repetir.sh`, desde `clases/clase-09/caso-mercado`).

| Comando | Qué hace | ¿Cambia algo? |
| --- | --- | --- |
| `bash scripts/entrada-limpia.sh` | Descarga el curso en una carpeta nueva y dice qué versión es y qué no llegó | Crea `entrada-limpia/` |
| `bash scripts/entrada-limpia.sh URL [RAMA]` | Lo mismo con el repositorio de otra persona | Crea `entrada-limpia/` |
| `bash scripts/auditar.sh CARPETA [README]` | Revisa los archivos contra la lista de chequeo. **No arranca nada** | No |
| `cp .env.ejemplo .env` | Crea la configuración local (no se sube a Git) | **Sí** |
| `docker compose up -d --build --wait` | Construye y enciende el caso, y espera a que esté sano | **Sí** |
| `bash verificar.sh` | Las cinco pruebas de aceptación de Mercado Raíces | Crea pedidos de prueba |
| `bash repetir.sh 10` | Repite `verificar.sh` diez veces y cuenta cuántas pasan completas | Crea pedidos de prueba |
| `docker compose exec mercado printenv PEDIDO_MINIMO` | Muestra la configuración que **de verdad** está corriendo | No |
| `git tag -a v1.0.0-candidata -m "..."` | Marca la versión que vas a defender | **Sí** (en tu repositorio) |
| `docker compose down` | Apaga el caso | **Sí** |

### El laboratorio

Está en `clases/clase-09` del repositorio del curso, github.com/dlemusg/Estud-IA-Nube-Int. Es un caso inventado: no uses datos personales reales.

| Carpeta | Qué tiene |
| --- | --- |
| `lista-de-chequeo.md` | Los nueve puntos de la auditoría: arranque, imagen, CI, IaC, configuración, secretos, pruebas, reversión y telemetría |
| `caso-mercado/` | Mercado Raíces (el proyecto de práctica de la Clase 1) empaquetado con Compose y **dos README**: la versión A y la versión B |
| `scripts/` | Entrada limpia, revisión estática (`auditar.sh`) y el ensayo completo |
| `ejercicios/` | Las afirmaciones de Villa Nube, la propuesta de la IA y las **salidas guardadas** |
| `plantillas/` | El acta de auditoría, el portafolio y la pauta del ensayo de defensa |
| `ejemplos/` | Un portafolio resuelto de Mercado Raíces |

## Ejercicio 1 · ¿Lo podría arrancar otra persona?

*En parejas · apertura · 10 minutos.*

**Qué vas a aprender:** a notar todo lo que tu proyecto necesita y que no está escrito en ningún lado.

**Paso 1.** Abre el README de tu proyecto en GitHub (no en tu computador). Léelo como si nunca hubieras visto el proyecto. ¿Cuál es el primer paso donde tendrías que adivinar algo? ______________________

**Paso 2.** Escribe tres cosas que tu computador tiene y que alguien que descarga tu repositorio **no** tendría. Piensa en archivos, variables, imágenes, cuentas y datos. ______________________

**Paso 3.** Cuéntale a tu pareja la afirmación de confiabilidad que trajiste. Tu pareja pregunta: «¿cómo lo compruebo yo, sin ti?». ¿Tienes respuesta? ______________________

**Para entender.** Casi todos los proyectos tienen algo en el paso 2: el `.env`, una imagen construida a mano, una variable exportada, un dato cargado. No es un error grave tenerlo; el error es que **no esté escrito**. Hoy lo vas a encontrar en el caso de la clase y en tu proyecto.

## Ejercicio 2 · Sigue conmigo: una entrada limpia

*Individual, al mismo tiempo que el profesor · 25 minutos.* Marca la casilla cuando veas el resultado.

**Qué vas a aprender:** a descargar un proyecto como lo haría otra persona, a seguir un README al pie de la letra y a distinguir lo que **comprobaste** de lo que solo **leíste**.

**Paso 1 · La entrada limpia**

```bash
cd estudia-nube/clases/clase-09
bash scripts/entrada-limpia.sh
```

```text
== Entrada limpia de (curso) ==
  Carpeta:  (curso)/clases/clase-09/entrada-limpia/curso
  Versión:  720ea60 · 2026-12-13 15:04 · Clase 9: laboratorio de auditoría
  Rama:     clase-09
  Etiqueta: (ninguna: anota el commit de arriba como la versión revisada)
  Revisado: 2026-12-13 15:08 UTC

== Lo que NO llegó (porque no está en Git) ==
  ✘ clases/clase-09/caso-mercado/compose.yaml pide .env y no existe en la copia limpia
```

(Verás también avisos de laboratorios de clases anteriores que piden un `.env`. Hoy solo nos importa el de `clase-09`.)

- [ ] Anotaste el **commit**: es la versión que estás revisando.
- [ ] Ves que el `.env` del caso **no llegó**. En tu carpeta de trabajo sí existe (lo creaste en el alistamiento). Esa es la diferencia entre tu computador y el de otra persona.

**Para entender · qué hizo el script.** Descargó el curso desde GitHub en `entrada-limpia/curso`, como lo haría otra persona, y comparó lo que pide el proyecto con lo que llegó. No te cambia de carpeta: sigues en `clases/clase-09`.

**Si no sale así.** Si dice que no pudo descargar, revisa tu internet y que `git remote -v` (en la carpeta del curso) muestre `github.com/dlemusg/Estud-IA-Nube-Int`. Si la carpeta `entrada-limpia/` ya existía de un intento anterior, el script la reemplaza.

**Predice antes de ver.** El README versión A dice `docker compose up -d --build`. ¿Qué va a pasar en la copia limpia? ______________________

**Paso 2 · Sigue el README versión A al pie de la letra**

Empiezas en `clases/clase-09`. Con el primer `cd` entras a la **copia limpia** del caso; compruébalo con `pwd`: la ruta debe contener `entrada-limpia/curso`.

Lees el README A con `cat` y escribes sus comandos **tal como están**, aunque ya sepas que uno va a fallar. Así trabaja un auditor: no corrige por su cuenta, anota lo que pasa.

```bash
cd entrada-limpia/curso/clases/clase-09/caso-mercado
cat README-version-a.md
cd /Users/laura/Documents/nube/mercado
docker compose up -d --build
```

```text
bash: cd: /Users/laura/Documents/nube/mercado: No such file or directory

env file (copia limpia)/clases/clase-09/caso-mercado/.env not found: stat ...: no such file or directory
```

- [ ] La ruta es del computador de quien escribió el README: en el tuyo no existe.
- [ ] Compose se detiene antes de construir nada, porque falta el `.env`.
- [ ] Anotaste en tu cuaderno los dos mensajes tal como salieron.

**Para entender.** El autor de la versión A no mintió: en **su** computador funciona, porque tiene la carpeta `/Users/laura/...` y un `.env` que creó hace semanas. El README describe su computador, no el proyecto. Fíjate que el error dice exactamente qué falta; un buen auditor anota ese mensaje en el acta tal como salió.

**Paso 3 · La revisión estática**

```bash
cd ../../../../..       # sales de la copia limpia y vuelves a tu clases/clase-09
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
  ✘ el README no dice cómo volver atrás
== Afirmaciones para seguir hasta su prueba ==
  ? línea 6:... Está lista para producción, es confiable y
  ? línea 24:Volvemos a la versión anterior en menos de un minuto, sin perder ningún pedido.
  ? línea 28:La API está monitoreada 24/7.
== Resumen ==
  ✔ 12   ✘ 5   ? 4
```

- [ ] Cuentas cinco ✘ y tres afirmaciones para seguir.

Los cinco `..` te sacan de la copia limpia (`caso-mercado` → `clase-09` → `clases` → `curso` → `entrada-limpia` → tu `clase-09`). Compruébalo con `pwd`: debe terminar en `clases/clase-09`, sin `entrada-limpia`.

**Si no sale así.** `No such file or directory` quiere decir que no estás en una carpeta `clases/clase-09`. Escribe `pwd`, y si hace falta, `cd` hasta ella.

**Para entender · lo que `auditar.sh` no hace.** Solo **lee archivos**. Un ✔ suyo dice que algo está escrito, no que funciona: «hay un Dockerfile» no prueba que la imagen se construya. Por eso la lista de chequeo tiene dos columnas distintas, **comprobado** y **solo leído**.

**Paso 4 · Sigue el README versión B al pie de la letra**

```bash
cd entrada-limpia/curso/clases/clase-09/caso-mercado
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
cd ../../../../..       # vuelves a tu clases/clase-09 (no la copia limpia)
pwd
```

Debes ver: `pwd` termina en `clases/clase-09` y la ruta **no** contiene `entrada-limpia`.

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

**Para entender.** Si esa persona hubiera escrito en su README «los pedidos pequeños se rechazan» habría estado describiendo una configuración **distinta** de la que ejecutó. ¿Cómo lo reconoces? Preguntándole al sistema que corre, no al README: `printenv`, la versión que responde `/salud`, el modo que imprime el script del WAF. Si la evidencia no dice con qué configuración corrió, anótalo como duda.

> **Sin Docker:** lee `05-configuracion-distinta.txt`.

**Paso 2 · En parejas: cuatro afirmaciones de Villa Nube**

Vas a hacer con cuatro frases lo mismo que el profesor acaba de hacer con «rechaza pedidos pequeños».

1. **Abre el archivo.** Desde `clases/clase-09`:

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
| «Rechaza pedidos pequeños» | M3 de `verificar.sh` | 720ea60 · `PEDIDO_MINIMO=0` · 201 | No: la frase supone el mínimo de 20 000 | Contradicha con esa configuración | «Con `PEDIDO_MINIMO=20000`, un pedido por debajo del mínimo se rechaza con 422 (M3, 13 dic)» |

**Predice antes de ver.** ¿Cuál crees que sale peor librada? ______________________

**Piensa como arquitecto.** La frase B tiene dos partes, «menos de un minuto» y «sin perder datos». Una evidencia puede respaldar una parte y contradecir otra. ¿Cómo escribirías el veredicto para que nadie lo lea como «todo mal»?

5. **Compara** con las respuestas, que están al final del archivo de afirmaciones dentro de un bloque plegado. Ábrelas solo cuando hayas llenado las cuatro filas.

## Ejercicio 4 · Auditoría cruzada desde una entrada limpia

*En parejas, cada quien revisa el proyecto del otro · 45 minutos.*

**Qué vas a aprender:** a revisar un proyecto ajeno con una lista acordada, a respetar su alcance y a escribir lo que comprobaste sin ayuda.

**Cómo se reparte el tiempo:** 5 minutos de alcance, 10 de entrada limpia, 15 de lista de chequeo, 10 para una afirmación y 5 para hallazgos y devolución. Los dos trabajan al mismo tiempo, cada uno en su computador, revisando el proyecto del otro.

**La regla de hoy:** el autor **no toca el teclado** del revisor ni le dice qué escribir. Puede responder preguntas, pero cada pregunta se anota: es un paso que falta en su README.

**Paso 0 · Acuerden el alcance (5 minutos)**

Conversen y escriban, cada uno en su acta:

1. **Qué se revisa:** por ejemplo, el arranque local con Docker Compose y las pruebas.
2. **Qué necesita un acceso que no se comparte:** una cuenta de nube, una clave, una base de datos con datos reales.
3. **Qué se revisa en su lugar:** las salidas guardadas o los registros con fecha de `docs/evidencias/`.

Ejemplo de alcance escrito:

> Se revisa el arranque local con Compose y `bash pruebas.sh`. El despliegue en AWS queda fuera porque usa la cuenta del autor; en su lugar se revisan `docs/evidencias/despliegue-08dic.txt` y la captura de CloudWatch del 8 de diciembre.

- [ ] El alcance está escrito y los dos están de acuerdo.

**Paso 1 · Entrada limpia del proyecto de tu pareja (10 minutos)**

*1.1 · Descárgalo como lo haría otra persona.*

Estás en `clases/clase-09`. Compruébalo con `pwd`: debe terminar en `clases/clase-09`.

Escribe (cambia `USUARIO/REPOSITORIO` por el de tu pareja; cópialo de la barra del navegador):

```bash
bash scripts/entrada-limpia.sh https://github.com/USUARIO/REPOSITORIO
```

   Si el proyecto está dentro de una carpeta del repositorio, agrega `SOLO=` con esa carpeta para que el aviso de `.env` se limite a ella:

```bash
SOLO=proyectos/mi-proyecto bash scripts/entrada-limpia.sh https://github.com/USUARIO/REPOSITORIO
```

Debes ver: `== Entrada limpia de ... ==`, la carpeta, la **versión** (un commit) y la lista de lo que no llegó.

**Si no sale así.** `Repository not found` significa que es privado o que la dirección está mal. Pídele que lo haga público por hoy o que te agregue como colaborador. Si no se puede, escribe en el alcance que revisaste el código en GitHub sin descargarlo, y sigue desde el paso 2 leyendo en el navegador.

- [ ] Anotaste el commit.

*1.2 · Abre el acta.*

```bash
cp plantillas/acta-de-auditoria.md entrada-limpia/acta-PARA-NOMBRE.md
```

   Cambia `NOMBRE` por el de tu pareja. Abre el archivo en tu editor y llena el encabezado: proyecto, quién lo hizo, quién revisa, fecha y hora, **versión revisada** (el commit del paso 1.1), cómo lo descargaste (el comando de arriba) y el alcance del paso 0.

- [ ] El encabezado del acta está lleno.

*1.3 · Sigue su README al pie de la letra.*

1. Entra a la carpeta que descargaste: `cd entrada-limpia/REPOSITORIO` (y a la subcarpeta del proyecto si la hay).
2. Abre su README y haz **exactamente** lo que dice, paso por paso, sin corregir nada por tu cuenta. Si dice `cd /Users/...`, escríbelo y anota que falló.
3. Después de cada paso del README, agrega una fila en la tabla de la **sección 1** del acta.
4. Cuando el README termine (o cuando no puedas seguir), escribe `cd` de vuelta a `clases/clase-09`.

**Así se ve la tabla de la sección 1 bien llena:**

| Paso del README | Lo que hice | Lo que pasó | ¿Tuve que adivinar o preguntar? |
|---|---|---|---|
| 2 · `docker compose up -d` | Lo escribí desde la raíz | `env file .env not found` | Sí: le pregunté y me dijo que copiara `.env.ejemplo` |
| 3 · «abre el navegador en el puerto» | Probé `localhost:8080` | No respondió; con `docker compose ps` vi que era el 3000 | Sí: adiviné el puerto |
| 4 · `bash pruebas.sh` | Lo escribí | `3 de 3 pruebas pasan` | No |

- [ ] Cada paso del README tiene su fila, también los que fallaron.

**Paso 2 · Lista de chequeo (15 minutos)**

*2.1 · Una ayuda para empezar.* Desde `clases/clase-09`:

```bash
bash scripts/auditar.sh entrada-limpia/REPOSITORIO
```

   Te deja pistas ✔, ✘ y ?. Recuerda: lo que `auditar.sh` marca con ✔ va en **solo leído**, a menos que tú lo hayas visto funcionar.

![Las cuatro casillas de la lista de chequeo](img/cuatro-casillas.png)

*2.2 · Recorre los nueve puntos.* Pega la tabla de `lista-de-chequeo.md` en la sección 2 del acta. Para cada punto, haz la revisión de esta tabla, marca **una sola** casilla y escribe la evidencia (el comando y lo que viste, o el archivo y la línea):

| # | Punto | Cómo lo revisas | Comprobado si… |
|---|---|---|---|
| 1 | Arranque | Mira tu tabla de la sección 1 | Llegaste al final sin preguntar |
| 2 | Imagen | Abre el `Dockerfile` y el Compose: busca `FROM` y `image:` | La construiste tú y la etiqueta no es `latest` |
| 3 | CI | En GitHub, pestaña *Actions*: mira la última corrida | Viste la corrida en verde en el commit que revisas |
| 4 | IaC | Busca `compose.yaml`, archivos `.tf` o manifiestos | Los usaste para levantar el entorno |
| 5 | Configuración | Busca `.env.ejemplo` y el paso que lo copia; con el proyecto arriba, `docker compose exec SERVICIO printenv` | El valor que corre es el que dice el README |
| 6 | Secretos | `git grep -n -i -E "password|secret|token|api_key"` y `git log -p -5 \| grep -i -E "password|secret"` | No encontraste ninguno real (los de ejemplo, sí se permiten) |
| 7 | Pruebas | Ejecuta el comando de pruebas dos o tres veces | Pasaron todas las veces |
| 8 | Reversión | Busca en el README cómo volver atrás | La seguiste y viste la versión anterior funcionando |
| 9 | Telemetría | Busca registros, métricas, alertas o runbook | Viste un registro o una alerta funcionar |

**Así se ve una fila bien llena:**

| # | Punto | … | Comprobado | Solo leído | Fuera de alcance | Falta | Evidencia |
|---|---|---|---|---|---|---|---|
| 5 | Configuración | … | | | | ✘ | No hay `.env.ejemplo`; el README no dice qué variables lleva el `.env`. Compose falla con `env file .env not found` (paso 2 de la sección 1) |

- [ ] Los nueve puntos tienen **una** casilla y su evidencia.

**Paso 3 · Una afirmación hasta su prueba (10 minutos)**

1. Pídele a tu pareja su afirmación de confiabilidad (la que trajo escrita) y cópiala tal cual en la sección 3 del acta.
2. Pregúntale **solo** dónde está la prueba (un comando o un archivo). Lo demás lo buscas tú.
3. Haz las mismas cuatro preguntas del ejercicio 3: ¿hay prueba?, ¿versión, entrada y salida?, ¿misma configuración?, ¿qué veredicto?
4. Si puedes, **ejecuta** la prueba en tu entrada limpia. Si no puedes (necesita la nube), revisa la salida guardada y anótalo.
5. Escribe el veredicto con una frase de por qué.

- [ ] La sección 3 está llena, con veredicto.

**Paso 4 · Hallazgos y devolución (5 minutos)**

1. **Haz la lista.** Cada ✘ de la sección 2 y cada «sí, tuve que preguntar» de la sección 1 es un posible hallazgo. Escríbelos en la tabla de la sección 4 con su tipo y cómo lo comprobaste.
2. **Ordénalos.** Primero los de **validación, acceso, reversión o documentación**; las funciones que faltan, al final.
3. **Marca uno como crítico:** el que más le impediría a otra persona usar o confiar en el proyecto. Escríbelo debajo de la tabla.
4. **Llena la sección 5:** la lista de lo que pudiste comprobar **sin ayuda**.
5. **Entrega el acta.** Pásale el archivo a tu pareja por el chat. Ella lo sube a su repositorio como `docs/auditoria-clase-09.md`.

**Así se ve un hallazgo bien escrito:**

| # | Hallazgo | Tipo | Gravedad | Cómo lo comprobé |
|---|---|---|---|---|
| 1 | El README no dice cómo crear el `.env`, y sin él Compose no arranca | Documentación | Crítico | Paso 2 de la sección 1: `env file .env not found` |

   Fíjate que dice **qué** pasó, **dónde** y **cómo** lo viste. «El README está mal» no ayuda a corregir nada.

- [ ] El acta tiene un hallazgo crítico y la recibió tu pareja.

**Para entender · la mentoría de hoy.** Los problemas que más aparecen y qué hacer con cada uno:

| Encuentras | Qué sugerir |
|---|---|
| Rutas personales (`/Users/...`, `C:\Users\...`) | Rutas relativas a la carpeta del repositorio, o decir desde qué carpeta se escribe cada comando |
| Falta el `.env`, una imagen o un dato | Un `.env.ejemplo` y el paso que lo copia; si no se puede reconstruir algo, decir qué **sí** se reconstruye |
| La reversión omite los datos o la configuración | Volver a su prueba y **delimitar el alcance**: «revierte el código; los datos no» |
| El README describe algo que no se probó | Que la documentación diga solo el comportamiento comprobado, y lo demás como pendiente o limitación |
| No puedes ejecutar (nube, claves) | Revisar las salidas guardadas o los registros con fecha, y escribir en el acta que el alcance fue ese |

**Piensa como arquitecto.** Tu pareja te dice: «eso funciona, solo que hay que hacer un paso que no escribí». ¿Lo marcas como comprobado? ¿Por qué el acta distingue lo que pudiste comprobar **sin ayuda**?

> **Sin Docker:** haz los pasos 0, 1, 3 y 4 leyendo en GitHub, y marca todo en **solo leído** o **fuera de alcance**. Es una auditoría válida si el acta lo dice.

## Ejercicio 5 · Corrección crítica

*Primero el caso con el profesor (8 minutos), después en tu proyecto (12 minutos).*

**Qué vas a aprender:** que repetir una prueba encuentra defectos, que la corrección se comprueba repitiendo la misma prueba, y a decidir qué propuestas de última hora aceptar.

**Paso 1 · El caso: una prueba que pasa a veces**

Al preparar esta clase, el ensayo encontró algo: la prueba M5 («el pedido creado se puede consultar») a veces fallaba. El Dockerfile de Mercado Raíces arranca **dos procesos** de gunicorn y cada uno guarda sus pedidos en su propia memoria: si el pedido se crea en uno y la consulta cae en el otro, responde 404.

Estás en tu `clases/clase-09` (no la copia limpia). Ahí está el `.env` que creaste en el alistamiento.

```bash
cd caso-mercado
docker compose -f compose.yaml -f fallas/dos-procesos.yaml up -d --wait
bash repetir.sh 10
```

El segundo `-f` agrega un archivo que cambia **solo** una cosa: arranca dos procesos en vez de uno. `repetir.sh 10` corre las cinco pruebas diez veces y cuenta cuántas vueltas pasan completas.

```text
  vuelta  1: 5 de 5
  vuelta  2: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  vuelta  3: 5 de 5
  vuelta  4: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  vuelta  5: falla → M5 · el pedido creado se puede consultar: esperaba 200 y llegó 404
  vuelta  6: 5 de 5
  ...
Resultado: 7 de 10 vueltas pasan completas.
```

La corrección está en `compose.yaml` (`--workers 1`, con un comentario que explica por qué). Repite la **misma** prueba:

```bash
docker compose up -d --wait
bash repetir.sh 10
```

```text
Resultado: 10 de 10 vueltas pasan completas.
```

- [ ] Viste fallar M5 con dos procesos (tu número puede ser distinto de 7: es al azar).
- [ ] Con un proceso, 10 de 10.

**Si no sale así.** Si con dos procesos sale 10 de 10, es suerte: repite con `bash repetir.sh 20`. Para comprobar qué configuración corre: `docker compose -f compose.yaml -f fallas/dos-procesos.yaml config | grep workers` debe mostrar `--workers 2`.

- Al terminar: `docker compose down` y `cd ..` para volver a `clases/clase-09`.

**Para entender.** Fíjate en tres cosas. La prueba no estaba mal: **encontró** el defecto; borrarla habría escondido el problema. La corrección no agrega nada nuevo: quita una causa. Y el efecto se comprueba con la misma prueba de antes, no con una nueva. Ojo: un solo proceso arregla la consulta, pero los pedidos siguen en memoria. Eso se declara como limitación (ejercicio 6).

> **Sin Docker:** lee `08-repetir-prueba.txt`.

**Paso 2 · La propuesta de la IA**

Abre `ejercicios/ia/propuesta-de-la-ia.md`: un asistente propuso seis «mejoras de última hora» para la defensa. Para cada una:

1. Pregúntate: **¿quita la causa de un defecto que ya encontramos, o agrega algo nuevo?**
2. Pregúntate: **¿puedo comprobar su efecto hoy con una prueba que ya tengo?**
3. Decide: **aceptar** (corrige un defecto y se comprueba hoy), **ajustar** (la idea sirve pero hay que achicarla) o **rechazar** (agrega algo grande o no se puede comprobar antes del miércoles).
4. Escribe en una línea cómo comprobarías su efecto.

| # | Propuesta (en pocas palabras) | ¿Corrige o agrega? | ¿Se comprueba hoy? | Decisión | Cómo comprobaría su efecto |
|---|---|---|---|---|---|
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |

**Paso 3 · Tu corrección crítica**

Ahora en tu proyecto, con el acta que te dio tu pareja.

1. **Lee el hallazgo crítico** de tu acta (debajo de la tabla de la sección 4).
2. **Reprodúcelo tú.** Haz lo mismo que hizo tu revisor (el comando de «Cómo lo comprobé») y confirma que ves el mismo problema. Si no lo ves, pregúntale qué hizo exactamente: puede que en tu computador funcione por algo que no está en Git.
3. **Decide si cabe hoy.** Tienes unos 10 minutos. Correcciones que caben: agregar un paso al README, crear `.env.ejemplo`, quitar una ruta personal, fijar la versión de una imagen, escribir una limitación. Si no cabe (por ejemplo, cambiar cómo se guardan los datos), ve al punto 6.
4. **Corrige** quitando la causa, sin agregar funciones nuevas.
5. **Repite la misma prueba** que mostró el problema. Si era un paso del README, repite la entrada limpia de tu propio repositorio después de subir el cambio:

```bash
git add -A
git commit -m "Corrige: <el hallazgo en pocas palabras>"
git push
```

   Y luego, en la carpeta `clases/clase-09` del curso:

```bash
bash scripts/entrada-limpia.sh https://github.com/TU-USUARIO/TU-REPOSITORIO
```

6. **Escribe el resultado** en la sección 6 del acta: qué cambiaste, qué prueba repetiste y qué salió. Si no cupo, escribe el alcance: qué sí funciona y qué queda como limitación.
7. Si usaste una herramienta de IA para la corrección, anota en tu portafolio (parte 7) qué sugerencia incorporaste y cómo comprobaste su efecto.

- [ ] Repetiste la prueba que mostró el problema y anotaste el resultado.

**Piensa como arquitecto.** Un compañero te dice: «la prueba falla 1 de cada 20 veces, eso es casi nada». ¿Para Mercado Raíces es casi nada? ¿Qué le dirías a la tienda cuyo pedido «desapareció»?

## Ejercicio 6 · Ensayo de defensa

*Grupos de tres · 30 minutos (10 por persona).*

**Qué vas a aprender:** a contar tu proyecto en cinco minutos con evidencia, y a responder una pregunta técnica y una de uso mostrando, no prometiendo.

**Paso 1 · Mira el ejemplo (antes de empezar).** Abre `ejemplos/portafolio-mercado-raices.md`. Fíjate en cómo cuenta la falla y su recuperación, y en que la limitación la dice el propio equipo con su evidencia:

```text
$ curl -s localhost:9000/pedidos/48866b18      (antes del reinicio: 200)
$ docker compose restart mercado
$ curl -s localhost:9000/pedidos/48866b18
{"error":"Pedido no encontrado"}
$ curl -s -o /dev/null -w '%{http_code}\n' localhost:9000/salud
200
```

> **Sin Docker:** esa salida es `06-reinicio-pierde-pedidos.txt`.

**Paso 2 · Ensaya.** Abre `plantillas/ensayo-de-defensa.md`. Rotan los papeles hasta que las tres personas defiendan:

| Papel | Qué hace |
|---|---|
| **Autor** | Defiende su proyecto en 5 minutos y responde mostrando |
| **Revisor** | Escucha y hace **una pregunta técnica y una de uso** (hay ejemplos en la pauta) |
| **Observador** | Cuida el tiempo y llena la tabla de la pauta |

Cada turno dura 10 minutos:

1. **Minutos 0 a 5 · Defensa.** El autor recorre las cinco partes: **necesidad, flujo, falla y recuperación, una limitación y una decisión sobre recursos**. El observador avisa en el minuto 4.
2. **Minutos 5 a 8 · Preguntas.** El revisor hace sus dos preguntas. El autor responde **mostrando** un archivo, una salida o un comando.
3. **Minutos 8 a 10 · Devolución.** El observador lee la tabla: una cosa que mantener, una que cambiar y qué pudo comprobar el revisor sin ayuda.
4. **Rotan:** el autor pasa a revisor, el revisor a observador y el observador a autor.

**Paso 3 · Mejora una cosa.** Con la devolución del observador, cambia **una** cosa de tu defensa o de tu README, y si tocaste el proyecto, repite la prueba afectada.

**Para entender.** El miércoles las preguntas van a ser sobre un **cambio defectuoso**, la **reversión** y la **observación**. Si hoy te preguntan «¿cómo vuelves atrás?» y la respuesta es «no lo he probado», esa es tu limitación: dila tú primero, con lo que sí probaste.

## Ejercicio 7 · Portafolio y plan para el miércoles

*Individual o en equipo · 10 minutos.*

**Qué vas a aprender:** a identificar la versión exacta que vas a defender y a cerrar con un plan realista.

**Paso 1 · Marca tu versión candidata**

Es la que incluye la corrección de hoy.

*1.1 · Revisa que no quede nada por guardar.*

Estás en la carpeta de **tu** proyecto (no la del curso).

```bash
git status
```

Debes ver: `nothing to commit, working tree clean`, o la lista de archivos que cambiaste hoy.

- **Si ves archivos que no quieres subir** (un `.env`, una carpeta `entrada-limpia/`): no los agregues. Agrégalos a `.gitignore`.

*1.2 · Guarda, marca y sube.*

```bash
git add -A
git commit -m "Versión candidata para la defensa"
git tag -a v1.0.0-candidata -m "Versión para la defensa"
git push --follow-tags
```

Guarda los cambios, pone el nombre `v1.0.0-candidata` en ese commit y sube los dos a GitHub.

- **Si `git commit` dice `nothing to commit`:** no pasa nada, ya estaba guardado. Sigue con el `git tag`.
- **Si `git tag` dice `already exists`:** ya la habías creado en otro commit. Usa otro nombre, como `v1.0.0-candidata.2`.

*1.3 · Comprueba que quedó donde crees.*

```bash
git show v1.0.0-candidata --no-patch --format='%h · %ad · %s'
```

Debes ver: el commit de tu corrección de hoy.

- [ ] En GitHub, en la página de tu repositorio, *Tags* muestra `v1.0.0-candidata`.

*1.4 · Anota la imagen*, si tu proyecto construye una:

```bash
docker image inspect NOMBRE:ETIQUETA --format 'imagen {{slice .Id 7 19}} · creada {{slice .Created 0 16}}'
```

En el caso de la clase se ve así (`09-version-candidata.txt`):

```text
$ git log -1 --format='commit %h · %ad · %s'
commit 720ea60 · 2026-12-13 15:04 · Clase 9: laboratorio de auditoría
$ docker image inspect mercado-raices:0.4.0 --format 'imagen {{slice .Id 7 19}} · creada {{slice .Created 0 16}}'
imagen 1504d714f585 · creada 2026-12-13T15:05
```

**Paso 2 · Llena tu portafolio**

1. Copia la plantilla en tu proyecto, desde la carpeta de tu proyecto (cambia la ruta si tu carpeta del curso está en otro lugar):

```bash
mkdir -p docs
cp ../estudia-nube/clases/clase-09/plantillas/portafolio.md docs/portafolio.md
```

2. Llena el encabezado con la versión del paso 1 (etiqueta, commit e imagen).
3. Llena las partes 1 a 5 con frases cortas. Ese es el guion de tus 5 minutos. Mira el ejemplo en `ejemplos/portafolio-mercado-raices.md`.
4. Llena la parte 6: una fila por cada afirmación que vas a decir el miércoles, con su evidencia, versión y fecha.
5. Llena la parte 8 con lo del ejercicio 5.
6. Lo más importante hoy es la parte 9:
   - **Pendiente final viable:** uno solo y pequeño. No agregues entregas extensas.
   - **Plan B técnico:** si el miércoles algo no arranca en vivo, ¿qué muestras? (salidas guardadas, un video corto, capturas con fecha). Tiene que conservar **tu** evidencia, aunque trabajes en equipo.
   - **Quién muestra qué:** en equipos, cada persona explica una parte y recibe preguntas.
7. Guarda y sube:

```bash
git add docs/portafolio.md docs/auditoria-clase-09.md
git commit -m "Portafolio y acta de auditoría"
git push
```

   La etiqueta del paso 1 no incluye este último commit, y está bien: el portafolio es documentación, no cambia lo que vas a defender. Si cambias código después, vuelve a marcar la versión (paso 1.2 con otro nombre).

- [ ] `docs/portafolio.md` y `docs/auditoria-clase-09.md` se ven en GitHub.

## Ejercicio 8 · Exit ticket y preparación para la Clase 10

*Individual · 5 minutos.*

Responde en el chat o en el formulario:

1. La versión que vas a defender (etiqueta o commit): ______________________
2. La corrección crítica que incorporaste hoy y la prueba que repetiste: ______________________
3. Una cosa que tu revisor **no** pudo comprobar sin ayuda: ______________________
4. Tu plan B si algo no arranca el miércoles: ______________________

**Antes de la Clase 10 (miércoles):**

- [ ] `docs/auditoria-clase-09.md` (el acta que te dio tu revisor) está en tu repositorio.
- [ ] `docs/portafolio.md` lleno, con evidencias que dicen versión y fecha.
- [ ] La versión candidata marcada con una etiqueta y subida a GitHub.
- [ ] Ensayaste la defensa una vez más, con reloj: 5 minutos.
- [ ] Tu plan B está listo y lo probaste (abre las salidas guardadas o el video desde otro computador).
- [ ] Opcional: Platzi M6, para consolidar tu runbook.

## Comandos, problemas frecuentes y retos

### Problemas frecuentes

| Síntoma | Causa probable | Qué hacer |
| --- | --- | --- |
| `env file ... .env not found` | No copiaste el `.env` en esa carpeta | `cp .env.ejemplo .env` (en la copia limpia también) |
| `port is already allocated` | Otro laboratorio usa el 9000 | `docker ps` y apágalo, o cambia `PUERTO_PUBLICO` en `.env` |
| `entrada-limpia.sh` dice `Repository not found` | El repositorio es privado o la dirección está mal | Pídele a tu pareja que lo haga público por hoy, o que te agregue como colaborador; si no se puede, declara el alcance |
| `auditar.sh` marca ✘ en algo que sí existe | Busca nombres comunes; tu proyecto usa otros | Revísalo a mano y anota en el acta por qué es ✔ |
| `repetir.sh` da 10 de 10 con `dos-procesos.yaml` | Mala suerte (o buena): es al azar | Repite con `bash repetir.sh 20` |
| El proyecto de tu pareja necesita su cuenta de nube | El acceso no se comparte | Revisa sus salidas o registros con fecha y escribe ese alcance |

### Retos (si terminas antes)

1. **Haz fallar la versión B.** Busca un computador o una configuración donde el README B no funcione (otro puerto ocupado, Windows sin Git Bash, otra versión de Docker). Agrega la fila a su tabla de «Si algo falla».
2. **Agrega una prueba de reversión al caso.** Construye una imagen `mercado-raices:0.5.0` con un cambio (por ejemplo, otro pedido mínimo en el código), despliégala, vuelve a `0.4.0` y escribe qué se revirtió y qué no.
3. **Un punto más para `auditar.sh`.** Agrega una revisión que te habría servido hoy en tu proyecto. Pruébala con las dos versiones del README.

### Respuestas de «Reproducibilidad en 10 minutos»

1. En tu computador existe un `.env` que creaste hace tiempo y que Git ignora. En la copia de tu compañero no llegó. Falta un `.env.ejemplo` y el paso `cp .env.ejemplo .env` en el README.
2. Qué **versión** se desplegó y a cuál se volvió, con qué **configuración y datos** (¿la versión nueva cambió la base de datos?) y qué **salida** mostró que funcionó (y cuánto tardó, si lo afirman).
3. No se sabe hasta encontrar la causa, pero **no** está bien: con el mismo código, 3 de cada 10 veces algo falla. Mira qué prueba falla y por qué, corrige la causa y repite la misma prueba.
4. No. Revisas lo que sí puedes: el README, el código, las salidas guardadas o los registros con fecha. Y escribes el alcance: «sin acceso a la cuenta; revisé los registros del día X». Eso también es evidencia.

**Más a fondo.** Reproducibilidad, versiones, pruebas intermitentes, auditoría y cómo se llama cada cosa en AWS, Azure y Google Cloud: `docs/guia-reproducibilidad.md`.

> Material de apoyo generado con asistencia de IA y revisado por el profesor del curso.
