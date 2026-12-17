#!/usr/bin/env bash
# Entrega del equipo Página · Convierte datos/catalogo.csv (lo que la bibliotecaria lleva en una
# hoja de cálculo) en sitio/libros.json (lo que lee la página).
# Uso: bash generar-catalogo.sh
cd "$(dirname "$0")"
{
  echo '{'
  echo '  "biblioteca": "Biblioteca La Esquina",'
  echo '  "libros": ['
  tail -n +2 datos/catalogo.csv | tr -d '\r' | awk -F';' '
    NR>1 { printf ",\n" }
    { printf "    {\"titulo\": \"%s\", \"autor\": \"%s\", \"disponible\": %s}", $1, $2, ($3=="si" ? "true" : "false") }
    END { printf "\n" }'
  echo '  ]'
  echo '}'
} > sitio/libros.json
echo "Catálogo generado: sitio/libros.json ($(grep -c '"titulo"' sitio/libros.json) libros)"
