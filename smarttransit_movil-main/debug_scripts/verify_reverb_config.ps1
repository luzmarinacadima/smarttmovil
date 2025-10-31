# Script para verificar y corregir la configuración de Laravel Reverb
Write-Host "=== Verificando configuración de Laravel Reverb ===" -ForegroundColor Green

$laravelPath = "C:\Users\tengo\OneDrive\Documentos\amarina\Taller de Grado\backend\smarttransit"
cd $laravelPath

Write-Host "1. Configuración actual de Reverb:" -ForegroundColor Yellow
php artisan config:show reverb

Write-Host "`n2. Configuración actual de Broadcasting:" -ForegroundColor Yellow
php artisan config:show broadcasting

Write-Host "`n3. Variables de entorno relevantes:" -ForegroundColor Yellow
Write-Host "REVERB_APP_ID: $((Get-Content .env | Select-String "REVERB_APP_ID").Line)" -ForegroundColor Cyan
Write-Host "REVERB_APP_KEY: $((Get-Content .env | Select-String "REVERB_APP_KEY").Line)" -ForegroundColor Cyan
Write-Host "REVERB_APP_SECRET: $((Get-Content .env | Select-String "REVERB_APP_SECRET").Line)" -ForegroundColor Cyan
Write-Host "REVERB_HOST: $((Get-Content .env | Select-String "REVERB_HOST").Line)" -ForegroundColor Cyan
Write-Host "REVERB_PORT: $((Get-Content .env | Select-String "REVERB_PORT").Line)" -ForegroundColor Cyan
Write-Host "REVERB_SCHEME: $((Get-Content .env | Select-String "REVERB_SCHEME").Line)" -ForegroundColor Cyan

Write-Host "`n4. Verificando si la configuración usa HTTPS (debería ser HTTP para desarrollo):" -ForegroundColor Yellow
$reverbConfig = php artisan config:show reverb --json | ConvertFrom-Json
$useTLS = $reverbConfig.apps.local.'use_tls'
$scheme = $reverbConfig.apps.local.scheme

Write-Host "use_tls: $useTLS" -ForegroundColor Cyan
Write-Host "scheme: $scheme" -ForegroundColor Cyan

if ($useTLS -eq $true -or $scheme -eq "https") {
    Write-Host "`nADVERTENCIA: Reverb está configurado para usar HTTPS/TLS" -ForegroundColor Red
    Write-Host "Para desarrollo local, se recomienda usar HTTP (sin TLS)" -ForegroundColor Yellow
    Write-Host "Para corregir esto, actualiza tu archivo .env:" -ForegroundColor Yellow
    Write-Host "REVERB_SCHEME=http" -ForegroundColor Cyan
    Write-Host "Y asegúrate de que use_tls esté en false en config/reverb.php" -ForegroundColor Cyan
} else {
    Write-Host "`nConfiguración correcta para desarrollo local (HTTP sin TLS)" -ForegroundColor Green
}

Write-Host "`n5. URL de WebSocket que debe usar Flutter:" -ForegroundColor Yellow
$host = $reverbConfig.apps.local.host
$port = $reverbConfig.apps.local.port
$appKey = $reverbConfig.apps.local.key
$wsScheme = if ($useTLS -eq $true) { "wss" } else { "ws" }

Write-Host "WebSocket URL: ${wsScheme}://${host}:${port}/app/${appKey}" -ForegroundColor Cyan
Write-Host "Esta URL debe coincidir con la configuración en Flutter" -ForegroundColor Yellow
