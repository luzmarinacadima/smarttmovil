# Script de diagnóstico del backend SmartTransit
# File: debug_scripts/backend_diagnostics.ps1

Write-Host "🔍 ============ DIAGNÓSTICO BACKEND SMARTTRANSIT ============" -ForegroundColor Cyan
Write-Host "🕐 Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray

$backend_host = "208.68.39.86"
$api_port = "80"
$reverb_port = "8080"

# 1. Test conectividad básica
Write-Host "`n📡 1. TESTING CONECTIVIDAD BÁSICA..." -ForegroundColor Yellow

# Test ping al servidor
Write-Host "📡 Testing ping al servidor..." -ForegroundColor Gray
try {
    $ping = Test-Connection -ComputerName $backend_host -Count 2 -Quiet
    if ($ping) {
        Write-Host "✅ Ping exitoso a $backend_host" -ForegroundColor Green
    } else {
        Write-Host "❌ Ping falló a $backend_host" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Error en ping: $_" -ForegroundColor Red
}

# Test puerto HTTP (80)
Write-Host "📡 Testing puerto HTTP ($api_port)..." -ForegroundColor Gray
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $connect = $tcpClient.ConnectAsync($backend_host, $api_port)
    $wait = $connect.Wait(5000)
    if ($wait -and $connect.Result) {
        Write-Host "✅ Puerto $api_port está abierto" -ForegroundColor Green
    } else {
        Write-Host "❌ Puerto $api_port no responde" -ForegroundColor Red
    }
    $tcpClient.Close()
} catch {
    Write-Host "❌ Error testing puerto $api_port : $_" -ForegroundColor Red
}
}

# Test puerto Reverb (8080)
Write-Host "📡 Testing puerto Reverb ($reverb_port)..." -ForegroundColor Gray
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $connect = $tcpClient.ConnectAsync($backend_host, $reverb_port)
    $wait = $connect.Wait(5000)
    if ($wait -and $connect.Result) {
        Write-Host "✅ Puerto Reverb $reverb_port está abierto" -ForegroundColor Green
    } else {
        Write-Host "❌ Puerto Reverb $reverb_port no responde" -ForegroundColor Red
        Write-Host "🔧 Verifica que Laravel Reverb esté corriendo: php artisan reverb:start" -ForegroundColor Yellow
    }
    $tcpClient.Close()
} catch {
    Write-Host "❌ Error testing puerto Reverb $reverb_port : $_" -ForegroundColor Red
}
}

# 2. Test endpoints API
Write-Host "`n🌐 2. TESTING API ENDPOINTS..." -ForegroundColor Yellow

# Test endpoint health (si existe)
Write-Host "🌐 Testing endpoint /api/health..." -ForegroundColor Gray
try {
    $response = Invoke-WebRequest -Uri "http://$backend_host/api/health" -Method GET -TimeoutSec 10 -ErrorAction Stop
    Write-Host "✅ Health endpoint: $($response.StatusCode) - $($response.Content)" -ForegroundColor Green
} catch {
    Write-Host "❌ Health endpoint error: $_" -ForegroundColor Red
}

# Test endpoint principal
Write-Host "🌐 Testing endpoint base /api..." -ForegroundColor Gray
try {
    $response = Invoke-WebRequest -Uri "http://$backend_host/api" -Method GET -TimeoutSec 10 -ErrorAction Stop
    Write-Host "✅ API base: $($response.StatusCode)" -ForegroundColor Green
} catch {
    Write-Host "❌ API base error: $_" -ForegroundColor Red
}

# 3. Test WebSocket upgrade
Write-Host "`n🔌 3. TESTING WEBSOCKET..." -ForegroundColor Yellow

Write-Host "🔌 Testing WebSocket upgrade para Reverb..." -ForegroundColor Gray
try {
    # Crear headers para WebSocket upgrade
    $headers = @{
        'Upgrade' = 'websocket'
        'Connection' = 'Upgrade'
        'Sec-WebSocket-Key' = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes('test-key'))
        'Sec-WebSocket-Version' = '13'
    }
    
    $wsUrl = "http://$backend_host`:$reverb_port/app/smarttransitKey123"
    Write-Host "🔌 URL: $wsUrl" -ForegroundColor Gray
    
    $response = Invoke-WebRequest -Uri $wsUrl -Headers $headers -Method GET -TimeoutSec 10 -ErrorAction Stop
    
    if ($response.StatusCode -eq 101) {
        Write-Host "✅ WebSocket upgrade exitoso (101 Switching Protocols)" -ForegroundColor Green
    } else {
        Write-Host "⚠️ WebSocket response: $($response.StatusCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ WebSocket upgrade error: $_" -ForegroundColor Red
    Write-Host "🔧 Posibles causas:" -ForegroundColor Yellow
    Write-Host "   - Laravel Reverb no está corriendo" -ForegroundColor Gray
    Write-Host "   - Configuración incorrecta en .env del backend" -ForegroundColor Gray
    Write-Host "   - Puerto 8080 bloqueado por firewall" -ForegroundColor Gray
}

# 4. Información del sistema
Write-Host "`n💻 4. INFORMACIÓN DEL SISTEMA..." -ForegroundColor Yellow

Write-Host "💻 Información de red local:" -ForegroundColor Gray
try {
    $networkInfo = Get-NetIPConfiguration | Where-Object { $_.InterfaceAlias -like "*Wi-Fi*" -or $_.InterfaceAlias -like "*Ethernet*" } | Select-Object -First 1
    if ($networkInfo) {
        Write-Host "   - Interface: $($networkInfo.InterfaceAlias)" -ForegroundColor Gray
        Write-Host "   - IP Local: $($networkInfo.IPv4Address.IPAddress)" -ForegroundColor Gray
    }
} catch {
    Write-Host "❌ Error obteniendo info de red: $_" -ForegroundColor Red
}

# 5. Comandos de diagnóstico adicionales
Write-Host "`n🔧 5. COMANDOS DE DIAGNÓSTICO ADICIONALES..." -ForegroundColor Yellow

Write-Host "🔧 Para diagnosticar más a fondo:" -ForegroundColor Gray
Write-Host "   1. En el servidor, verificar procesos:" -ForegroundColor Gray
Write-Host "      sudo netstat -tlnp | grep :8080" -ForegroundColor Cyan
Write-Host "      sudo netstat -tlnp | grep :80" -ForegroundColor Cyan
Write-Host ""
Write-Host "   2. Verificar logs de Laravel:" -ForegroundColor Gray
Write-Host "      tail -f storage/logs/laravel.log" -ForegroundColor Cyan
Write-Host ""
Write-Host "   3. Iniciar/reiniciar Reverb:" -ForegroundColor Gray
Write-Host "      php artisan reverb:start --host=0.0.0.0 --port=8080" -ForegroundColor Cyan
Write-Host ""
Write-Host "   4. Verificar configuración de Reverb (.env):" -ForegroundColor Gray
Write-Host "      REVERB_APP_ID=smarttransit" -ForegroundColor Cyan
Write-Host "      REVERB_APP_KEY=smarttransitKey123" -ForegroundColor Cyan
Write-Host "      REVERB_APP_SECRET=smarttransitSecret123" -ForegroundColor Cyan
Write-Host "      REVERB_HOST=0.0.0.0" -ForegroundColor Cyan
Write-Host "      REVERB_PORT=8080" -ForegroundColor Cyan

Write-Host "`n🔍 ============ FIN DIAGNÓSTICO BACKEND ============" -ForegroundColor Cyan
Write-Host "Presiona cualquier tecla para continuar..."
Read-Host
