# 2-desplegar.ps1
# Crea TODA la infraestructura con Terraform.
# Uso: clic derecho > Ejecutar con PowerShell

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')
$env:AWS_REGION = 'us-east-1'

function Paso($texto) { Write-Host "`n=== $texto ===" -ForegroundColor Cyan }

function Ejecutar([scriptblock]$bloque) {
    & $bloque
    if ($LASTEXITCODE -ne 0) { throw "El comando fallo (codigo $LASTEXITCODE)" }
}

try {
    # ---------- 1. Sesion de AWS ----------
    Paso '1. Sesion de AWS'
    aws sts get-caller-identity 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host 'Se abrira el navegador para iniciar sesion en AWS.' -ForegroundColor Yellow
        Ejecutar { aws login --region us-east-1 }
    }
    # Pasa la sesion a variables de entorno para que Terraform la use
    aws configure export-credentials --format powershell | Out-String | Invoke-Expression
    Ejecutar { aws sts get-caller-identity --query Account --output text }

    # ---------- 2. Credenciales de Spaceship ----------
    Paso '2. API de Spaceship'
    if (-not $env:SPACESHIP_API_KEY) { $env:SPACESHIP_API_KEY = [Environment]::GetEnvironmentVariable('SPACESHIP_API_KEY', 'User') }
    if (-not $env:SPACESHIP_API_SECRET) { $env:SPACESHIP_API_SECRET = [Environment]::GetEnvironmentVariable('SPACESHIP_API_SECRET', 'User') }
    if (-not $env:SPACESHIP_API_KEY -or -not $env:SPACESHIP_API_SECRET) {
        $env:SPACESHIP_API_KEY = Read-Host 'Pega la API key de Spaceship'
        $seguro = Read-Host 'Pega el API secret de Spaceship' -AsSecureString
        $env:SPACESHIP_API_SECRET = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
            [Runtime.InteropServices.Marshal]::SecureStringToBSTR($seguro))
        # Se guardan en las variables de usuario de Windows para no pedirlas otra vez
        [Environment]::SetEnvironmentVariable('SPACESHIP_API_KEY', $env:SPACESHIP_API_KEY, 'User')
        [Environment]::SetEnvironmentVariable('SPACESHIP_API_SECRET', $env:SPACESHIP_API_SECRET, 'User')
    }
    Write-Host '[OK] Credenciales de Spaceship cargadas' -ForegroundColor Green

    # ---------- 3. Conexion con GitHub (solo la primera vez) ----------
    Paso '3. Conexion con GitHub'
    Push-Location 'infra\conexion'
    Ejecutar { terraform init -input=false }
    Ejecutar { terraform apply -auto-approve -input=false }
    $estado = terraform output -raw estado
    Pop-Location

    if ($estado -ne 'AVAILABLE') {
        Write-Host 'La conexion esta PENDIENTE. Hay que autorizarla una sola vez:' -ForegroundColor Yellow
        Write-Host '  Consola de AWS > Herramientas para desarrolladores > Configuracion > Conexiones'
        Write-Host '  > github-final-nube > Actualizar conexion pendiente > autorizar GitHub'
        Start-Process 'https://us-east-1.console.aws.amazon.com/codesuite/settings/connections?region=us-east-1'
        Read-Host 'Cuando diga "Disponible", presiona Enter para seguir'
    }
    else {
        Write-Host '[OK] Conexion con GitHub disponible' -ForegroundColor Green
    }

    # ---------- 4. Infraestructura principal ----------
    Paso '4. Infraestructura (VPC, ECR, ECS, ALB, Auto Scaling, CodePipeline, DNS)'
    Set-Location 'infra'
    if (-not (Test-Path 'terraform.tfvars')) {
        @(
            'github_repo = "bsanchez64/final-nube"'
            'dominio     = "cheesecake.lat"'
            'subdominio  = "nube"'
            'usar_https  = true'
        ) | Set-Content -Path 'terraform.tfvars' -Encoding ASCII
    }
    Ejecutar { terraform init -input=false }
    Ejecutar { terraform apply -auto-approve -input=false }

    Paso 'Listo'
    terraform output
    Write-Host "`nEl pipeline arranca solo. Ve a CodePipeline, aprueba la etapa 'Aprobacion' y abre la URL." -ForegroundColor Green
}
catch {
    Write-Host "`nERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host "`nPresiona Enter para cerrar"
