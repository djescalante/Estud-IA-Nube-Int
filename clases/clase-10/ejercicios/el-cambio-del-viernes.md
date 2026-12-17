# El cambio del viernes

*Ejercicio 1 · apertura · 10 minutos.* Es un caso inventado, pero pasa en muchos equipos.

**Viernes, 6:40 p. m.** El portal de Villa Nube rechaza las radicaciones de los certificados con documentos de exactamente 90 días. Laura, de turno, encuentra la causa: falta un ajuste en la configuración. Para no dejar a la ciudadanía todo el fin de semana sin servicio, entra al clúster y escribe:

```bash
kubectl set env deployment/villa-nube DIAS_VIGENCIA_DOCUMENTO=91 -n produccion
```

Funciona. Laura escribe en el chat del equipo «arreglado 👍» y se va.

**Lunes, 9:15 a. m.** Andrés publica una versión nueva con el pipeline de siempre, que aplica los archivos del repositorio. A las 9:20 vuelven las quejas: los documentos de 90 días otra vez se rechazan. Nadie entiende por qué «volvió el error» si el viernes se arregló.

## Paso 1 · Responde solo (2 minutos)

1. ¿Por qué volvió el error el lunes? ______________________
2. ¿Laura hizo bien en arreglarlo el viernes? Sí / no / depende. ¿Por qué? ______________________

## Paso 2 · Votación (en el chat)

Escribe **A** o **B**:

- **A.** La verdad es el **clúster**: lo que está corriendo es lo real. El repositorio es documentación.
- **B.** La verdad es el **repositorio**: lo que no está en Git no existe; el clúster debe parecerse a Git.

## Paso 3 · En parejas (5 minutos)

Si la respuesta es B, ¿qué tendría que pasar con el arreglo de Laura para que el lunes no se pierda? Escriban **dos** cosas concretas. ______________________

Y una pregunta más difícil: ¿qué pasaría si un programa **dentro** del clúster vigilara todo el tiempo que el clúster sea igual a Git? ¿El arreglo de Laura habría durado hasta el lunes? ______________________
