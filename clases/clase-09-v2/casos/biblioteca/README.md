# Biblioteca La Esquina · Catálogo web

**Entrega del equipo Página** · caso de auditoría de la Clase 9 (versión 2).

> **Para la clase:** esta entrega tiene problemas a propósito. Síguela al pie de la letra desde una
> entrada limpia y anota en el acta dónde te detuviste y por qué. No la corrijas hasta el ejercicio 5.

La biblioteca comunitaria de la casa de la cultura presta libros donados. Hoy los vecinos llaman
por teléfono para preguntar si un libro está disponible. Este sitio publica el catálogo de **8
libros** con un buscador y marca los que están prestados.

## Cómo arrancarlo

```bash
cd C:\Users\camila\Documentos\biblioteca
docker compose up -d --build
```

Abre http://localhost:9200 en el navegador y verás el catálogo con sus 8 libros.

## Pruebas

Probado y funcionando: ver la captura del catálogo en la carpeta compartida del equipo.

## Cómo se actualiza el catálogo

La bibliotecaria edita `datos/catalogo.csv` en su hoja de cálculo. El catálogo de la página **se
actualiza solo** cada vez que se presta o se devuelve un libro.

## Versiones

Si una versión sale mal, volvemos a la anterior con un clic.

## Lo que garantizamos

Funciona en cualquier computador que tenga Docker.
