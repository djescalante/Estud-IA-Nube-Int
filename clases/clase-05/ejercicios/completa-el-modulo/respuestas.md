# Ejercicio 5 · Completa el módulo · Respuestas

El código completo está en [`main.tf.solucion`](main.tf.solucion). Se comparó línea por línea con
[`infra-local/modules/servicio-web/main.tf`](../../infra-local/modules/servicio-web/main.tf) y coincide.

## Los 8 espacios

| # | Dónde va | Palabra | Por qué |
| --- | --- | --- | --- |
| 1 | `resource "___" "app"` de la imagen | `docker_image` | El tipo de recurso que construye una imagen |
| 2 | El bloque dentro de la imagen | `build` | Dice que la imagen se construye desde una carpeta con Dockerfile (`context`) |
| 3 | `resource "___" "app"` del contenedor | `docker_container` | El tipo de recurso que enciende un contenedor |
| 4 | `name = "${var.nombre}-${var.___}"` | `entorno` | El nombre queda `villa-nube-desarrollo` o `villa-nube-pruebas` |
| 5 | `image = docker_image.app.___` | `image_id` | El identificador de la imagen que se acaba de construir |
| 6 | `internal = var.___` | `puerto_interno` | Dónde escucha la app dentro del contenedor (el `EXPOSE`) |
| 7 | `external = var.___` | `puerto_externo` | El puerto de tu computador (8081 o 8082) |
| 8 | `for clave, valor in var.___` | `variables_app` | El mapa de configuración que se convierte en `CLAVE=valor` |

## Dos preguntas para el equipo

**1. ¿Por qué el nombre del contenedor lleva `var.entorno`?**

Porque Docker no permite dos contenedores con el mismo nombre. Si desarrollo y pruebas se llamaran
los dos `villa-nube`, al crear el segundo Docker diría que el nombre ya está en uso
(`Conflict. The container name "/villa-nube" is already in use`) y no se podrían tener los dos
entornos encendidos al mismo tiempo. Con `var.entorno` quedan `villa-nube-desarrollo` y
`villa-nube-pruebas`, y además el nombre te dice de qué entorno es cada contenedor en `docker ps`.
Por la misma razón el volumen se llama `villa-nube-desarrollo-datos`: cada entorno tiene sus propios datos.

**2. Cada parte del módulo y el comando de la Clase 3 que reemplaza**

| Parte del módulo | Comando de la Clase 3 |
| --- | --- |
| `docker_image` con su bloque `build` | `docker build` |
| `docker_volume` | `docker volume create` |
| `ports { internal, external }` dentro de `docker_container` | `docker run -p externo:interno` |
| `env = [...]` dentro de `docker_container` | `docker run -e CLAVE=valor` |
