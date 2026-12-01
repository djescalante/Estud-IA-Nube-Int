# Ejercicio 9 · Exit ticket y preparación para la Clase 6 · Respuestas

Estas respuestas son de **Biblioteca La Esquina**, el proyecto de práctica que uso como si fuera mío
(`proyectos/biblioteca-barrio`, sitio estático con nginx y `EXPOSE 80`). Todo lo que aparece abajo se
ejecutó de verdad en `clases/clase-05/infra-local`, dentro de un contenedor de Terraform. La versión
gráfica, con el diagrama y el simulador de vuelta atrás, está en [`solucion.html`](solucion.html).

## Pregunta 1 · ¿Qué diferencia hay entre `terraform plan` y `terraform apply`?

`terraform plan` **compara** lo que dicen mis archivos (código + `.tfvars`) con lo que existe de verdad
y con lo que Terraform recuerda en el estado, y me **muestra** la lista de cambios. No crea, no borra y
no modifica nada: es la última oportunidad para leer y detenerme si algo no me gusta. `terraform apply`
hace ese mismo plan, me lo vuelve a mostrar, me pide confirmación (`yes`) y **ejecuta** los cambios; al
final guarda en el estado lo que quedó creado.

En la ejecución real de este ejercicio se vio así:

```text
$ terraform plan -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
Plan: 2 to add, 0 to change, 0 to destroy.

$ terraform apply -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
Apply complete! Resources: 2 added, 0 changed, 0 destroyed.
```

En una frase: **`plan` es la cotización; `apply` es firmar y ejecutar.** Si el plan muestra
`# forces replacement`, ese cambio obliga a borrar y volver a crear el recurso, y conviene leerlo antes
de aceptar.

## Pregunta 2 · ¿Por qué el archivo `terraform.tfstate` no se sube a GitHub?

Porque `terraform.tfstate` es la **memoria de Terraform** y guarda en texto plano la relación entre cada
recurso del código y el objeto real: identificadores, nombres, puertos, variables de entorno y hasta
valores que deberían ser secretos. Si subiera el estado, cualquiera con acceso al repositorio vería esa
información, y si dos personas lo editaran a la vez se pisarían o producirían un conflicto que puede
dejar la infraestructura sin control.

Por eso el `.gitignore` de la raíz del repositorio excluye:

```text
*.tfstate
*.tfstate.*
terraform.tfstate.d/
```

En un equipo, el estado no se comparte por Git: se guarda en un **backend remoto** (por ejemplo, un
bucket S3 cifrado y con bloqueo, como vimos en el ejercicio 6).

## Pregunta 3 · En tu proyecto, ¿qué cambia entre desarrollo y pruebas?

Cambia **solo lo que está en `infra-local/entornos/*.tfvars`**. Para Biblioteca La Esquina:

| Dato | Desarrollo | Pruebas | Archivo donde va |
| --- | --- | --- | --- |
| `entorno` | `desarrollo` | `pruebas` | `entornos/desarrollo.tfvars` y `entornos/pruebas.tfvars` |
| `puerto_externo` (tu computador) | `8081` | `8082` | `entornos/*.tfvars` |
| `variables_entorno.LOG_LEVEL` | `DEBUG` | `INFO` | `entornos/*.tfvars` |
| Nombre del contenedor | `biblioteca-barrio-desarrollo` | `biblioteca-barrio-pruebas` | Se arma con `nombre` + `entorno` en el módulo |

Lo que **no cambia** está en `proyectos/biblioteca-barrio.tfvars`: `nombre = "biblioteca-barrio"`,
`carpeta_app`, `version_app = "1.0.0"`, `puerto_interno = 80` y `ruta_datos = ""` (no hay volumen). El
mismo código, la misma imagen y el mismo sitio se usan en los dos entornos.

Dos matices honestos de este proyecto:

- `LOG_LEVEL` se pasa como variable de entorno, pero **nginx no lo lee**: es un sitio estático. El cambio
  visible de verdad entre entornos es el **puerto** (y el nombre del contenedor).
- `variables_app` está vacío, así que la configuración final del contenedor solo lleva `LOG_LEVEL` y
  `ENTORNO`.

Comprobado en la ejecución real de desarrollo:

```text
contenedor = "biblioteca-barrio-desarrollo"
entorno    = "desarrollo"
imagen     = "biblioteca-barrio:1.0.0"
url        = "http://localhost:8081"
volumen    = "sin volumen"
```

## Pregunta 4 · ¿Qué fue lo más difícil hoy?

Lo más difícil **no fue escribir Terraform, sino conseguir que Terraform arrancara en este computador
Windows**. Al ejecutarlo directamente, el antivirus interceptaba la conexión con los proveedores y
fallaba con `x509: certificate signed by unknown authority`; no dejaba descargar ni hablar con
`kreuzwerker/docker`. La solución fue ejecutarlo **dentro de un contenedor** `hashicorp/terraform:1.15.7`,
montando la carpeta del repositorio, el socket de Docker y un volumen `TF_DATA_DIR` para que los
proveedores quedaran guardados.

El segundo tropiezo fue la **guardia de entornos**: el primer `apply` falló porque estaba en el
workspace `default` y usaba `entornos/desarrollo.tfvars`:

```text
Error: Module output value precondition failed
Estás en el workspace "default" pero usaste el archivo del entorno "desarrollo".
```

Se resolvió con `terraform workspace new desarrollo` (o `workspace select desarrollo`) antes de aplicar.
Aprendí que la guardia no es un estorbo: evita aplicar la configuración de un entorno sobre el estado de
otro.

## Antes de la Clase 6

- [x] **Mi archivo `.tfvars` está en el repositorio:** `clases/clase-05/infra-local/proyectos/biblioteca-barrio.tfvars`.
- [x] **La sección «Cómo se crea el entorno» y el `ADR-001`:** ya integrados en
      [`proyectos/biblioteca-barrio/README.md`](../../../../proyectos/biblioteca-barrio/README.md) y
      [`proyectos/biblioteca-barrio/docs/adr/ADR-001.md`](../../../../proyectos/biblioteca-barrio/docs/adr/ADR-001.md).
- [x] **Sé cuál es la versión estable:** `1.0.0`.
- [x] **Sé cómo se ve:** en `version_app = "1.0.0"` del `.tfvars`, en la etiqueta de la imagen
      `biblioteca-barrio:1.0.0` y en la salida `imagen` de Terraform. En la página **no** se ve, porque
      nginx no tiene ruta `/salud` (responde `404`).
- [x] **Platzi M3 · Despliegue:** pregunta de la vuelta atrás respondida abajo.

### La versión estable, con evidencia real

```text
# proyectos/biblioteca-barrio.tfvars
version_app    = "1.0.0"

# Salida de terraform apply
imagen = "biblioteca-barrio:1.0.0"

# Etiqueta real de la imagen
$ docker image inspect biblioteca-barrio:1.0.0 --format "{{.RepoTags}}"
[biblioteca-barrio:1.0.0]

# El servicio responde
$ curl.exe -s -o NUL -w "%{http_code}" http://localhost:8081/
200
$ curl.exe -s http://localhost:8081/ | grep "<title>"
<title>Biblioteca La Esquina · Catálogo</title>

# nginx NO tiene /salud
$ curl.exe -s -o NUL -w "%{http_code}" http://localhost:8081/salud
404
```

**Cómo lo compruebo:** `terraform output imagen` (o la salida del `apply`), `docker image ls biblioteca-barrio`
para ver la etiqueta, y `curl` a `http://localhost:8081/` para confirmar que el sitio responde. Para esta
Biblioteca La Esquina **no sirve** `/salud`: esa ruta es de Villa Nube, no de nginx.

## La pregunta de Platzi · ¿Cómo vuelvo a la versión anterior y cómo sé que volví?

La versión es una **entrada** (`version_app`), así que volver atrás es cambiar ese valor y aplicar otra vez.
Lo probé de verdad, sin editar el archivo, con un `-var` en la línea de comandos:

1. **Publiqué una versión nueva, `1.0.1`:**

   ```text
   $ terraform apply -var-file=proyectos/biblioteca-barrio.tfvars \
       -var-file=entornos/desarrollo.tfvars -var 'version_app=1.0.1'
   Apply complete! Resources: 2 added, 0 changed, 2 destroyed.

   Outputs:
   contenedor = "biblioteca-barrio-desarrollo"
   imagen     = "biblioteca-barrio:1.0.1"
   ```

2. **Pedí el plan para volver a `1.0.0` y lo leí antes de aceptar:**

   ```text
   $ terraform plan ... -var 'version_app=1.0.0'

   # module.servicio.docker_container.app must be replaced
     ~ image = "sha256:0e5074b4..." -> (known after apply) # forces replacement
   # module.servicio.docker_image.app must be replaced
     ~ name  = "biblioteca-barrio:1.0.1" -> "biblioteca-barrio:1.0.0" # forces replacement

   Plan: 2 to add, 0 to change, 2 to destroy.
   ```

   `forces replacement` avisa que el contenedor se reemplaza: hay unos segundos sin servicio, pero el
   sitio es estático y no hay datos que perder.

3. **Apliqué la vuelta:**

   ```text
   $ terraform apply ... -var 'version_app=1.0.0'
   Apply complete! Resources: 2 added, 0 changed, 2 destroyed.

   Outputs:
   imagen = "biblioteca-barrio:1.0.0"
   ```

4. **Así sé que volví:**

   ```text
   $ terraform output -raw imagen
   biblioteca-barrio:1.0.0

   $ docker ps --format "{{.Names}} {{.Ports}}"
   biblioteca-barrio-desarrollo 0.0.0.0:8081->80/tcp

   $ curl.exe -s -o NUL -w "%{http_code}" http://localhost:8081/
   200
   $ curl.exe -s -o NUL -w "%{http_code}" http://localhost:8081/salud
   404
   ```

   La fuente de verdad es **la etiqueta de la imagen + el estado de Terraform**: `terraform output imagen`
   devuelve `biblioteca-barrio:1.0.0` y el contenedor está corriendo en el puerto 8081.

**Un detalle honesto:** en este proyecto la página no muestra la versión y `/salud` no existe, así que el
sitio por sí solo **no** me dice qué versión está corriendo. Además, como el `Dockerfile` no usa la
variable `APP_VERSION`, `1.0.0` y `1.0.1` pueden terminar con el **mismo ID de imagen** (mismo contenido);
por eso no comparo IDs, comparo **etiquetas y el estado de Terraform**. En una aplicación real conviene
exponer `/salud` con la versión (o mostrarla en el pie de página) y conservar la etiqueta anterior en el
registro de imágenes para poder volver.

**En resumen:** para volver, cambio `version_app` a la versión anterior (o uso `-var`), leo el plan
(buscando `forces replacement`), aplico y verifico con `terraform output imagen`, `docker ps` y una
petición HTTP. Volver a la versión anterior **no devuelve los datos**: si hubiera una base de datos, habría
que restaurar también su respaldo.

## Limpieza

Al terminar destruí lo creado con los mismos dos archivos:

```text
$ terraform destroy -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars
Destroy complete! Resources: 2 destroyed.
```

`docker ps` ya no muestra contenedores `biblioteca-barrio-*` y la etiqueta temporal `biblioteca-barrio:1.0.1`
se retiró del computador. La imagen `biblioteca-barrio:1.0.0` ya existía antes y se dejó como estaba.
