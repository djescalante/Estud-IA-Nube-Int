# CONTRATO · Soluciones de los ejercicios 7, 8 y 9 de la Clase 5

Gerente: Claude. Devs: opencode. Todo en español. El estudiante usa como **su proyecto** el proyecto
de práctica **Biblioteca La Esquina** (`proyectos/biblioteca-barrio`, sitio estático con nginx,
`EXPOSE 80`, archivo de Terraform `clases/clase-05/infra-local/proyectos/biblioteca-barrio.tfvars`).

La guía oficial de los ejercicios está en `clases/clase-05/README.md` (secciones «Ejercicio 7»,
«Ejercicio 8» y «Ejercicio 9»). Responde exactamente lo que pide cada paso.

## 1. Reparto de archivos (nadie toca archivos de otro)

| Dev | Archivos que puede crear o cambiar | Nada más |
| --- | --- | --- |
| **ej7** | `clases/clase-05/mis-soluciones/ejercicio-07/respuestas.md`, `clases/clase-05/mis-soluciones/ejercicio-07/solucion.html`, y **agregar al final** de `proyectos/biblioteca-barrio/README.md` la sección `## Cómo se crea el entorno` | No cambies ningún `.tf` ni `.tfvars` |
| **ej8** | `clases/clase-05/mis-soluciones/ejercicio-08/respuestas.md`, `clases/clase-05/mis-soluciones/ejercicio-08/solucion.html`, `proyectos/biblioteca-barrio/docs/adr/ADR-001.md` | No cambies `ejercicios/ia/main-generado-por-ia.tf` |
| **ej9** | `clases/clase-05/mis-soluciones/ejercicio-09/respuestas.md`, `clases/clase-05/mis-soluciones/ejercicio-09/solucion.html`, `clases/clase-05/mis-soluciones/README.md`, `clases/clase-05/mis-soluciones/index.html` | No toques las carpetas `ejercicio-05` a `ejercicio-08` |

## 2. Interfaces entre las piezas

**Estructura (el índice del dev ej9 enlaza a estas rutas exactas):**

```
clases/clase-05/mis-soluciones/
  README.md                  índice en Markdown (ej9)
  index.html                 índice gráfico (ej9)
  ejercicio-05/  respuestas.md  solucion.html  main.tf.solucion   (ya existen)
  ejercicio-06/  respuestas.md  solucion.html                     (ya existen)
  ejercicio-07/  respuestas.md  solucion.html                     (ej7)
  ejercicio-08/  respuestas.md  solucion.html                     (ej8)
  ejercicio-09/  respuestas.md  solucion.html                     (ej9)
```

Títulos (el índice los usa tal cual):

| Carpeta | Título |
| --- | --- |
| `ejercicio-05` | Completa el módulo |
| `ejercicio-06` | Un código, dos entornos y su memoria |
| `ejercicio-07` | Tu proyecto como código |
| `ejercicio-08` | Mesa del arquitecto |
| `ejercicio-09` | Exit ticket y preparación para la Clase 6 |

**`respuestas.md`**: la primera línea es `# Ejercicio N · <Título> · Respuestas`. Responde cada paso
con su propio subtítulo `## Paso X` o `## Parte X`. Enlaza a `solucion.html`.

**`solucion.html`** (página gráfica, como `ejercicio-06/solucion.html`, que es la referencia de estilo):

- Un solo archivo, sin scripts externos. Solo se permite cargar fuentes de Google Fonts (Inter y JetBrains Mono).
- Copia los colores de `ejercicio-06/solucion.html`: las variables de `:root`, el tema oscuro con
  `@media (prefers-color-scheme: dark)` y `:root[data-theme="dark"]`, y el botón ◐ (`id="tema"`) que cambia el tema.
- Barra superior fija con el logo «Estud-IA» y enlaces a cada sección.
- Portada con el título del ejercicio y tarjetas de cifras.
- Al menos un diagrama SVG propio del ejercicio y algo interactivo.
- Una sección `id="entrega"` titulada «Para entregar al profe», con todas las respuestas en
  `<pre id="entregable">` y un botón `id="copiar"` que copia ese texto (con `navigator.clipboard` y
  un respaldo con `textarea`).
- A 375 px de ancho no puede haber desplazamiento horizontal: `document.documentElement.scrollWidth`
  debe ser igual a `clientWidth`. Los hijos de cada grid llevan `min-width:0`.
- Sin errores en la consola del navegador.

**Datos reales:** si un paso pide ejecutar algo, ejecútalo y copia la salida verdadera. Nunca inventes
una salida. Si algo no se pudo ejecutar, dilo en la respuesta.

## 3. Restricciones técnicas

- **Terraform en este computador no funciona directo** (el antivirus intercepta la conexión con los
  plugins: `x509: certificate signed by unknown authority`). Ejecútalo dentro de un contenedor.
  En PowerShell, desde la raíz de tu worktree (`$W` es la ruta absoluta del worktree):

  ```powershell
  docker run --rm -v "${W}:/repo" -v /var/run/docker.sock:/var/run/docker.sock `
    -v tfdata-<tu-rol>:/tfdata -e TF_DATA_DIR=/tfdata/infra-local -e TF_INPUT=0 `
    -w /repo/clases/clase-05/infra-local hashicorp/terraform:1.15.7 <argumentos de terraform>
  ```

  Ejemplo: `... hashicorp/terraform:1.15.7 plan -no-color -var-file=proyectos/biblioteca-barrio.tfvars -var-file=entornos/desarrollo.tfvars`
- Para el plan de AWS sin cuenta (necesita bash): `docker run ... -v tfdata-<tu-rol>:/tfdata -e TF_DATA_DIR=/tfdata/aws -w /repo/clases/clase-05/aws-opcional --entrypoint sh hashicorp/terraform:1.15.7 -c "apk add -q bash >/dev/null && bash sin-cuenta/plan-sin-cuenta.sh djescalante pruebas"`
- El puerto de desarrollo es 8081. Prueba con `curl.exe -s -o NUL -w "%{http_code}" http://localhost:8081/`.
- **Al terminar, destruye todo lo que creaste** (`terraform destroy` con los mismos archivos) y deja `docker ps` sin contenedores `biblioteca-barrio-*`.
- No subas estados: `*.tfstate`, `terraform.tfstate.d/` y `plan-sin-cuenta.txt` ya están en `.gitignore`.
- Sin dependencias nuevas. Nada de `npm install` ni `pip install`.
- Commit al terminar, con un mensaje claro en español.
