Write-Host "DIAGNOSTICO BACKEND SMARTTRANSIT" -ForegroundColor Cyan

$backend_host = "208.68.39.86"

Write-Host "Testing ping..." -ForegroundColor Yellow
$ping = Test-Connection -ComputerName $backend_host -Count 2 -Quiet
if ($ping) {
    Write-Host "Ping OK" -ForegroundColor Green
} else {
    Write-Host "Ping FAILED" -ForegroundColor Red
}

Write-Host "Testing puerto 80..." -ForegroundColor Yellow
$httpTest = Test-NetConnection -ComputerName $backend_host -Port 80 -WarningAction SilentlyContinue
if ($httpTest.TcpTestSucceeded) {
    Write-Host "Puerto 80 OK" -ForegroundColor Green
} else {
    Write-Host "Puerto 80 FAILED" -ForegroundColor Red
}

Write-Host "Testing puerto 8080 (Reverb)..." -ForegroundColor Yellow
$reverbTest = Test-NetConnection -ComputerName $backend_host -Port 8080 -WarningAction SilentlyContinue
if ($reverbTest.TcpTestSucceeded) {
    Write-Host "Puerto 8080 OK - Reverb responde" -ForegroundColor Green
} else {
    Write-Host "Puerto 8080 FAILED - Reverb NO responde" -ForegroundColor Red
    Write-Host "PROBLEMA ENCONTRADO: Laravel Reverb no esta corriendo" -ForegroundColor Yellow
}

Write-Host "Testing API..." -ForegroundColor Yellow
try {
    $apiResponse = Invoke-WebRequest -Uri "http://$backend_host/api" -TimeoutSec 10
    Write-Host "API OK - Status $($apiResponse.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "API FAILED" -ForegroundColor Red
}

Write-Host ""
Write-Host "SOLUCION: En el servidor ejecutar:" -ForegroundColor Yellow
Write-Host "php artisan reverb:start --host=0.0.0.0 --port=8080" -ForegroundColor Cyan

Read-Host "Presiona Enter para continuar"
