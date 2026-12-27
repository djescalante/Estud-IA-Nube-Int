# Ejemplo resuelto · Portafolio de Mercado Raíces

> Así se ve `docs/portafolio.md` lleno, para el caso de la clase. Fíjate en que casi cada frase
> señala una evidencia con su versión, y en que la limitación la dice el propio equipo.

**Proyecto:** Mercado Raíces, API de pedidos para una cooperativa de 40 familias campesinas.
**Versión que se defiende:** `v0.4.0-candidata` (commit anotado en `09-version-candidata.txt`) e imagen `mercado-raices:0.4.0`.

## 1 · La necesidad

Las tiendas de barrio piden por WhatsApp y algunos pedidos se pierden. La cooperativa necesita
recibir cada pedido, saber si se puede despachar y darle un número para consultarlo.

## 2 · El flujo

La tienda envía `POST /pedidos` con sus productos. La API revisa que existan, que haya existencias
y que el total pase el pedido mínimo (20 000 pesos); si todo está bien responde `201` con un
número, y la tienda lo consulta con `GET /pedidos/<número>`. Todo corre en un contenedor que
arranca con `docker compose up`.

## 3 · Una falla y su recuperación

Al repetir las pruebas diez veces, la consulta del pedido falló 3 veces de 10: había dos procesos y
cada uno guardaba sus propios pedidos. Dejamos un solo proceso y repetimos: 10 de 10
(`08-repetir-prueba.txt`, 13 de diciembre). Si la API se cae, Docker la vuelve a levantar y
`/salud` responde `200` (`06-reinicio-pierde-pedidos.txt`).

## 4 · Una limitación

Los pedidos viven en memoria: si la API se reinicia, se pierden. Lo comprobamos a propósito
(`06-reinicio-pierde-pedidos.txt`: el pedido `48866b18` existe antes del reinicio y después
responde «Pedido no encontrado»). Tampoco hemos probado volver a una versión anterior.

## 5 · Una decisión sobre recursos

No pusimos base de datos ni herramientas de monitoreo pagas para el piloto: con 40 familias, primero
queremos saber si las tiendas usan la API. La base de datos es el siguiente paso, y es la que
quita la limitación de arriba.

## 6 · Evidencias

| Afirmación | Evidencia | Versión y fecha | Alcance |
|---|---|---|---|
| Arranca desde una copia limpia siguiendo el README | `04-version-b.txt` | v0.4.0, 13 dic | Docker en Linux |
| Rechaza pedidos pequeños | prueba M3 en `04-version-b.txt` | v0.4.0, 13 dic | solo con `PEDIDO_MINIMO=20000` |
| Las pruebas pasan siempre | `08-repetir-prueba.txt` | v0.4.0, 13 dic | 10 vueltas, un proceso |
| Se recupera de un reinicio | `06-reinicio-pierde-pedidos.txt` | v0.4.0, 13 dic | vuelve sana, **pierde los pedidos** |

## 7 · Uso de herramientas de IA

| Sugerencia que incorporé | Cómo comprobé su efecto |
|---|---|
| Cambiar la ruta personal del README por una relativa | Otra persona siguió el README desde una copia limpia y llegó a 5 de 5 sin preguntar |
| Marcar la versión con una etiqueta | `git show v0.4.0-candidata` coincide con el commit del portafolio |
| (Rechazada) Borrar la prueba M5 que fallaba a veces | La prueba tenía razón: encontró el defecto de los dos procesos |

## 8 · Auditoría y corrección

- **Quién revisó y qué encontró:** el README anterior no decía que había que crear el `.env`
  (Compose se detenía) y tenía una ruta de un computador personal. Al repetir la prueba, M5 fallaba a veces.
- **Corrección incorporada:** README con los cinco pasos desde cero y un solo proceso de gunicorn.
- **Prueba repetida:** `bash repetir.sh 10` → 10 de 10.

## 9 · Para el miércoles

- **Pendiente final viable:** ninguno nuevo; solo ensayar la defensa con el tiempo.
- **Plan B técnico:** si Docker no arranca en vivo, mostrar las salidas guardadas en orden (04, 08, 06).
- **Quién muestra qué:** necesidad y flujo, una persona; falla, limitación y recursos, la otra.
