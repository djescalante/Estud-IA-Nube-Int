# BiciBarrio · Préstamo de bicicletas comunitarias

**Entrega del equipo Pedal** · caso de auditoría de la Clase 9 (versión 2).

> **Para la clase:** esta entrega tiene problemas a propósito. Síguela al pie de la letra desde una
> entrada limpia y anota en el acta dónde te detuviste y por qué. No la corrijas hasta el ejercicio 5.

La junta de acción comunal presta 6 bicicletas en tres estaciones del barrio (el parque, la
biblioteca y la cancha). Esta API registra cada préstamo y su devolución, para que nadie tenga que
llamar a preguntar en qué estación quedan bicicletas.

**Versión:** imagen `bici-barrio`, Node.js 22.

## Cómo arrancarlo

Desde la carpeta de este README:

```bash
docker compose up -d --build
```

Cuando termine, la API responde en http://localhost:3000/salud.

## Pruebas

```bash
bash verificar.sh
```

Deben pasar las 6 pruebas de aceptación.

## Lo que garantizamos

- Una persona solo puede tener una bicicleta prestada a la vez.
- Ningún préstamo dura más de **2 horas** (120 minutos): la junta lo acordó así.
- **Nunca se pierde un préstamo:** el registro sobrevive aunque la API se reinicie.
- Se puede probar las veces que quieras: las pruebas siempre dan el mismo resultado.

## Configuración

La configuración está en `.env`.

## Si algo falla

Reinicia el contenedor con `docker compose restart`.
