# Estud-IA · Arquitectura en la nube · Nivel intermedio

Repositorio de trabajo del curso **Capa 2 · Arquitectura en la nube, nivel intermedio** del programa Estud-IA. Cada clase tiene su propia carpeta con la guía del estudiante, el laboratorio y las plantillas que se usan ese día.

**No necesitas experiencia previa con Docker.** Las clases van paso a paso: primero lo hace el profesor, luego lo haces con él y después en tu proyecto.

## Clases

| Clase | Semana | Tema | Carpeta |
|---|---|---|---|
| 1 | 1 | Comunidad, pacto y repaso del nivel básico | En clase |
| 2 | 1 | Del negocio a la infraestructura: DDD, draft de arquitectura y atributos de calidad | En clase |
| 3 | 2 | Del draft al contenedor: Docker paso a paso | [`clases/clase-03`](clases/clase-03/README.md) |
| 4 | 2 | Integración continua con GitHub Actions | [`clases/clase-04`](clases/clase-04/README.md) |
| 5 | 3 | Infraestructura como código y entornos con Terraform | [`clases/clase-05`](clases/clase-05/README.md) |
| 6 | 3 | Actualización, salud y reversión con Kubernetes (minikube) | [`clases/clase-06`](clases/clase-06/README.md) |
| 7 | 4 | Conectividad, acceso y exposición: zonas de red, balanceador, WAF y diagnóstico | [`clases/clase-07`](clases/clase-07/README.md) |
| 8 | 4 | Telemetría, alertas y respuesta a incidentes: registros, métricas, alertas y runbooks | [`clases/clase-08`](clases/clase-08/README.md) |
| 9 | 5 | Auditoría, reproducibilidad y portafolio: entrada limpia, lista de chequeo, de la afirmación a la prueba y ensayo de defensa | [`clases/clase-09`](clases/clase-09/README.md) |
| 9 (v2) | 5 | Auditoría y reproducibilidad **solo con material de clase**: tres entregas del curso auditadas en equipo, corrección comprobada e informe de sala | [`clases/clase-09-v2`](clases/clase-09-v2/README.md) |
| 10 | 5 | Del commit a producción: entrega continua, GitOps con Argo CD y cierre del curso | [`clases/clase-10`](clases/clase-10/README.md) |

## Talleres

| Taller | Duración | Tema | Carpeta |
|---|---|---|---|
| Startup en 3 horas | 3 h | App completa en plataformas administradas: Vercel, Render, Supabase y GitHub Actions | [`talleres/startup-3h`](talleres/startup-3h/README.md) |

## ¿No tienes proyecto propio?

En [`proyectos/`](proyectos/README.md) hay tres proyectos de práctica para elegir y usar en las clases: **Mercado Raíces** (Python), **BiciBarrio** (Node.js) y **Biblioteca La Esquina** (sitio estático). Cada uno tiene un negocio, una regla, pruebas y un Dockerfile.

## Cómo está organizado

```
clases/
  clase-03/
    README.md          guía del estudiante y ejercicios de la clase
    villa-nube/        el laboratorio tal como queda al final de esa clase
  clase-04/
    README.md          guía del estudiante de la Clase 4
    villa-nube/        lo de la Clase 3 + pruebas automáticas (ci/, fallas-ci/)
  clase-05/
    README.md          guía del estudiante de la Clase 5
    01-hola-terraform/ primer Terraform, sin Docker ni nube
    infra-local/       Villa Nube y los proyectos de práctica como código (Terraform + Docker)
    ejercicios/        planes guardados, plantilla, estado de ejemplo y código de la IA
    aws-opcional/      lo mismo en AWS, para quien tiene cuenta
    adr/               plantilla y ejemplo de registro de decisiones
  clase-06/
    README.md          guía del estudiante de la Clase 6
    villa-nube/        la API con cuatro versiones para practicar (1.0.0, 1.1.0, 1.2.0, 2.0.0)
    k8s/               la base de datos y la API en Kubernetes
    scripts/           instalación, imágenes, observar, despliegue con reversión y ensayo completo
    ejercicios/        completar, sondas, canary, blue-green, el agente de IA y salidas guardadas
    proyectos/         los proyectos de práctica en Kubernetes y la plantilla para el tuyo
  clase-07/
    README.md          guía del estudiante de la Clase 7
    villa-nube/        la API estable (1.0.0): hoy cambia el camino, no la aplicación
    laboratorio/       tres zonas de red con borde (WAF), balanceador y base de datos; la versión de afán y las fallas
    scripts/           recorrido, fronteras, exposición, tres preguntas, WAF, capas y el ensayo completo
    ejercicios/        la propuesta de la IA, el ejercicio para completar y las salidas guardadas
    proyectos/         los proyectos de práctica detrás de un borde y la plantilla para el tuyo
    aws-opcional/      la misma red en AWS con Terraform: VPC, grupos de seguridad, ALB y WAF
  clase-08/
    README.md          guía del estudiante de la Clase 8
    villa-nube/        la API 1.0.0 con registros JSON, /metrics y trazas opcionales
    laboratorio/       balanceador con request_id, Prometheus con sus alertas, trazas (opcional) e incidentes
    scripts/           seguir una petición, registros, tráfico, métricas, alertas, incidentes y los ensayos
    runbooks/          los runbooks de Villa Nube
    ejercicios/        el incidente del martes, alertas ruidosas, la propuesta de la IA y las salidas guardadas
    proyectos/         los proyectos de práctica detrás de un borde que escribe JSON, y código de nivel 2
    aws-opcional/      lo mismo en AWS con Terraform: CloudWatch Logs, filtros de métrica, alarmas y SNS
  clase-09/
    README.md          guía del estudiante de la Clase 9
    lista-de-chequeo.md  los nueve puntos de la auditoría
    caso-mercado/      Mercado Raíces empaquetado con dos README: uno que falla y otro que se reconstruye
    scripts/           entrada limpia, revisión estática (auditar.sh) y el ensayo completo
    ejercicios/        de la afirmación a la prueba, la propuesta de la IA y las salidas guardadas
    plantillas/        acta de auditoría, portafolio y pauta del ensayo de defensa
    ejemplos/          un portafolio resuelto (Mercado Raíces)
  clase-09-v2/
    README.md          Clase 9, versión 2: la auditoría solo con material de clase
    casos/             tres entregas con defectos a propósito: BiciBarrio, Biblioteca La Esquina y Mercado (Cosecha)
    caso-mercado/      el caso del profesor (README A y B), igual que en la versión 1
    plantillas/        acta de auditoría del equipo e informe de sala
  clase-10/
    README.md          guía del estudiante de la Clase 10
    plantilla-entrega/ lo que se convierte en TU repositorio de entrega: base, entornos y workflows de promoción
    argocd/            el instalador de Argo CD (versión fija) y la plantilla de las dos aplicaciones
    scripts/           crear tu repositorio, conectar, estado, esperar, probar, abrir Argo CD y el ensayo completo
    ejercicios/        el cambio del viernes, la Mesa del arquitecto y las salidas guardadas
    plantillas/        tu mapa del curso (el cierre)
    ejemplos/          un registro de promociones y un mapa del curso resueltos
    adr/               el ejemplo ADR-005: cómo llega un cambio a producción
.github/workflows/     los workflows de GitHub Actions (Clase 4 en adelante)
proyectos/             proyectos de práctica para quien no tiene uno propio
.devcontainer/         entorno de GitHub Codespaces para todo el curso (Docker, Terraform, minikube y kubectl)
docs/                  guías de apoyo (Codespaces, minikube, Kubernetes, redes, observabilidad, reproducibilidad, entrega continua y GitOps)
```

Cada carpeta de clase es **completa y funciona sola**: si te atrasas o faltaste, entra a la carpeta de la clase y arranca desde ahí. El laboratorio de una clase parte del de la anterior y le agrega una capa (contenedor, integración continua, despliegue, infraestructura como código, red y observación).

## Empezar

1. Instala [Docker Desktop](https://www.docker.com/products/docker-desktop/) y ábrelo. En una terminal (en Windows, Git Bash) escribe `docker run hello-world`: debe aparecer «Hello from Docker!».
2. Descarga el repositorio y entra a la carpeta de la clase:

```bash
git clone https://github.com/dlemusg/Estud-IA-Nube-Int.git estudia-nube
cd estudia-nube/clases/clase-03/villa-nube
```

3. Para recibir las carpetas de las clases siguientes, en la carpeta `estudia-nube` escribe `git pull`.

**¿No puedes instalar Docker?** Usa GitHub Codespaces: un editor en el navegador que ya trae Docker, Terraform y minikube. Haz primero tu **fork** y crea el codespace desde él, con máquina de 2 núcleos. Paso a paso en la [guía de Codespaces](docs/guia-codespaces.md).

## El caso: Villa Nube

Villa Nube es una alcaldía ficticia. Su **API de Trámites** permite que un ciudadano radique una solicitud de certificado de residencia y la consulte. Es el caso que modelamos en la Clase 2 y el laboratorio de todo el curso. No tiene datos reales.

> Material de apoyo generado con asistencia de IA y revisado por el profesor del curso.
