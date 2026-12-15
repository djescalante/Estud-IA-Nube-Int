# Reproducibilidad y auditoría, sin miedo

Guía temática de apoyo a la Clase 9. Explica con más calma y más ejemplos lo que se usa en clase (entrada limpia, versión, entrada y salida, pruebas intermitentes, auditoría, versión candidata y defensa con evidencia), y cómo se llama cada cosa en AWS, Azure y Google Cloud. No necesitas haberla leído para la clase; sirve para repasar, para profundizar, para los retos y para preparar la defensa de la Clase 10.

## 1 · ¿Por qué importa que otra persona lo pueda arrancar?

Un sistema en la nube casi nunca lo opera solo quien lo escribió. Lo recibe otro equipo, lo despliega un pipeline, lo revisa un auditor, lo arregla a las 3 a. m. quien está de turno. Todas esas personas tienen algo en común: **no tienen tu computador**.

Por eso la pregunta de arquitectura no es «¿funciona?», sino:

1. **¿Funciona en un lugar que no es el mío?** (reproducibilidad)
2. **¿Puedo mostrar por qué creo que funciona?** (evidencia)
3. **¿Otra persona llegaría a la misma conclusión revisándolo sola?** (auditoría)

Si la respuesta a la primera es no, todo lo demás vale poco: una prueba que solo corre en tu computador prueba algo sobre tu computador.

**Un ejemplo cotidiano.** Una receta de arepas dice «agrega la masa como siempre». Funciona para quien la escribió, porque sabe cuánta agua, cuánta sal y qué marca de harina usa. Para otra persona es una adivinanza. Un README que dice «configura el entorno» es la misma receta.

## 2 · Reproducible y entrada limpia

**Reproducible** significa que otra persona, siguiendo los mismos pasos, obtiene el mismo resultado. No «uno parecido»: el mismo, o uno cuya diferencia se pueda explicar.

**Entrada limpia** es la forma de comprobarlo: una carpeta nueva donde solo llega **lo que está en Git**. En clase la hace `scripts/entrada-limpia.sh`, que clona el repositorio en `entrada-limpia/`, dice qué commit descargó y avisa qué archivos pide el proyecto que no llegaron.

### Lo que tu computador tiene y el repositorio no

| Lo que tienes | Por qué no llega | Cómo se nota en la entrada limpia | Qué escribir en el README |
| --- | --- | --- | --- |
| Un `.env` | `.gitignore` lo excluye (bien hecho: puede tener secretos) | `env file .env not found` | Un `.env.ejemplo` y el paso `cp .env.ejemplo .env` |
| Una imagen construida a mano | Las imágenes no viven en Git | `pull access denied` o `image not found` | `docker compose build`, o de qué registro se descarga y con qué etiqueta |
| Una variable exportada en tu terminal (`export CLAVE=...`) | Vive en tu sesión, no en ningún archivo | El programa arranca con un valor por defecto distinto, o falla | Ponerla en `.env.ejemplo` o en el Compose |
| Datos cargados a mano en la base | La base está en un volumen de tu Docker | El catálogo sale vacío | Un script de datos iniciales o una migración |
| Una ruta personal (`/Users/laura/...`, `C:\Users\...`) | Solo existe en tu disco | `No such file or directory` | Rutas relativas al repositorio y desde qué carpeta se escribe cada comando |
| Una herramienta instalada (Terraform 1.9, Node 20) | Se instala aparte | `command not found`, o errores raros por otra versión | La lista de requisitos **con versión** |
| Una sesión iniciada (`aws configure`, `gh auth login`) | Es tuya y no se comparte | `Unable to locate credentials` | Decir qué acceso se necesita y qué se puede revisar sin él |

Tenerlos no es un error. El error es que **no estén escritos**.

### Fijar versiones

Un proyecto es más reproducible cuantas menos cosas cambien solas:

- **Imagen base con versión**: `python:3.12-slim`, no `python:latest`. `latest` es «la que haya hoy», y mañana es otra.
- **Dependencias con versión**: `flask==3.0.3` en `requirements.txt`, o un archivo de bloqueo (`package-lock.json`, `poetry.lock`).
- **Tu imagen con versión**: `mercado-raices:0.4.0`, no `mercado-raices:latest`.
- **Herramientas con versión** en el README: «Docker 24 o superior», «Terraform 1.9».

Fijar no significa no actualizar nunca. Significa que actualizar es una **decisión** que se nota en un commit, no algo que pasa solo un martes.

## 3 · El README como receta

Un README útil se puede seguir **al pie de la letra** sin preguntarle nada al autor. Responde, en este orden:

1. **Qué es** (una línea) y **qué versión describe**.
2. **Qué necesito instalar**, con versión.
3. **Qué comandos escribo**, copiables, y **desde qué carpeta**.
4. **Qué debo ver** si salió bien: la salida esperada, no «debería funcionar».
5. **Qué hago si algo falla**: una tabla de síntoma, causa y qué hacer.
6. **Qué está comprobado y qué no**: las limitaciones dichas por el propio equipo.
7. **Cómo vuelvo atrás**: la reversión, y qué cubre (código, configuración, datos).

### Las fallas más comunes

| Falla | Ejemplo | Por qué falla | Mejor |
| --- | --- | --- | --- |
| Ruta personal | `cd /Users/laura/Documents/nube/mercado` | No existe en otro computador | `cd clases/clase-09/caso-mercado` (desde la raíz del repositorio) |
| Paso que «todo el mundo sabe» | (no dice que hay que crear el `.env`) | Quien lo sigue no sabe lo que tú sabes | `cp .env.ejemplo .env` como paso numerado |
| Evidencia que no se repite | «Las pruebas pasan (ver captura)» | Una captura no se puede volver a correr ni dice versión | `bash verificar.sh` y la salida esperada |
| Afirmación sin alcance | «Lista para producción, confiable» | No dice qué se probó ni cómo | «Las cinco pruebas de aceptación pasan con la versión 0.4.0; los pedidos se pierden al reiniciar» |
| Salida esperada vieja | El README muestra 4 pruebas; hoy hay 5 | Quien lo sigue cree que algo salió mal | Actualizar la salida cuando cambien las pruebas |

**El README A y el README B de la clase.** Tienen el **mismo código** detrás. El A se detiene en el segundo paso; el B llega a «5 de 5». La diferencia no es la calidad del programa, es la calidad de la receta. Y el B es más confiable precisamente porque admite lo que **no** está comprobado.

## 4 · Versión, entrada y salida

![De la afirmación a la prueba](../clases/clase-09/img/afirmacion-prueba.png)

Toda prueba responde tres preguntas. Si falta una, la prueba dice menos de lo que parece.

| Pregunta | Qué es | Cómo se obtiene | Ejemplo en clase |
| --- | --- | --- | --- |
| **¿Qué versión?** | El código y la imagen exactos que corrieron | `git log -1 --format='%h %ad %s'`, `git describe --tags`, `docker image inspect` | `720ea60`, imagen `1504d714f585` |
| **¿Con qué entrada?** | La configuración y los datos que recibió | `docker compose exec mercado printenv`, el `.env`, los datos de prueba | `PEDIDO_MINIMO=20000` |
| **¿Qué salida?** | Lo que devolvió, tal como salió, con fecha | La salida de la terminal guardada en un archivo | `422 «Pedido mínimo: 20000 pesos»` |

### Pregúntale al sistema, no al README

En la clase, el profesor cambia solo el `.env` (`PEDIDO_MINIMO=0`) y la prueba M3 pasa de 422 a 201. Mismo commit, misma imagen, otro resultado. La lección: el README dice cómo **debería** estar configurado; lo que **está** corriendo se pregunta al sistema.

```bash
docker compose exec -T mercado printenv PEDIDO_MINIMO     # la configuración real
curl -s localhost:9000/salud                               # muchas API dicen su versión aquí
docker compose ps                                          # qué imagen y etiqueta están arriba
```

### Etiqueta y digest de una imagen

Una **etiqueta** (`mercado-raices:0.4.0`) es un nombre, y un nombre se puede mover: alguien puede construir otra imagen y ponerle la misma etiqueta. El **digest** (`sha256:1504d714f585...`) es la huella del contenido: si cambia un byte, cambia el digest.

```bash
docker image inspect mercado-raices:0.4.0 --format '{{.Id}}'
```

Para la evidencia de un proyecto pequeño basta con la etiqueta y la fecha de creación. Para producción, los equipos despliegan **por digest** (`imagen@sha256:...`) o configuran el registro para que las etiquetas no se puedan sobrescribir.

### Guardar la salida

Una evidencia buena se puede guardar y releer sin correr nada:

```bash
{ date -u; git log -1 --format='%h %s'; bash verificar.sh; } 2>&1 | tee docs/evidencias/verificar-$(date +%F).txt
```

Eso deja en un archivo la fecha, la versión y la salida. Es exactamente lo que son las **salidas guardadas** de `ejercicios/salidas/`.

## 5 · Pruebas intermitentes

Una **prueba intermitente** (en inglés, *flaky test*) a veces pasa y a veces no, con el mismo código y la misma configuración. Es tentador ignorarla («pasó la segunda vez»), pero casi siempre está mostrando un defecto real que aparece solo en ciertas condiciones.

### Causas comunes

| Causa | Qué pasa | Ejemplo |
| --- | --- | --- |
| **Estado en memoria con varios procesos** | Cada proceso tiene su propia memoria; la petición cae a veces en uno y a veces en otro | Mercado Raíces con dos procesos de gunicorn: el pedido se crea en uno y la consulta cae en el otro (404) |
| **Varias copias detrás de un balanceador** | Lo mismo, pero entre contenedores o máquinas | Una sesión guardada en la copia 1 no existe en la copia 2 |
| **Orden o tiempo** | La prueba asume que algo ya terminó | Consultar un pedido antes de que se guarde en la base |
| **Datos compartidos entre pruebas** | Una prueba deja datos que cambian el resultado de otra | La prueba de «catálogo vacío» falla si otra cargó productos |
| **Dependencias externas** | Un servicio de terceros a veces tarda o falla | Una API de pagos de prueba |
| **Recursos** | El computador está ocupado y algo supera su tiempo límite | Un `healthcheck` que espera 2 segundos en un portátil lento |

### Qué hacer

1. **Repetir.** Diez vueltas cuestan poco. En clase: `bash repetir.sh 10`. Si 10 de 10 no te convence, 20 o 50.
2. **Mirar qué prueba falla y con qué mensaje.** No «falló algo»: «M5, esperaba 200 y llegó 404».
3. **Formular una hipótesis y comprobarla.** «Hay dos procesos con memoria separada» → arrancar con uno solo → si desaparece la falla, la hipótesis se sostiene.
4. **Quitar la causa, no la prueba.** Borrar o saltar la prueba esconde el defecto. Reintentarla automáticamente hasta que pase, también.
5. **Repetir la misma prueba** después de corregir. La misma, no una nueva y más fácil.
6. **Declarar lo que queda.** Un solo proceso arregla la consulta, pero los pedidos siguen en memoria y se pierden al reiniciar. Eso es una limitación y se escribe.

**¿Qué tanto es «casi nunca»?** Una falla de 1 en 20 suena poco. Con 200 pedidos al día, son unas 10 tiendas al día a las que se les «pierde» el pedido. Las tasas pequeñas multiplicadas por mucho tráfico son personas reales.

**En la nube esto es la norma, no la excepción.** Cuando escalas a varias copias (ECS, Azure Container Apps, Cloud Run, Kubernetes), cualquier estado guardado en la memoria de un proceso se vuelve intermitente. La solución de arquitectura es sacar el estado del proceso: una base de datos, una caché compartida (Redis) o un almacenamiento de objetos. Es la idea de los procesos **sin estado** (*stateless*) del método de las doce factorías.

## 6 · Auditoría y alcance

Una **auditoría** es revisar un sistema contra una **lista acordada** y dejar **evidencia de lo revisado**. No es buscar culpables ni opinar sobre el estilo: es responder, punto por punto, qué está y qué no, y cómo lo sabes.

### Las cuatro casillas

En cada punto de `lista-de-chequeo.md` se marca **una sola** casilla:

![Las cuatro casillas](../clases/clase-09/img/cuatro-casillas.png)

| Casilla | Cuándo | Ejemplo de evidencia |
| --- | --- | --- |
| **Comprobado** | Lo hiciste funcionar (o lo viste fallar) tú, siguiendo el README | «`bash verificar.sh` → 5 de 5, commit 720ea60, 13 dic 15:10» |
| **Solo leído** | El archivo existe y dice lo correcto, pero no lo ejecutaste | «`Dockerfile` línea 1: `FROM python:3.12-slim`» |
| **Fuera de alcance** | Necesita un acceso que no tienes, o el proyecto declaró que no lo cubre | «Usa la cuenta de AWS del autor; revisé `docs/evidencias/despliegue-08dic.txt`» |
| **Falta** | No está, o lo seguiste y no funcionó | «El README no dice cómo crear el `.env`; Compose se detiene» |

La diferencia entre **comprobado** y **solo leído** es la más importante. Una herramienta como `auditar.sh` te ayuda a encontrar archivos, pero un ✔ suyo solo dice «está escrito». «Hay un Dockerfile» no prueba que la imagen se construya.

### El alcance se declara antes

El **alcance** es lo que la revisión cubre y lo que no, dicho **de antemano**. Se acuerda con el autor antes de empezar y se escribe arriba del acta:

> Alcance: se revisa el arranque local con Docker Compose y las pruebas de `verificar.sh`. El despliegue en AWS queda fuera porque usa la cuenta del autor; en su lugar se revisan las salidas guardadas del 8 de diciembre.

Un alcance pequeño y honesto vale más que uno grande que nadie revisó. Y una limitación dicha por el equipo es una decisión; descubierta por otro, es un problema.

### Del hallazgo a la devolución

Un buen hallazgo tiene cuatro partes:

1. **Qué viste**, tal como salió: el comando y la primera línea del error.
2. **Dónde**: el archivo, la línea, el paso del README.
3. **Por qué importa**: qué le impide a otra persona usar o confiar en el proyecto.
4. **Qué sugieres**, en una línea.

Se ordenan primero los de **validación, acceso, reversión o documentación**, y al final las funciones que faltan. Uno se marca como **crítico**: el que más le impediría a otra persona usar o confiar en el proyecto.

El tono importa. «No pude crear el `.env` porque el README no dice cómo; sugiero agregar el paso 2» ayuda. «El README está mal» no.

## 7 · Versión candidata

La **versión candidata** es la versión exacta que vas a defender (o a desplegar): un commit marcado con una **etiqueta**, y la imagen construida desde ese commit. Sirve para que todos hablen de lo mismo: tú, tu revisor y quien te evalúa.

### Etiquetas anotadas en Git

```bash
git tag -a v1.0.0-candidata -m "Versión para la defensa"   # crea la etiqueta en el commit actual
git show v1.0.0-candidata --stat                             # comprueba qué commit marcó
git push --follow-tags                                       # la sube junto con los commits
```

Una etiqueta **anotada** (`-a`) guarda quién la creó, cuándo y un mensaje; una ligera (sin `-a`) es solo un nombre. Para marcar versiones se usan las anotadas.

### El nombre

Los nombres siguen el **versionado semántico** (`MAYOR.MENOR.PARCHE`):

- **MAYOR** cambia cuando rompes algo para quien usa el sistema.
- **MENOR** cambia cuando agregas algo sin romper.
- **PARCHE** cambia cuando corriges sin agregar.
- Lo que va después de un guion (`-candidata`, `-rc.1`, `-beta`) marca una **preversión**: todavía no es la definitiva.

Por eso `v1.0.0-candidata` se lee «la que pretende ser la 1.0.0». Si el miércoles la defiendes sin cambios, puedes marcarla también como `v1.0.0`.

### Lo que no hay que hacer el día anterior

Una versión candidata está **congelada**: solo entran correcciones de defectos, cada una comprobada con su prueba. Las «mejoras de última hora» (cambiar de base de datos, agregar autenticación, reescribir el README entero) son la forma más común de llegar a una defensa con algo que no arranca. En el ejercicio de la IA de la clase, por eso se rechazan cuatro de las seis propuestas.

## 8 · Defender con evidencia

Una defensa no es una lista de herramientas. «Usamos Docker, GitHub Actions, Terraform y Prometheus» no le dice nada a nadie. Una defensa cuenta qué hace el sistema y **muestra** por qué crees que funciona.

### Las cinco partes

| Parte | Tiempo | Qué responde | Cómo se muestra |
| --- | --- | --- | --- |
| **Necesidad** | 30 s | ¿Para quién es y qué problema resuelve? | Una frase con una persona real del caso |
| **Flujo** | 1 min | ¿Qué pasa cuando alguien lo usa? | Un diagrama o una petición en vivo |
| **Falla y recuperación** | 1 min 30 s | ¿Qué pasa cuando algo se rompe, y cómo vuelve? | Una salida guardada o en vivo, con versión y fecha |
| **Una limitación** | 30 s | ¿Qué no hace o no está comprobado? | Dicha por ti, con su prueba |
| **Una decisión sobre recursos** | 30 s | ¿Qué elegiste y qué te costó? | Una comparación: costo, tiempo, complejidad |

### Responder mostrando

Ante cada pregunta, la mejor respuesta es un archivo, una salida o un comando: «aquí está», no «sí, eso funciona». Las preguntas de la Clase 10 van a ser sobre un **cambio defectuoso**, la **reversión** y la **observación**. Si no probaste la reversión, esa es tu limitación: dila tú primero, con lo que sí probaste.

### El plan B

Si algo no arranca en vivo, necesitas algo que muestre **tu** evidencia: las salidas guardadas con fecha, un video corto o capturas. Pruébalo antes desde otro computador. En equipos, cada persona debe poder mostrar su parte.

## 9 · Lo mismo en cada nube

| Concepto | Laboratorio | AWS | Azure | Google Cloud |
| --- | --- | --- | --- | --- |
| Entorno de trabajo reproducible | Entrada limpia, Codespaces | CloudShell | Azure Cloud Shell | Cloud Shell |
| Guardar imágenes con versión | `mercado-raices:0.4.0` local | Amazon ECR | Azure Container Registry | Artifact Registry |
| Que una etiqueta no se pueda sobrescribir | (disciplina) | Inmutabilidad de etiquetas en ECR | Bloquear la imagen en ACR | Etiquetas inmutables en Artifact Registry |
| Infraestructura escrita | Compose, Terraform | CloudFormation o Terraform | Bicep o Terraform | Infrastructure Manager o Terraform |
| Detectar que lo desplegado ya no es lo escrito | `printenv`, `terraform plan` | Detección de desviaciones de CloudFormation, AWS Config | Azure Policy, `what-if` de Bicep | Cloud Asset Inventory, `terraform plan` |
| Configuración y secretos fuera del código | `.env` (no se sube) | Systems Manager Parameter Store, Secrets Manager | App Configuration, Key Vault | Secret Manager, variables del servicio |
| Quién cambió qué y cuándo | `git log` | CloudTrail | Registro de actividad | Cloud Audit Logs |
| Volver a la versión anterior | Otra etiqueta de imagen | Reversión de despliegues en ECS | Intercambio de ranuras en App Service | Revisiones y tráfico en Cloud Run |
| Revisar la arquitectura contra una lista | `lista-de-chequeo.md` | AWS Well-Architected Tool | Revisión de Azure Well-Architected | Google Cloud Architecture Framework |

La idea es la misma en las tres: escribir lo que se despliega, marcar la versión, sacar la configuración del código, registrar quién cambió qué, y revisar contra una lista acordada.

## 10 · Preguntas para comprobar

1. Tu README dice `docker compose up` y tu compañero recibe `env file .env not found`. En tu computador funciona. ¿Qué pasó y qué agregas al repositorio?
2. Una evidencia dice «M3 pasa: el pedido pequeño se rechaza», pero no dice con qué `.env` corrió. ¿Qué casilla marcas en la auditoría y por qué?
3. `repetir.sh 10` da 10 de 10. ¿Ya puedes afirmar que no hay pruebas intermitentes?
4. ¿Por qué `mercado-raices:latest` es mala evidencia de la versión que corrió?
5. Un compañero arregla una prueba intermitente agregando «si falla, inténtalo otra vez hasta tres veces». ¿Qué le dirías?
6. Tu auditor no puede entrar a tu cuenta de Azure. ¿Cómo queda ese punto en el acta?
7. Un día antes de la defensa, una herramienta de IA te sugiere cambiar la base de datos en memoria por PostgreSQL. ¿La aceptas?

**Respuestas.** (1) En tu computador hay un `.env` que Git ignora; en la copia de tu compañero no llegó. Agregas un `.env.ejemplo` y el paso `cp .env.ejemplo .env` al README. (2) No **comprobado**: sin la entrada no sabes qué configuración probó. Si tú la corres y ves 422, es comprobado; si solo lees la evidencia, es solo leído, con la duda anotada. (3) No. Diez vueltas bajan la probabilidad, pero un defecto de 1 en 50 puede no aparecer. Dices «10 de 10 en esta versión», no «nunca falla». (4) Porque `latest` es un nombre que se mueve: mañana puede ser otra imagen. Usa una etiqueta con versión, y si quieres certeza, el digest. (5) Que está escondiendo el defecto: la prueba falla por algo, y reintentar hace que la tienda siga perdiendo pedidos aunque el pipeline salga verde. Hay que encontrar y quitar la causa. (6) **Fuera de alcance**, con lo que sí revisaste en su lugar: salidas guardadas o registros con fecha. (7) No para la defensa: es un cambio grande sin tiempo para probarlo. Se escribe como limitación («los pedidos se pierden al reiniciar») y como pendiente para después.

## Para leer más (fuentes oficiales)

- The Twelve-Factor App · la configuración y los procesos sin estado: https://12factor.net/es/
- Versionado semántico: https://semver.org/lang/es/
- Git · etiquetado: https://git-scm.com/book/es/v2/Fundamentos-de-Git-Etiquetado
- Docker · descargar una imagen por digest: https://docs.docker.com/reference/cli/docker/image/pull/
- Google Testing Blog · *Flaky Tests at Google and How We Mitigate Them*: https://testing.googleblog.com/2016/05/flaky-tests-at-google-and-how-we.html
- AWS · Well-Architected Framework: https://docs.aws.amazon.com/wellarchitected/latest/framework/welcome.html
- AWS · Inmutabilidad de etiquetas en ECR: https://docs.aws.amazon.com/AmazonECR/latest/userguide/image-tag-mutability.html

> Material de apoyo generado con asistencia de IA y revisado por el profesor del curso.
