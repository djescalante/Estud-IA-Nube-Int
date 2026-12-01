# Ejercicio 7 · Tu proyecto como código · Respuestas

Todo se ejecutó de verdad desde `clases/clase-05/infra-local`, con Terraform 1.15.7 dentro de un
contenedor (en este computador Terraform no funciona directo porque el antivirus intercepta los
plugins). El proyecto elegido es **Biblioteca La Esquina**
(`proyectos/biblioteca-barrio`, sitio estático con nginx y `EXPOSE 80`). La versión gráfica está en
[`solucion.html`](solucion.html).

## Paso 0 · El proyecto elegido

Usé el proyecto de práctica **Biblioteca La Esquina**, que ya trae su archivo
`proyectos/biblioteca-barrio.tfvars`. No hubo que completar la plantilla: el archivo ya estaba
escrito para este proyecto.

| Dato | Valor | De dónde sale |
| --- | --- | --- |
| `nombre` | `biblioteca-barrio` | `proyectos/biblioteca-barrio.tfvars` |
| `carpeta_app` | `../../../proyectos/biblioteca-barrio` (contada desde `infra-local`) | `proyectos/biblioteca-barrio.tfvars` |
| `version_app` | `1.0.0` | `proyectos/biblioteca-barrio.tfvars` |
| `puerto_interno` | `80` (el `EXPOSE` de nginx en el `Dockerfile`) | `proyectos/biblioteca-barrio.tfvars` |
| `ruta_datos` | `""` (vacío) | No está en el archivo: toma el valor por defecto de `variables.tf` |
| `variables_app` | `{}` (vacío) | No está en el archivo: toma el valor por defecto de `variables.tf` |
| Entorno, puerto externo y registros | `desarrollo`, `8081`, `DEBUG` | `entornos/desarrollo.tfvars` |

## Paso 1 · El archivo del proyecto, explicado

El archivo ya existía y no cambiamos nada de él. Esto es lo que define:

```hcl
# Biblioteca La Esquina · catálogo en un sitio estático (nginx)
nombre         = "biblioteca-barrio"
carpeta_app    = "../../../proyectos/biblioteca-barrio"
version_app    = "1.0.0"
puerto_interno = 80
```

- **`nombre`**: en minúsculas y con guiones, como pide la validación del módulo.
- **`carpeta_app`**: la carpeta con el `Dockerfile`, contada desde `infra-local`. Sube tres niveles
  (`infra-local` → `clase-05` → `clases` → raíz del repositorio) y entra a `proyectos/biblioteca-barrio`.
- **`puerto_interno`**: el mismo `80` del `Dockerfile` (nginx escucha ahí dentro del contenedor).
- **`ruta_datos` vacío**: el sitio no guarda datos propios (solo sirve archivos), así que **no se crea
  volumen**. Por eso el plan muestra **2 recursos** y no 3.
- **`variables_app` vacío**: nginx no necesita configuración extra. El entorno sí agrega `ENTORNO` y
  `LOG_LEVEL` mediante `variables_entorno`.

## Paso 2 · Formato, validación y plan

Entré al workspace de desarrollo y pedí el formato, la validación y el plan. `fmt -check` no imprimió
nada: eso significa que **todo estaba bien formateado** (si hubiera diferencias, las listaría y
terminaría con error).

```text
$ terraform workspace select desarrollo
Switched to workspace "desarrollo".

$ terraform fmt -recursive -check
(sin salida: todos los archivos ya están bien formateados)

$ terraform validate
Success! The configuration is valid.

$ terraform plan -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
...
Plan: 2 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + contenedor = "biblioteca-barrio-desarrollo"
  + entorno    = "desarrollo"
  + imagen     = "biblioteca-barrio:1.0.0"
  + url        = "http://localhost:8081"
  + volumen    = "sin volumen"
```

- [x] `validate` dice `Success! The configuration is valid.`
- [x] Leí el plan: crea **2 recursos**: `module.servicio.docker_image.app` (la imagen
  `biblioteca-barrio:1.0.0`, construida desde `proyectos/biblioteca-barrio`) y
  `module.servicio.docker_container.app` (el contenedor `biblioteca-barrio-desarrollo`, puerto
  8081 → 80). **No** crea volumen porque `ruta_datos` está vacío.

## Paso 3 · Apply y prueba de humo

```text
$ terraform apply -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
...
Plan: 2 to add, 0 to change, 0 to destroy.
module.servicio.docker_image.app: Creation complete after 1s [id=sha256:0e5074...biblioteca-barrio:1.0.0]
module.servicio.docker_container.app: Creation complete after 0s [id=d9415af2...]
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.

Outputs:
contenedor = "biblioteca-barrio-desarrollo"
entorno    = "desarrollo"
imagen     = "biblioteca-barrio:1.0.0"
url        = "http://localhost:8081"
volumen    = "sin volumen"
```

Prueba de humo (la ruta de la tabla del ejercicio es `http://localhost:8081/`):

```text
$ curl.exe -s -o NUL -w "HTTP %{http_code}" http://localhost:8081/
HTTP 200
$ curl.exe -s http://localhost:8081/ | grep "Biblioteca La Esquina"
Biblioteca La Esquina
$ docker ps --filter name=biblioteca-barrio
biblioteca-barrio-desarrollo   0.0.0.0:8081->80/tcp   Up
```

- [x] `apply` termina en `Apply complete!` y la página responde **200** en el puerto 8081.

> **Nota de la ejecución real:** en el primer intento el `apply` creó la imagen pero falló al crear el
> contenedor: otro dev (ej9) tenía encendido **en ese momento** un contenedor con el mismo nombre y el
> mismo puerto 8081 (`Conflict. The container name "/biblioteca-barrio-desarrollo" is already in use`).
> No era un resto viejo: eran dos estados de Terraform distintos ejecutándose en paralelo sobre el mismo
> recurso, y cada estado solo conoce lo que él mismo creó. Lo borré con `docker rm` y repetí el `apply`,
> pero esa **no** es la solución correcta: al borrarlo eliminé un recurso que el estado del otro dev
> todavía creía suyo. La lección: dos estados que intentan manejar el mismo recurso (mismo nombre, mismo
> puerto) chocan, porque Terraform no ve lo que creó otro estado. Lo correcto es coordinar —un solo
> estado compartido con candado (por ejemplo, un backend remoto con bloqueo), o nombres y puertos
> distintos por persona— y nunca borrar a mano un recurso que otro estado está manejando.

## Paso 4 · Prueba el reemplazo

Cambié **una sola cosa**: la versión de la app, `1.0.0` → `1.1.0`, **sin editar ningún archivo**, con
`-var version_app=1.1.0`.

```text
$ terraform plan \
    -var-file=proyectos/biblioteca-barrio.tfvars \
    -var-file=entornos/desarrollo.tfvars \
    -var version_app=1.1.0

-/+ destroy and then create replacement

  # module.servicio.docker_container.app must be replaced
  ~ image = "sha256:0e5074..." -> (known after apply) # forces replacement
    name  = "biblioteca-barrio-desarrollo"             (no cambia)

  # module.servicio.docker_image.app must be replaced
  ~ name = "biblioteca-barrio:1.0.0" -> "biblioteca-barrio:1.1.0" # forces replacement
  ~ build_args = { "APP_VERSION" = "1.0.0" } -> { "APP_VERSION" = "1.1.0" }

Plan: 2 to add, 0 to change, 2 to destroy.

Changes to Outputs:
  ~ imagen = "biblioteca-barrio:1.0.0" -> "biblioteca-barrio:1.1.0"
```

| Lo que cambié | Lo que el plan dice que hará | ¿Pierdo datos? ¿Se corta el servicio? |
| --- | --- | --- |
| `version_app`: `1.0.0` → `1.1.0` (con `-var`, sin tocar archivos) | **Reemplaza 2 recursos**: la imagen `biblioteca-barrio:1.1.0` y el contenedor (su `image` cambia y eso **obliga** el reemplazo: `# forces replacement`). `Plan: 2 to add, 0 to change, 2 to destroy`. El nombre y el puerto del contenedor no cambian | **No pierdo datos**: este proyecto no tiene volumen (`ruta_datos = ""`), todo su contenido viaja en la imagen. **Sí se corta el servicio unos segundos**: Terraform destruye el contenedor viejo y crea el nuevo (`destroy and then create replacement`) |

> **Truco que aprendí ejecutándolo:** `-var` y `-var-file` se aplican **en el orden en que aparecen**.
> Mi primer intento puso `-var version_app=1.1.0` **antes** de los `-var-file`, y el archivo volvió a
> dejar `1.0.0`: el plan dijo `No changes`. Al poner `-var` **después** de los dos `-var-file`, el plan
> mostró el reemplazo. Si algún día ves "No changes" con un `-var`, revisa el orden.

## Paso 5 · La sección «Cómo se crea el entorno» en el README

Agregué al final de `proyectos/biblioteca-barrio/README.md` esta sección (no borré nada del README):

```markdown
## Cómo se crea el entorno

Requisitos: Docker y Terraform 1.10 o más nuevo.

En la carpeta `clases/clase-05/infra-local`:

    terraform init
    terraform workspace new desarrollo
    terraform apply -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars

El servicio queda en http://localhost:8081. Para borrarlo: `terraform destroy` con los mismos archivos.

Qué crea: la imagen `biblioteca-barrio:1.0.0` (nginx con la carpeta `sitio/` y `libros.json`) y el
contenedor `biblioteca-barrio-desarrollo`, que publica el puerto 80 del contenedor en el 8081 de tu
computador. **No crea volumen**: `ruta_datos` está vacío (`""`) porque el sitio no guarda datos.

Qué cambia entre desarrollo y pruebas: el puerto en tu computador (8081 / 8082), el nombre del
contenedor (`biblioteca-barrio-desarrollo` / `biblioteca-barrio-pruebas`) y `LOG_LEVEL` (DEBUG / INFO,
aunque nginx no lo usa). El código, el Dockerfile, la imagen y el puerto interno 80 no cambian.

Lo que todavía NO está como código: la publicación en internet, el dominio y el certificado HTTPS, el
servidor o la nube donde vivirá, el pipeline que construye y prueba la imagen, y el contenido del
catálogo (hoy se edita a mano en `libros.json`).
```

## Paso 6 · Destruye

```text
$ terraform destroy -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
module.servicio.docker_container.app: Destruction complete after 0s
module.servicio.docker_image.app: Destruction complete after 0s
Destroy complete! Resources: 2 destroyed.

$ docker ps -a --filter name=biblioteca-barrio
(sin contenedores biblioteca-barrio-*)
```

- [x] `destroy` borró los 2 recursos y `docker ps` ya no muestra contenedores `biblioteca-barrio-*`.

## Reto opcional · Plan de AWS sin cuenta

Ejecuté el script con llaves falsas (el plan se calcula sin conectarse a AWS y sin crear nada):

```text
$ bash sin-cuenta/plan-sin-cuenta.sh ej7 pruebas
...
Plan: 4 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + bucket = (known after apply)
  + region = "us-east-1"
Plan guardado en plan-sin-cuenta.txt. Busca la línea 'Plan: 4 to add'.
```

**1. ¿Qué protege cada uno de los 4 recursos?**

| Recurso | Qué protege |
| --- | --- |
| `aws_s3_bucket.documentos` | Es el bucket donde vivirán los documentos. `bucket_prefix` deja que AWS complete el nombre para que sea único en el mundo; `force_destroy = true` solo permite borrarlo en el laboratorio aunque tenga archivos |
| `aws_s3_bucket_versioning.documentos` | El **historial**: guarda las versiones anteriores de cada archivo. Si alguien sobrescribe o borra un documento, se puede recuperar |
| `aws_s3_bucket_server_side_encryption_configuration.documentos` | El **cifrado en reposo** (`AES256`): los archivos se guardan cifrados en el disco de AWS, no en texto plano |
| `aws_s3_bucket_public_access_block.documentos` | La **privacidad**: bloquea ACL y políticas públicas, así nadie de internet puede leer el bucket por accidente |

**2. ¿Qué valores salen como `(known after apply)` y por qué?**

El `id`, el `arn` y sobre todo el **nombre real del bucket** (y por eso el `bucket` de los otros tres
recursos, que lo referencian) aparecen como `(known after apply)`. Terraform no los conoce todavía
porque **los calcula AWS al crear el recurso**: con `bucket_prefix` AWS le agrega un sufijo aleatorio
para garantizar un nombre único. Terraform solo sabe la *intención*; el valor real llega después del
`apply`. La región sí es conocida (`us-east-1`) porque está escrita en la configuración.

**3. ¿Qué cambia si usas `desarrollo`?**

El plan sigue siendo `Plan: 4 to add, 0 to change, 0 to destroy`: los mismos 4 recursos y la misma
estructura. Cambian los datos que llevan el entorno: el prefijo del bucket pasa a
`villa-nube-docs-desarrollo-` (en pruebas era `villa-nube-docs-pruebas-`) y la etiqueta `Entorno` pasa
a `desarrollo`. Como el nombre lo completa AWS, en ambos casos el bucket es distinto, así que
desarrollo y pruebas no se pisan.

**4. ¿Por qué `apply` fallaría?**

Porque las llaves `"falsa"` solo sirven para que Terraform pueda **calcular** el plan sin validarlas
(`skip_credentials_validation`, `skip_requesting_account_id`, `skip_metadata_api_check`). Al aplicar,
Terraform sí llama a la API real de AWS, y AWS rechaza esas credenciales (error del tipo
`InvalidAccessKeyId` / `SignatureDoesNotMatch`) y no deja crear nada. El `-refresh=false` del script
solo evita leer el estado en AWS; no cambia quién autentica al crear.

> El pipeline de la clase corre este mismo plan en cada cambio: así se revisa **qué se crearía en la
> nube** (y se discute en el *pull request*) sin tener cuenta ni gastar un centavo.
