# Mercado Raíces · API de pedidos

**Entrega del equipo Cosecha** · caso de auditoría de la Clase 9 (versión 2).

> **Para la clase:** esta entrega tiene problemas a propósito. Síguela al pie de la letra desde una
> entrada limpia y anota en el acta dónde te detuviste y por qué. No la corrijas hasta el ejercicio 5.

La cooperativa de 40 familias campesinas recibe pedidos de tiendas de barrio. Esta API recibe cada
pedido, lo valida y le da un número para consultarlo.

**Versión:** imagen `mercado-raices:0.4.1`.

## Cómo arrancarlo

Desde la carpeta de este README:

```bash
cp .env.ejemplo .env
docker compose up -d --build --wait
bash verificar.sh
```

Deben pasar las 5 pruebas de aceptación.

## Configuración

| Variable | Para qué |
|---|---|
| `PEDIDO_MINIMO` | Pedidos por debajo de **20 000 pesos** se rechazan: la cooperativa no despacha pedidos pequeños |
| `WHATSAPP_TOKEN` | Avisa por WhatsApp cuando llega un pedido |

Este proyecto no tiene secretos en el repositorio.

## Lo que garantizamos

- Rechaza los pedidos de menos de 20 000 pesos (prueba M3).
- Los pedidos quedan guardados aunque la API se reinicie.

## Volver a la versión anterior

Si la 0.4.1 sale mal, se vuelve a la versión anterior, la 0.3.0, en un solo comando. Ya está probado:

```bash
MERCADO_VERSION=0.3.0 docker compose up -d --wait
```
