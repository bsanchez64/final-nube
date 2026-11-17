# 1-preparar.ps1
# Instala Terraform y AWS CLI (si faltan) y sube el proyecto a GitHub.
# Ejecutar UNA vez: clic derecho > Ejecutar con PowerShell

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot
$repo = 'https://github.com/bsanchez64/final-nube.git'

function Recargar-Path {
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
                [Environment]::GetEnvironmentVariable('Path', 'User')
}

function Instalar($comando, $idWinget) {
    if (Get-Command $comando -ErrorAction SilentlyContinue) {
        Write-Host "[OK] $comando ya esta instalado" -ForegroundColor Green
        return
    }
    Write-Host "[..] Instalando $idWinget con winget..." -ForegroundColor Yellow
    winget install --id $idWinget -e --accept-package-agreements --accept-source-agreements
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189) { throw "No se pudo instalar $idWinget" }
    Recargar-Path
}

try {
    Write-Host "=== 1. Herramientas ===" -ForegroundColor Cyan
    Instalar 'terraform' 'Hashicorp.Terraform'
    Instalar 'aws' 'Amazon.AWSCLI'
    Recargar-Path
    terraform version
    aws --version

    Write-Host "`n=== 2. Subir el codigo a GitHub ===" -ForegroundColor Cyan
    if (-not (Test-Path '.git')) {
        git init -b main | Out-Null
        git config user.name  'Brandon Sanchez'
        git config user.email 'bsanchez64@users.noreply.github.com'
        git remote add origin $repo
    }
    git add -A
    git commit -m "Proyecto final: ECS Fargate + ALB + CodePipeline con Terraform" 2>$null | Out-Null
    Write-Host "Si se abre una ventana de GitHub, inicia sesion y autoriza Git." -ForegroundColor Yellow
    git push -u origin main
    if ($LASTEXITCODE -ne 0) { throw 'No se pudo subir a GitHub (git push)' }

    Write-Host "`nListo: herramientas instaladas y codigo en $repo" -ForegroundColor Green
}
catch {
    Write-Host "`nERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host "`nPresiona Enter para cerrar"
