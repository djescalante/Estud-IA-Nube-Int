# Ejercicio 8 · Mesa del arquitecto · Respuestas

La versión gráfica e interactiva está en [`solucion.html`](solucion.html). Los números de línea de la
Parte B se comprobaron imprimiendo el archivo con `awk '{printf "%3d: %s\n", NR, $0}'`.

## Parte A · ¿Consola, script o Terraform?

Voté antes de discutir y después defendí cada voto con las tarjetas de criterios. Las tarjetas son:
**costo**, **tiempo para empezar**, **repetir igual**, **riesgo de error humano**, **quién lo mantiene**,
**saber quién cambió qué y cuándo** y **facilidad para deshacer**.

| Caso | Mi voto | El voto del grupo y su mejor argumento |
| --- | --- | --- |
| **1.** Una tienda de barrio tiene una sola página web en un servidor que se configura una vez al año | **C** (consola, a mano) | **C.** Lo que menos cuesta y menos tarda es entrar una vez al año, cambiar lo necesario y anotarlo. Terraform agregaría una herramienta y un estado que nadie va a mantener. |
| **2.** Villa Nube necesita desarrollo, pruebas y producción iguales, y tres personas cambian la infraestructura cada semana | **T** (Terraform) | **T.** Es el único que garantiza que los tres entornos salgan del mismo código, deja el plan como revisión y registra en Git quién cambió qué. |
| **3.** Un emprendimiento quiere probar una idea en dos semanas y nadie del equipo sabe Terraform | **S** (un script con comandos) | **S.** En dos semanas no hay tiempo para aprender Terraform; un script ordena los comandos, se repite igual y se puede borrar con otro script. Terraform queda para cuando la idea funcione. |

### Caso 1 · La página de la tienda de barrio · Voto C

**Contexto.** Una sola página, un solo servidor, un cambio al año. No hay equipo de plataforma: la
persona que atiende la tienda es también la que paga el servidor.

**Defensa con criterios de las tarjetas**

1. **Costo.** Terraform no cobra licencia, pero sumar un proveedor, un estado y una carpeta de código
   para un cambio anual es costo de mantenimiento sin retorno. La consola cuesta cero extra.
2. **Tiempo para empezar.** Entrar por SSH o por la consola del proveedor y cambiar el archivo toma
   minutos. Escribir y probar el código equivalente toma una tarde que nadie va a reutilizar.
3. **Quién lo mantiene.** Una sola persona sabe cómo está configurado el servidor. Enseñarle Terraform
   para que lo use una vez al año es más caro que dejar un **runbook** de cinco pasos.
4. **Riesgo de error humano.** Es bajo **solo si el cambio está escrito**: antes de tocar, se toma una
   foto del servidor (snapshot) y se sigue el runbook. Sin runbook, este criterio jugaría en contra de C.

**Lo que preguntaría el gerente:** «¿cuánto cuesta y cuánto se demora?». Respuesta: unos minutos de
trabajo una vez al año, sin herramientas nuevas. Si el cambio se rompe, se restaura el snapshot; el
costo real es la hora de la persona, no la infraestructura.

**Lo que preguntaría seguridad:** «¿quién puede cambiar esto y cómo nos enteramos?». Respuesta honesta:
solo el dueño tiene las credenciales, con MFA, y el proveedor deja un registro de auditoría
(CloudTrail o equivalente). No hay revisión por pares ni historial de cambios en Git; por eso el
runbook y el snapshot son obligatorios. Si algún día entra una segunda persona o el sitio mueve dinero,
este voto cambia a **S** o **T**.

### Caso 2 · Villa Nube con tres entornos y tres personas · Voto T

**Contexto.** Desarrollo, pruebas y producción deben ser iguales. Tres personas tocan la
infraestructura cada semana y los errores se descubren tarde.

**Defensa con criterios de las tarjetas**

1. **Repetir igual.** Un módulo y un archivo de entorno por ambiente producen los tres entornos con el
   mismo código. Es exactamente lo que vimos en el Ejercicio 6: mismo módulo, otro workspace.
2. **Riesgo de error humano.** El `plan` se lee antes de aplicar y muestra qué se reemplaza. Ese paso
   evita el error clásico de escribir mal un puerto o un nombre a las once de la noche.
3. **Saber quién cambió qué y cuándo.** El código vive en Git: cada cambio tiene autor, fecha, revisión
   y un `pull request`. Es la respuesta directa a la pregunta de seguridad.
4. **Quién lo mantiene.** Con tres personas, el conocimiento deja de estar en una sola cabeza: el
   módulo es la documentación viva. El estado remoto con bloqueo evita que se pisen.
5. **Facilidad para deshacer.** Si un cambio sale mal, se revierte el commit y se vuelve a aplicar; el
   plan muestra cómo queda. También se puede destruir un entorno completo sin olvidar recursos.

**Lo que preguntaría el gerente:** «¿cuánto cuesta y cuánto se demora?». Respuesta: la primera semana
cuesta aprender y ordenar el código; después, cada cambio tarda minutos y se revisa antes. El estado
remoto cuesta centavos al mes. Lo caro es el error de un viernes: un reemplazo no leído puede borrar
la base de datos de producción.

**Lo que preguntaría seguridad:** «¿quién puede cambiar esto y cómo nos enteramos?». Respuesta:
permisos por rol en la nube, estado remoto cifrado con bloqueo, cambios solo por *pull request* con
aprobación y registro de auditoría del proveedor. Terraform no da seguridad por sí solo: hay que
configurar esas piezas, pero al menos deja el cambio escrito y revisable.

### Caso 3 · El emprendimiento de dos semanas · Voto S

**Contexto.** Una idea por validar, dos semanas, sin cuenta de nube grande y sin experiencia en
Terraform. El objetivo es aprender del cliente, no montar plataforma.

**Defensa con criterios de las tarjetas**

1. **Tiempo para empezar.** Un script con `docker build` y `docker run` se escribe hoy y se ejecuta hoy.
   Aprender Terraform, el estado y los proveedores se come la mitad del plazo.
2. **Costo.** Cero herramientas nuevas y cero horas de formación. El dinero se va en validar la idea.
3. **Repetir igual.** El script siempre ejecuta los mismos comandos en el mismo orden: mejor que
   dictarlos a mano y olvidar un `-e` o un puerto.
4. **Riesgo de error humano.** Menor que la consola, aunque el script no muestra un plan: por eso se
   escribe con `set -e` y se prueba en un entorno desechable.
5. **Quién lo mantiene.** Cualquiera que sepa leer bash puede mantenerlo. No hay estado ni archivo
   secreto que cuidar.

**Lo que preguntaría el gerente:** «¿cuánto cuesta y cuánto se demora?». Respuesta: un par de horas de
script y el servidor más pequeño disponible. En dos semanas el entregable es la idea probada, no la
infraestructura perfecta.

**Lo que preguntaría seguridad:** «¿quién puede cambiar esto y cómo nos enteramos?». Respuesta: una
sola persona con un usuario propio (no la cuenta raíz), secretos en variables de entorno y el script
en un repositorio privado. No hay plan ni auditoría fina; se acepta porque no hay datos sensibles. En
cuanto entren datos de clientes o una segunda persona, se migra a **T**.

**Cierre de la Parte A.** No hay una respuesta única: gana el argumento. La regla que usamos es
**cuántas personas, cuántos entornos y cuánto duele un error**. Un cambio al año y una persona: C.
Tres entornos y tres personas: T. Dos semanas y cero experiencia: S, con fecha de revisión.

## Parte B · El código que escribió la IA

Archivo leído: `clases/clase-05/ejercicios/ia/main-generado-por-ia.tf` (66 líneas). **No se aplicó**:
solo se leyó, como pide el ejercicio. Encontré **14 problemas**.

| # | Línea(s) | El problema | Qué podría pasar | Cómo lo corregiría |
| --- | --- | --- | --- | --- |
| 1 | 11–12 | Credenciales de AWS escritas en el código (`access_key`, `secret_key`). | Quedan en Git y en el estado; cualquiera con el repositorio puede gastar en tu cuenta. | Borrarlas: usar `AWS_PROFILE`, variables de entorno o, mejor, un rol IAM/OIDC en el pipeline. |
| 2 | 22 | SSH (puerto 22) abierto a `0.0.0.0/0`. | Escaneo y fuerza bruta desde todo internet; un día entran al servidor. | Cerrar el 22 y entrar por VPN, bastión o SSM Session Manager. Si es inevitable, limitar a una IP. |
| 3 | 29 | PostgreSQL (5432) abierto a `0.0.0.0/0`. | La base de datos queda expuesta a internet; es el escenario clásico de fuga de datos. | Quitar esa regla y permitir 5432 **solo** desde el security group de la API. Base en subred privada. |
| 4 | 36 | API (8080) abierta a todo internet, sin TLS. | El tráfico viaja sin cifrar y el servidor recibe ataques directos. | Poner un ALB con HTTPS (certificado ACM) y que el 8080 solo acepte tráfico del ALB. |
| 5 | 41 | AMI fija inventada (`ami-0abcdef1234567890`). | El `apply` falla, o mañana la AMI desaparece y el plan no se puede repetir. | Usar `data "aws_ami"` con filtro de nombre y propietario, o una variable obligatoria. |
| 6 | 42 | `m5.4xlarge` para una API que empieza. | Costo mensual enorme sin necesidad; la factura sorprende a fin de mes. | Empezar con `t3.micro` o `t3.small` y subir cuando las métricas lo pidan. |
| 7 | 49 | `db.m5.large` sobredimensionada y sin respaldos. | Pagas de más y un error deja la base sin copia para restaurar. | `db.t3.micro` para empezar, `backup_retention_period = 7` y `storage_encrypted = true`. |
| 8 | 51–52 | Usuario `admin` y contraseña `Admin123` en texto plano. | Credenciales débiles y públicas en el repositorio; acceso directo a los datos. | `manage_master_user_password = true` (RDS la guarda en Secrets Manager) o variable `sensitive` fuera del código. |
| 9 | 53 | `publicly_accessible = true`. | La base recibe conexiones desde internet, aunque el security group intente filtrar. | `publicly_accessible = false` y acceso solo desde la API dentro de la VPC. |
| 10 | 54 | `skip_final_snapshot = true`. | Al destruir o reemplazar la base se pierden los datos sin copia final. | `skip_final_snapshot = false` y `final_snapshot_identifier` con nombre único. |
| 11 | 55 | `deletion_protection = false`. | Un `terraform destroy` equivocado borra la base de trámites. | `deletion_protection = true`; para borrar de verdad, cambiarlo en un cambio revisado. |
| 12 | 56 | La base comparte el security group de la API (`aws_security_group.api`). | Todo lo que se abra para la API queda abierto para la base; no hay separación. | Crear un security group propio para la base y referenciar el de la API como origen. |
| 13 | 59–61 | Bucket S3 con nombre fijo, sin cifrado, sin versiones y sin bloqueo de acceso público. | El nombre puede estar ocupado; los documentos quedan sin cifrar y sin historial. | Nombre con el ID de cuenta, `aws_s3_bucket_versioning`, cifrado SSE y `aws_s3_bucket_public_access_block`. |
| 14 | 63–66 | ACL `public-read`: los documentos son públicos, y las ACL están en desuso. | Cualquiera con la URL lee los documentos de los ciudadanos. | Eliminar la ACL, usar `BucketOwnerEnforced` y una política que solo permita a la API. |

**Código corregido de los puntos más graves** (fragmentos reales de Terraform):

```hcl
# 1. Sin credenciales en el código
provider "aws" {
  region = var.region
  # AWS_PROFILE, variables de entorno o rol IAM del pipeline.
}

# 2 y 3. Puertos: solo lo necesario y solo desde donde corresponde
resource "aws_security_group" "alb" {
  name = "villa-nube-alb"
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # HTTPS sí puede ser público
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_security_group" "api" {
  name = "villa-nube-api"
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id] # solo el ALB
  }
}

resource "aws_security_group" "db" {
  name = "villa-nube-db"
  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.api.id] # solo la API
  }
}

# 5 y 6. AMI real y tamaño razonable
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "api" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.api.id]
  metadata_options {
    http_tokens = "required" # bloquea IMDSv1
  }
}

# 7 a 12. Base de datos privada, con respaldos y protegida
resource "aws_db_instance" "tramites" {
  identifier                  = "villa-nube-tramites"
  engine                      = "postgres"
  instance_class              = "db.t3.micro"
  allocated_storage           = 20
  username                    = "villa_app"
  manage_master_user_password = true # la contraseña vive en Secrets Manager
  publicly_accessible         = false
  storage_encrypted           = true
  backup_retention_period     = 7
  skip_final_snapshot         = false
  final_snapshot_identifier   = "villa-nube-tramites-final"
  deletion_protection         = true
  vpc_security_group_ids      = [aws_security_group.db.id]
}

# 13 y 14. Bucket privado, cifrado y con versiones
data "aws_caller_identity" "actual" {}

resource "aws_s3_bucket" "documentos" {
  bucket = "villa-nube-documentos-${data.aws_caller_identity.actual.account_id}"
}

resource "aws_s3_bucket_versioning" "documentos" {
  bucket = aws_s3_bucket.documentos.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "documentos" {
  bucket = aws_s3_bucket.documentos.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "documentos" {
  bucket                  = aws_s3_bucket.documentos.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
```

**Orden de gravedad.** Primero lo que expone datos (1, 2, 3, 8, 9, 14); después lo que los pierde
(10, 11, 7); al final lo que cuesta de más (4, 5, 6, 12, 13). Un `apply` de este archivo tal como
llegó sería un incidente esperando fecha.

**Para cerrar · La petición reescrita a la IA**

> «Escribe el Terraform (AWS, us-east-1) para la API de Villa Nube y su base PostgreSQL, **sin
> aplicar**. Requisitos: nada de credenciales en el código (usa el perfil o rol IAM); la base de datos
> privada (`publicly_accessible = false`), con cifrado, respaldos de 7 días, `deletion_protection` y
> snapshot final; el puerto 5432 solo accesible desde la API y el 8080 solo desde un ALB con HTTPS;
> nada de SSH abierto a internet; instancias `t3.micro` y `db.t3.micro` para empezar; bucket S3
> privado, cifrado y con versiones; contraseña gestionada por Secrets Manager; todo parametrizado en
> variables y etiquetado con `proyecto`, `entorno` y `responsable`. Entrega también el `terraform
> plan` en texto y una lista de lo que costaría al mes. Si algo de esto no se puede cumplir, dilo en
> vez de inventarlo.»

## Parte C · Mi primera decisión escrita (ADR-001)

El archivo quedó en [`proyectos/biblioteca-barrio/docs/adr/ADR-001.md`](../../../../proyectos/biblioteca-barrio/docs/adr/ADR-001.md).

**Resumen de la decisión:** describir y crear el entorno de **Biblioteca La Esquina** con **Terraform
y el proveedor Docker**, usando el módulo `servicio-web` y un workspace por entorno. Se compararon
tres opciones: comandos a mano, Docker Compose y Terraform. Se eligió Terraform porque muestra el
plan antes de cambiar, deja el entorno escrito y permite tener desarrollo y pruebas con el mismo
código; se acepta como costo una herramienta más y el cuidado del estado local. La decisión se revisa
cuando el sitio pase a una nube real o cuando más de una persona tenga que aplicar cambios.

## Verificación

- [x] Los 14 problemas tienen número de línea comprobado con un script sobre el archivo real.
- [x] Cada problema incluye qué pasaría y el código corregido.
- [x] La petición a la IA fue reescrita con los requisitos de seguridad desde el inicio.
- [x] El ADR tiene tres opciones, una decisión y tres consecuencias, con la estructura de la plantilla.
- [x] `solucion.html` se comprobó con un script: sin marcadores pendientes, con `#entrega`,
      `#entregable`, `#copiar` y `#tema`, sin desbordamiento horizontal a 375 px y sin errores de consola.
