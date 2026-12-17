# Mercado Raíces · API de pedidos (versión B)

La cooperativa recibe pedidos de tiendas de barrio por WhatsApp y algunos se pierden. Esta API
recibe cada pedido, lo valida (productos, existencias y pedido mínimo) y le da un número para
consultarlo.

**Versión revisada:** imagen `mercado-raices:0.4.0`, construida desde el commit que anota
`git log -1` (escríbelo en tu acta). Arranque probado el 13 de diciembre de 2026 desde una
copia limpia, con Docker 29 y Docker Compose v2.

## Lo que necesitas

| Herramienta | Versión probada | Cómo comprobarla |
|---|---|---|
| Git | 2.40 o más | `git --version` |
| Docker con Compose v2 | Docker 24 o más | `docker compose version` |
| curl | cualquiera | `curl --version` |
| Puerto 9000 libre | | o cambia `PUERTO_PUBLICO` en `.env` |

## Arrancar desde cero (5 pasos)

Todos los comandos se escriben desde la carpeta donde está este README (`clases/clase-09-v2/caso-mercado`).

```bash
cp .env.ejemplo .env                  # 1. la configuración local (no se sube a Git)
docker compose up -d --build --wait   # 2. construye la imagen y espera a que esté sana
docker compose ps                     # 3. debe decir (healthy)
bash verificar.sh                     # 4. las cinco pruebas de aceptación
docker compose down                   # 5. al terminar
```

Lo que debes ver en el paso 4:

```text
Probando http://localhost:9000
  ✔ M1 · /salud responde (200)
  ✔ M2 · el catálogo trae Papa criolla (sí)
  ✔ M3 · un pedido pequeño se rechaza (422)
      mensaje: Pedido mínimo: 20000 pesos
  ✔ M4 · un pedido válido se crea (201)
  ✔ M5 · el pedido creado se puede consultar (200)
Resultado: 5 de 5 pruebas pasan.
```

## Configuración

| Variable | Para qué | Valor de ejemplo |
|---|---|---|
| `PEDIDO_MINIMO` | pedidos por debajo de este valor (en pesos) se rechazan con 422 | `20000` |
| `PUERTO_PUBLICO` | puerto de tu computador donde responde la API | `9000` (por defecto) |

No hay secretos en esta versión. Si un día los hay, van en `.env`, que Git ignora.

## Lo que está comprobado y lo que no

| Afirmación | Evidencia | Alcance |
|---|---|---|
| Arranca desde una copia limpia | los 5 pasos de arriba, salida en `../ejercicios/salidas/04-version-b.txt` | Docker en Linux; en Windows se probó con salidas guardadas |
| Las pruebas pasan siempre, no solo una vez | `bash repetir.sh 10` → 10 de 10, salida `08-repetir-prueba.txt` | con un solo proceso de gunicorn; con dos, M5 fallaba a veces |
| Rechaza pedidos pequeños | prueba M3 | solo con `PEDIDO_MINIMO=20000` |
| Volver a la versión anterior | **no comprobado** en esta versión | |
| Los pedidos sobreviven a un reinicio | **no**: se guardan en memoria y se pierden al reiniciar | limitación conocida; la base de datos es el pendiente |
| Observación | solo `/salud` y `docker compose logs`; no hay alertas | decisión de recursos: no se pagan herramientas para un piloto de 40 familias |

## Si algo falla

| Síntoma | Causa probable | Qué hacer |
|---|---|---|
| `env file ... .env not found` | no hiciste el paso 1 | `cp .env.ejemplo .env` |
| `port is already allocated` | otro programa usa el 9000 | cambia `PUERTO_PUBLICO` en `.env` |
| `(unhealthy)` en el paso 3 | la API no arrancó | `docker compose logs mercado` |
| M5 falla a veces | hay más de un proceso y cada uno guarda sus propios pedidos | revisa `command:` en `compose.yaml` (debe decir `--workers 1`) |
