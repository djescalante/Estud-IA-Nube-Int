# Biblioteca La Esquina · siguiendo el README desde una entrada limpia
# Ensayo real del laboratorio · 2026-12-16 23:58 UTC

$ cd C:\Users\camila\Documentos\biblioteca
bash: cd: C:\Users\camila\Documentos\biblioteca: No such file or directory
(código de salida: 1)

# Es una ruta de Windows del computador de quien lo escribió. Sigo desde la carpeta del caso:
$ docker compose up -d --build --wait
(código de salida: 0)
$ docker compose ps --format 'table {{.Service}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
SERVICE      IMAGE              STATUS                   PORTS
biblioteca   biblioteca:0.2.0   Up 5 seconds (healthy)   0.0.0.0:9200->80/tcp, [::]:9200->80/tcp
(código de salida: 0)

# «Abre http://localhost:9200 y verás el catálogo con sus 8 libros». La página pide libros.json:
$ curl -s http://localhost:9200/ | grep -E '<h1>|catalogo.js'
  <h1>Biblioteca La Esquina</h1>
<script src="catalogo.js"></script>
(código de salida: 0)
$ curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9200/libros.json
404
(código de salida: 0)
