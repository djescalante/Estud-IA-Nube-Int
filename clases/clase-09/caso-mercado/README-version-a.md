# Mercado Raíces · API de pedidos (versión A)

> **Para la clase:** este README tiene problemas a propósito. Síguelo al pie de la letra desde una
> entrada limpia y anota en el acta dónde te detuviste y por qué. No lo corrijas todavía.

API de pedidos para la cooperativa Mercado Raíces. Está lista para producción, es confiable y
tiene pruebas automáticas.

## Cómo correrlo

```bash
cd /Users/laura/Documents/nube/mercado
docker compose up -d --build
```

Abre http://localhost:9000/salud y debe decir que está bien.

## Pruebas

Todas las pruebas pasan (ver captura en el grupo de WhatsApp).

## Si algo sale mal

Volvemos a la versión anterior en menos de un minuto, sin perder ningún pedido.

## Monitoreo

La API está monitoreada 24/7.
