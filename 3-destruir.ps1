# 3-destruir.ps1
# Borra toda la infraestructura principal (deja la conexion de GitHub creada).
# Uso: clic derecho > Ejecutar con PowerShell

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')
$env:AWS_REGION = 'us-east-1'
$env:SPACESHIP_API_KEY = [Environment]::GetEnvironmentVariable('SPACESHIP_API_KEY', 'User')
$env:SPACESHIP_API_SECRET = [Environment]::GetEnvironmentVariable('SPACESHIP_API_SECRET', 'User')

try {
    aws sts get-caller-identity 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { aws login --region us-east-1 }
    aws configure export-credentials --format powershell | Out-String | Invoke-Expression

    $ok = Read-Host 'Esto BORRA toda la infraestructura del proyecto. Escribe SI para continuar'
    if ($ok -eq 'SI') {
        Set-Location 'infra'
        terraform destroy -auto-approve -input=false
    }
}
catch {
    Write-Host "`nERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host "`nPresiona Enter para cerrar"
