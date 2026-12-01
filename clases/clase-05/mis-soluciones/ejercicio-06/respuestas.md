# Ejercicio 6 · Un código, dos entornos y su memoria · Respuestas

Todos los pasos se ejecutaron de verdad en `clases/clase-05/infra-local`. Las salidas de abajo son
las que dio Terraform. La versión gráfica está en [`solucion.html`](solucion.html).

## Paso 1 · El entorno de pruebas con el mismo código

```text
$ terraform workspace new pruebas
Created and switched to workspace "pruebas"!

$ terraform apply -var-file=proyectos/villa-nube.tfvars -var-file=entornos/pruebas.tfvars
Apply complete! Resources: 3 added, 0 changed, 0 destroyed.

Outputs:
contenedor = "villa-nube-pruebas"
entorno = "pruebas"
imagen = "villa-nube:1.0.0"
url = "http://localhost:8082"
volumen = "villa-nube-pruebas-datos"

$ docker ps
NAMES                   PORTS
villa-nube-pruebas      0.0.0.0:8082->8080/tcp
villa-nube-desarrollo   0.0.0.0:8081->8080/tcp

$ terraform workspace list
  default
  desarrollo
* pruebas
```

- [x] `docker ps` muestra dos contenedores: `villa-nube-desarrollo` (8081) y `villa-nube-pruebas` (8082).
- [x] `terraform workspace list` muestra `desarrollo` y `* pruebas`.

## Paso 2 · El error de la guardia

```text
$ terraform plan -var-file=proyectos/villa-nube.tfvars -var-file=entornos/desarrollo.tfvars

Error: Module output value precondition failed

  on outputs.tf line 27, in output "entorno":
  27:     condition     = terraform.workspace == var.entorno
    │ terraform.workspace is "pruebas"
    │ var.entorno is "desarrollo"

Estás en el workspace "pruebas" pero usaste el archivo del entorno
"desarrollo". Cambia con: terraform workspace select desarrollo
```

- [x] Terraform se niega.

**¿Qué habría pasado sin ella?** Lo comprobamos quitando la guardia por un momento y pidiendo el
mismo plan. Terraform habría usado **el estado de pruebas con los datos de desarrollo**:

```text
# module.servicio.docker_container.app must be replaced
    ~ name     = "villa-nube-pruebas" -> "villa-nube-desarrollo" # forces replacement
    ~ external = 8082 -> 8081                                   # forces replacement
# module.servicio.docker_volume.datos[0] must be replaced
    ~ name     = "villa-nube-pruebas-datos" -> "villa-nube-desarrollo-datos" # forces replacement
Plan: 2 to add, 0 to change, 2 to destroy.
```

Es decir: borraría el contenedor **y el volumen** de pruebas (se pierden sus datos) e intentaría
crear un segundo `villa-nube-desarrollo` en el puerto 8081, que ya usa el entorno de desarrollo real:
el `apply` chocaría por el nombre y el puerto, con el entorno de pruebas ya borrado. La guardia
detiene el error en el plan, antes de que pase nada.

## Paso 3 · ¿Qué cambia entre entornos y qué no?

**Villa Nube**

| Dato | ¿Igual en todos los entornos o cambia? | ¿En qué archivo va? |
| --- | --- | --- |
| El Dockerfile y el código | **Igual** | `clases/clase-04/villa-nube` (lo señala `carpeta_app` en `proyectos/villa-nube.tfvars`) |
| El puerto en tu computador | **Cambia**: 8081 en desarrollo, 8082 en pruebas | `entornos/desarrollo.tfvars` y `entornos/pruebas.tfvars` (`puerto_externo`) |
| La regla de los días de vigencia | **Igual**: 90 días | `proyectos/villa-nube.tfvars` (`variables_app`) |
| El nivel de detalle de los registros | **Cambia**: `DEBUG` en desarrollo, `INFO` en pruebas | `entornos/*.tfvars` (`variables_entorno`) |
| La contraseña de la base de datos | **Cambia** (cada entorno debe tener la suya) | **En ninguno de los dos**: fuera del código, en una variable de la terminal (`TF_VAR_...`), en los *secrets* de GitHub o en un gestor de secretos. Aun así queda escrita en el estado |

**Mi proyecto: Biblioteca La Esquina**

| Dato | ¿Igual en todos los entornos o cambia? | ¿En qué archivo va? |
| --- | --- | --- |
| El Dockerfile, el sitio y el catálogo (`libros.json`) | **Igual** | `proyectos/biblioteca-barrio` en la raíz del repositorio (lo señala `carpeta_app` en `proyectos/biblioteca-barrio.tfvars`) |
| El puerto en tu computador | **Cambia**: 8081 / 8082 | `entornos/*.tfvars` (`puerto_externo`) |
| El puerto dentro del contenedor | **Igual**: 80 (nginx) | `proyectos/biblioteca-barrio.tfvars` (`puerto_interno`) |
| El nivel de detalle de los registros | Cambia en el archivo, pero nginx no lee `LOG_LEVEL` | `entornos/*.tfvars` |
| Contraseñas | No tiene: es un sitio estático, sin base de datos | — |

## Paso 4 · La memoria de Terraform (`ejercicios/estado/estado-ejemplo.json`)

| Busca | ¿Qué encontraste? |
| --- | --- |
| `"env"` | Línea 69: `["DIAS_VIGENCIA_DOCUMENTO=90", "ENTORNO=desarrollo", "LOG_LEVEL=DEBUG"]`. Toda la configuración de la app, **en texto plano** |
| `"external"` | Línea 130: `8081`, junto a `"internal": 8080`, `"ip": "0.0.0.0"` y `"protocol": "tcp"`. Es el `-p 8081:8080` |
| `"serial"` | Línea 4: `4`. Es el número de versión del estado: sube cada vez que Terraform lo guarda con un cambio. Junto con `"lineage"` sirve para no confundir ni pisar estados |

Si `variables_app` tuviera una contraseña, aparecería igual que `DIAS_VIGENCIA_DOCUMENTO`. Por eso el
`.gitignore` de la raíz del repositorio excluye `*.tfstate`, `*.tfstate.*` y `terraform.tfstate.d/`.

## Paso 5 · ¿Y en un equipo? (`aws-opcional/backend.tf.ejemplo`)

1. **¿Dónde se guarda el estado?** En un **bucket S3 compartido** (`bucket = "CAMBIA-nombre-del-bucket-de-estados"`),
   en la ruta `villa-nube/documentos/terraform.tfstate`, cifrado (`encrypt = true`). Con workspaces,
   cada entorno queda en su propia ruta, por ejemplo `env:/pruebas/villa-nube/documentos/terraform.tfstate`.
2. **¿Qué hace `use_lockfile = true`?** Mientras alguien hace `plan` o `apply`, Terraform crea un
   archivo **`.tflock`** junto al estado en S3. Si otra persona intenta cambiar lo mismo al mismo
   tiempo, Terraform la detiene hasta que el primero termine. Así nadie pisa a nadie. Funciona desde
   Terraform 1.10 y reemplaza la antigua tabla de DynamoDB.

## Paso 6 · Limpieza

```text
$ terraform destroy -var-file=proyectos/villa-nube.tfvars -var-file=entornos/pruebas.tfvars
Destroy complete! Resources: 3 destroyed.
$ terraform workspace select desarrollo
Switched to workspace "desarrollo".
$ terraform destroy -var-file=proyectos/villa-nube.tfvars -var-file=entornos/desarrollo.tfvars
Destroy complete! Resources: 3 destroyed.
$ docker ps
(sin contenedores de Villa Nube)
```

- [x] `docker ps` ya no muestra contenedores de Villa Nube.
