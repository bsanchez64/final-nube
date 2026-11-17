# reparar-conexion.ps1
# Recrea la conexion de GitHub (por si se autorizo con la cuenta equivocada),
# actualiza el pipeline con la conexion nueva y lo vuelve a ejecutar.
# Uso: doble clic en reparar-conexion.cmd

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User')
$env:AWS_REGION = 'us-east-1'
$env:SPACESHIP_API_KEY = [Environment]::GetEnvironmentVariable('SPACESHIP_API_KEY', 'User')
$env:SPACESHIP_API_SECRET = [Environment]::GetEnvironmentVariable('SPACESHIP_API_SECRET', 'User')

function Paso($texto) { Write-Host "`n=== $texto ===" -ForegroundColor Cyan }
function Ejecutar([scriptblock]$bloque) {
    & $bloque
    if ($LASTEXITCODE -ne 0) { throw "El comando fallo (codigo $LASTEXITCODE)" }
}

try {
    Paso '1. Sesion de AWS'
    aws sts get-caller-identity 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Ejecutar { aws login --region us-east-1 } }
    aws configure set credential_process 'aws configure export-credentials --profile default --format process' --profile terraform
    aws configure set region us-east-1 --profile terraform
    $env:AWS_PROFILE = 'terraform'

    Paso '2. Recrear la conexion de GitHub'
    Push-Location 'infra\conexion'
    Ejecutar { terraform init -input=false }
    Ejecutar { terraform apply -auto-approve -input=false -replace='aws_codestarconnections_connection.github' }
    Pop-Location

    Write-Host 'La conexion nueva esta PENDIENTE. Autorizala con la cuenta bsanchez64:' -ForegroundColor Yellow
    Write-Host '  github-final-nube > Actualizar conexion pendiente > Instalar una aplicacion nueva'
    Write-Host '  > bsanchez64 > Only select repositories: final-nube > Install > Conectar'
    Start-Process 'https://us-east-1.console.aws.amazon.com/codesuite/settings/connections?region=us-east-1'
    Read-Host 'Cuando diga "Disponible", presiona Enter para seguir'

    Paso '3. Actualizar el pipeline con la conexion nueva'
    Set-Location 'infra'
    Ejecutar { terraform init -input=false }
    Ejecutar { terraform apply -auto-approve -input=false }

    Paso '4. Ejecutar el pipeline'
    Ejecutar { aws codepipeline start-pipeline-execution --name final-nube-pipeline --query pipelineExecutionId --output text }
    Write-Host "`nListo. Ve a CodePipeline: Source y Build deben quedar en verde y luego apruebas." -ForegroundColor Green
}
catch {
    Write-Host "`nERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Read-Host "`nPresiona Enter para cerrar"
