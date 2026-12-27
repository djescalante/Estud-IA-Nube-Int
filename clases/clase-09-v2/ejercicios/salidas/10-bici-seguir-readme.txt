# BiciBarrio · siguiendo el README desde una entrada limpia
# Ensayo real del laboratorio · 2026-12-16 23:56 UTC

$ docker compose up -d --build
env file (copia limpia)/clases/clase-09-v2/casos/bici-barrio/.env not found: stat (copia limpia)/clases/clase-09-v2/casos/bici-barrio/.env: no such file or directory
(código de salida: 1)

# El README no dice cómo crear el .env. Para poder seguir, el auditor adivina (y lo anota):
$ cp .env.ejemplo .env
(código de salida: 0)
$ docker compose up -d --build --wait
(código de salida: 0)

# El README dice que responde en el puerto 3000:
$ curl -s -o /dev/null -w '%{http_code}\n' --max-time 5 http://localhost:3000/salud
000
(código de salida: 7)

# ¿Dónde está publicada de verdad?
$ docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
SERVICE   IMAGE                STATUS                   PORTS
bici      bici-barrio:latest   Up 5 seconds (healthy)   0.0.0.0:9100->3000/tcp, [::]:9100->3000/tcp
(código de salida: 0)
$ curl -s http://localhost:9100/salud
{"estado":"ok","servicio":"bici-barrio"}(código de salida: 0)
