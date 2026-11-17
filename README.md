# Proyecto final – Computación en la nube (Grupo 600)

Integrantes: David Salinas, Brandon Sanchez, Daniela Sanchez

Aplicación web en **Amazon ECS Fargate** detrás de un **Application Load Balancer**, con **Auto Scaling**,
despliegue continuo con **AWS CodePipeline** y dominio externo en **Spaceship**. Toda la infraestructura
está en **Terraform**.

```
Dominio (Spaceship) ──CNAME──> ALB (HTTPS) ──> ECS Fargate (2 a 4 tareas)
GitHub ──> CodePipeline: Source -> Build (CodeBuild -> ECR) -> Aprobación manual -> Deploy (ECS rolling)
```

## Estructura

| Ruta | Qué es |
|---|---|
| `app/` | Dockerfile, `index.html` y `entrypoint.sh` (escribe el ID de la tarea y la zona en la página) |
| `buildspec.yml` | Pasos de CodeBuild: construir imagen, subir a ECR con tag único, generar `imagedefinitions.json` |
| `infra/conexion/` | Conexión de AWS con GitHub. Se crea una vez y se autoriza en la consola |
| `infra/` | VPC, ECR, ECS, ALB, Auto Scaling, CodeBuild, CodePipeline, certificado HTTPS y DNS en Spaceship |

## Forma rápida (Windows)

Clic derecho sobre cada script → **Ejecutar con PowerShell**:

1. `1-preparar.ps1`: instala Terraform y AWS CLI con winget y sube el código a GitHub (solo la primera vez).
2. `2-desplegar.ps1`: inicia sesión en AWS, crea la conexión de GitHub y ejecuta `terraform apply` de todo.
3. `3-destruir.ps1`: ejecuta `terraform destroy` para no generar costos.

## Requisitos en el PC

- Terraform 1.5 o superior
- AWS CLI v2 con sesión iniciada (`aws login` o `aws configure`)
- Windows PowerShell (viene con Windows)

## Primera vez (solo una vez)

```powershell
cd infra\conexion
terraform init
terraform apply
```

Después, en la consola de AWS: **Herramientas para desarrolladores → Configuración → Conexiones →
github-final-nube → Actualizar conexión pendiente** y autorizar GitHub.

## Desplegar todo

```powershell
# Credenciales de Spaceship (API Manager) en la sesión de PowerShell
$env:SPACESHIP_API_KEY    = "..."
$env:SPACESHIP_API_SECRET = "..."

cd infra
copy terraform.tfvars.example terraform.tfvars   # y llenar los valores
terraform init
terraform apply
```

Al terminar, Terraform muestra `url_app`. El pipeline arranca solo: se aprueba en la etapa
**Aprobacion** y se despliega la app.

## Prueba del pipeline

1. Cambiar `Versión 1` por `Versión 2` en `app/index.html`, hacer commit y push a `main`.
2. CodePipeline detecta el cambio, construye la imagen y la sube a ECR.
3. Se detiene en **Aprobacion** hasta que alguien apruebe.
4. Se despliega en ECS con rolling update y el cambio aparece en el dominio.

## Borrar todo

```powershell
cd infra
terraform destroy
```

La conexión de GitHub (`infra/conexion`) se deja creada para no tener que autorizarla otra vez.
