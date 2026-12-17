# Salidas guardadas del ensayo de la Clase 9 (versión 2)

Lo que mostró la terminal en un ensayo real de toda la clase (`bash scripts/ensayo-completo.sh`),
para quien no puede ejecutarlo. Las rutas del computador donde se corrió aparecen como `(curso)` y
`(copia limpia)`.

## El caso del profesor (Mercado Raíces, README A y B)

| Archivo | Ejercicio | Qué muestra |
| --- | --- | --- |
| `00-instalacion.txt` | Alistamiento | La verificación de herramientas y puertos |
| `01-entrada-limpia.txt` | 2 | La copia limpia: versión revisada y los `.env` que no llegaron |
| `02-version-a-falla.txt` | 2 | Seguir el README versión A: la ruta personal y el `.env` que falta |
| `03-auditar-version-a.txt` | 2 | La revisión estática de la versión A |
| `03-auditar-version-b.txt` | 2 | La revisión estática de la versión B: sin hallazgos |
| `04-version-b.txt` | 2 | Seguir el README versión B: arranca y pasan las 5 pruebas |
| `05-configuracion-distinta.txt` | 3 | El mismo código con otro `.env`: la prueba M3 falla |
| `06-repetir-prueba.txt` | 5 | La prueba intermitente: dos procesos contra uno |

## Las entregas de los equipos (ejercicios 4 y 5)

> Léelas **después** de intentar la auditoría: son una forma de hacerla, no la única.

| Archivo | Entrega | Qué muestra |
| --- | --- | --- |
| `10-bici-seguir-readme.txt` | BiciBarrio | El `.env` que el README no menciona y el puerto equivocado |
| `11-bici-verificar.txt` | BiciBarrio | Las pruebas y la configuración que de verdad corre |
| `12-bici-repetir.txt` | BiciBarrio | Repetir 6 veces: desde la quinta el parque se queda sin bicicletas |
| `13-bici-reinicio.txt` | BiciBarrio | «Nunca se pierde un préstamo», después de un reinicio |
| `14-bici-auditar.txt` | BiciBarrio | La revisión estática |
| `15-bici-correccion.txt` | BiciBarrio | Las dos correcciones y las mismas pruebas repetidas |
| `20-biblioteca-seguir-readme.txt` | Biblioteca | La ruta de Windows y el catálogo que no llegó |
| `21-biblioteca-verificar.txt` | Biblioteca | Las pruebas que el README no menciona |
| `22-biblioteca-auditar.txt` | Biblioteca | La revisión estática |
| `23-biblioteca-correccion.txt` | Biblioteca | La causa, la corrección y «se actualiza solo» |
| `30-mercado-seguir-readme.txt` | Mercado (Cosecha) | Arranca, pero el pedido mínimo no es el del README |
| `31-mercado-auditar.txt` | Mercado (Cosecha) | La revisión estática y el token en `.env.ejemplo` |
| `32-mercado-reversion.txt` | Mercado (Cosecha) | La reversión «ya probada» a una versión que no existía |
| `33-mercado-reinicio.txt` | Mercado (Cosecha) | «Los pedidos quedan guardados», después de un reinicio |
| `34-mercado-correccion.txt` | Mercado (Cosecha) | La corrección y la misma prueba repetida |
| `resumen.txt` | | Si todo se comportó como dice la guía |
