# Crea o borra un registro CNAME en Spaceship usando su API.
# Lo llama Terraform (dns.tf) en el apply y en el destroy.
# Necesita las variables de entorno SPACESHIP_API_KEY y SPACESHIP_API_SECRET.

param(
    [Parameter(Mandatory = $true)][ValidateSet('guardar', 'borrar')][string]$Accion,
    [Parameter(Mandatory = $true)][string]$Dominio,
    [Parameter(Mandatory = $true)][string]$Nombre,
    [Parameter(Mandatory = $true)][string]$Destino,
    [int]$Ttl = 300
)

$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not $env:SPACESHIP_API_KEY -or -not $env:SPACESHIP_API_SECRET) {
    throw 'Faltan las variables de entorno SPACESHIP_API_KEY y SPACESHIP_API_SECRET'
}

$headers = @{
    'X-API-Key'    = $env:SPACESHIP_API_KEY
    'X-API-Secret' = $env:SPACESHIP_API_SECRET
}

$registro = [ordered]@{
    type  = 'CNAME'
    name  = $Nombre
    cname = $Destino.TrimEnd('.')
    ttl   = $Ttl
}

$uri = "https://spaceship.dev/api/v1/dns/records/$Dominio"

if ($Accion -eq 'guardar') {
    $body = [ordered]@{ force = $true; items = @($registro) } | ConvertTo-Json -Depth 5
    Invoke-RestMethod -Method Put -Uri $uri -Headers $headers -ContentType 'application/json' -Body $body | Out-Null
    Write-Host "CNAME creado: $Nombre.$Dominio -> $($registro.cname)"
}
else {
    $body = ConvertTo-Json -InputObject @($registro) -Depth 5
    try {
        Invoke-RestMethod -Method Delete -Uri $uri -Headers $headers -ContentType 'application/json' -Body $body | Out-Null
        Write-Host "CNAME borrado: $Nombre.$Dominio"
    }
    catch {
        Write-Warning "No se pudo borrar $Nombre.$Dominio (puede que ya no exista): $($_.Exception.Message)"
    }
}
