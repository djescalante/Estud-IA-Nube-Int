# Mercado Raíces (equipo Cosecha) · siguiendo el README desde una entrada limpia
# Ensayo real del laboratorio · 2026-12-16 23:58 UTC

$ cp .env.ejemplo .env
(código de salida: 0)
$ docker compose up -d --build --wait
(código de salida: 0)
$ bash verificar.sh
Probando http://localhost:9300
  ✔ M1 · /salud responde (200)
  ✔ M2 · el catálogo trae Papa criolla (sí)
  ✘ M3 · un pedido pequeño se rechaza: esperaba 422 y llegó 201
  ✔ M4 · un pedido válido se crea (201)
  ✔ M5 · el pedido creado se puede consultar (200)
Resultado: 1 prueba(s) fallan.
(código de salida: 1)

# El README dice 20 000 pesos. ¿Qué corre?
$ docker compose exec -T mercado printenv PEDIDO_MINIMO
2000
(código de salida: 0)
