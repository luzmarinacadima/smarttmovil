# Script para iniciar Laravel Reverb con la configuración correcta
Write-Host "=== Iniciando Laravel Reverb con configuración correcta ===" -ForegroundColor Green

Write-Host "1. Verificando configuración actual de Reverb..." -ForegroundColor Yellow
cd "C:\Users\tengo\OneDrive\Documentos\amarina\Taller de Grado\backend\smarttransit"
php artisan config:show reverb

Write-Host "`n2. Verificando si el puerto 6001 está disponible..." -ForegroundColor Yellow
$portCheck = netstat -an | Select-String ":6001"
if ($portCheck) {
    Write-Host "Puerto 6001 está en uso:" -ForegroundColor Red
    Write-Host $portCheck -ForegroundColor Red
    Write-Host "Terminando procesos que usan el puerto 6001..." -ForegroundColor Yellow
    $processes = Get-NetTCPConnection -LocalPort 6001 -ErrorAction SilentlyContinue
    foreach ($process in $processes) {
        Stop-Process -Id $process.OwningProcess -Force -ErrorAction SilentlyContinue
    }
} else {
    Write-Host "Puerto 6001 está disponible." -ForegroundColor Green
}

Write-Host "`n3. Iniciando Reverb en puerto 6001 con host 0.0.0.0..." -ForegroundColor Yellow
Write-Host "Comando: php artisan reverb:start --host=0.0.0.0 --port=6001" -ForegroundColor Cyan
Write-Host "Nota: Reverb se iniciará en HTTP (no HTTPS) en el puerto 6001" -ForegroundColor Yellow
Write-Host "URL de WebSocket: ws://192.168.100.7:6001/app/base64:GGKlayfGQze/glm6TJRzHtRzKzP9TmI4Cg7eWOm6IXI=" -ForegroundColor Cyan
Write-Host "`nPresiona Ctrl+C para detener Reverb`n" -ForegroundColor Yellow

php artisan reverb:start --host=0.0.0.0 --port=6001
