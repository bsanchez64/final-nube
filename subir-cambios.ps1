# subir-cambios.ps1
# Hace commit de los cambios de la carpeta y los sube a GitHub (dispara el pipeline).
# Uso: doble clic en subir-cambios.cmd

$ErrorActionPreference = 'Continue'
Set-Location -Path $PSScriptRoot

git status --short
git add -A
$mensaje = Read-Host 'Mensaje del commit (Enter = "Actualiza la pagina")'
if (-not $mensaje) { $mensaje = 'Actualiza la pagina' }
git commit -m $mensaje
git push origin main
if ($LASTEXITCODE -eq 0) {
    Write-Host "`nCambios subidos. El pipeline arranca solo en CodePipeline." -ForegroundColor Green
} else {
    Write-Host "`nERROR al subir a GitHub" -ForegroundColor Red
}
Read-Host "`nPresiona Enter para cerrar"
