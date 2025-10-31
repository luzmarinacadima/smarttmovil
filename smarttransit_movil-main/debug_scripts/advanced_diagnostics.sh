#!/bin/bash

echo "=== SmartTransit - Diagnóstico Avanzado y Soluciones ==="

# 1. Información del sistema
echo "1. INFORMACIÓN DEL SISTEMA:"
echo "Ubuntu version: $(lsb_release -d)"
echo "PHP version: $(php -v | head -1)"
echo "cURL version: $(curl --version | head -1)"
echo ""

# 2. Verificar soporte de protocolos en cURL
echo "2. PROTOCOLOS SOPORTADOS POR cURL:"
curl --version | grep -i protocols
echo ""

# 3. Verificar extensiones PHP
echo "3. EXTENSIONES PHP RELEVANTES:"
php -m | grep -E "(curl|sockets|pcntl|posix|redis)"
echo ""

# 4. Estado actual de servicios
echo "4. ESTADO ACTUAL DE SERVICIOS:"
sudo supervisorctl status
echo ""

# 5. Verificar puertos
echo "5. PUERTOS EN USO:"
netstat -tlnp | grep -E "(8080|6379|3306|80|443)"
echo ""

# 6. Logs más recientes
echo "6. ERRORES RECIENTES EN LOGS:"
echo "=== Queue Worker Log (últimas 10 líneas) ==="
sudo tail -10 /var/www/smarttransit/storage/logs/queue-worker.log 2>/dev/null || echo "No existe queue-worker.log"
echo ""

echo "=== Laravel Log (últimas 5 líneas) ==="
sudo tail -5 /var/www/smarttransit/storage/logs/laravel-*.log 2>/dev/null | head -20 || echo "No existen logs de Laravel"
echo ""

# 7. Probar diferentes configuraciones
echo "7. PROBANDO CONFIGURACIONES ALTERNATIVAS:"

cd /var/www/smarttransit

# Backup del .env actual
sudo cp .env .env.backup-$(date +%Y%m%d_%H%M%S)

echo "7.1 Probando con BROADCAST_DRIVER=log (para debugging):"
sudo sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=log/' .env
php artisan config:clear
echo "Ejecutando test de queue worker con logging..."
timeout 10s php artisan queue:work --verbose --once || echo "Queue worker falló con log driver"
echo ""

echo "7.2 Probando con BROADCAST_DRIVER=redis (si Redis está disponible):"
sudo sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=redis/' .env
php artisan config:clear
echo "Ejecutando test de queue worker con Redis..."
timeout 10s php artisan queue:work --verbose --once || echo "Queue worker falló con Redis driver"
echo ""

echo "7.3 Volviendo a configuración Reverb con HTTP:"
sudo sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=reverb/' .env
sudo sed -i 's/REVERB_SCHEME=.*/REVERB_SCHEME=http/' .env
php artisan config:clear
echo "Ejecutando test de queue worker con Reverb HTTP..."
timeout 15s php artisan queue:work --verbose --once || echo "Queue worker falló con Reverb HTTP"
echo ""

# 8. Verificar conectividad a Reverb
echo "8. VERIFICANDO CONECTIVIDAD A REVERB:"
echo "Probando conexión HTTP a Reverb..."
curl -s -m 5 "http://208.68.39.86:8080/" || echo "No se pudo conectar a Reverb por HTTP"
echo ""

# 9. Información de libcurl detallada
echo "9. INFORMACIÓN DETALLADA DE LIBCURL:"
php -r "print_r(curl_version());" | grep -E "(version|protocols|features)"
echo ""

# 10. Crear job de prueba para diagnosticar
echo "10. CREANDO JOB DE PRUEBA:"
cat > /tmp/test_broadcast.php << 'EOF'
<?php
require_once '/var/www/smarttransit/vendor/autoload.php';

// Bootstrap Laravel
$app = require_once '/var/www/smarttransit/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

use Illuminate\Support\Facades\Broadcast;

try {
    echo "Enviando broadcast de prueba...\n";
    
    $data = [
        'test' => true,
        'timestamp' => now()->toIso8601String(),
        'message' => 'Test broadcast desde script de diagnóstico'
    ];
    
    // Intentar broadcast
    Broadcast::channel('test-channel')->send('test.event', $data);
    echo "✅ Broadcast enviado exitosamente\n";
    
} catch (Exception $e) {
    echo "❌ Error en broadcast: " . $e->getMessage() . "\n";
    echo "Trace: " . $e->getTraceAsString() . "\n";
}
EOF

php /tmp/test_broadcast.php
rm /tmp/test_broadcast.php

echo ""
echo "=== RECOMENDACIONES ==="
echo "1. Si cURL no soporta 'ws://', considera:"
echo "   - Actualizar libcurl: sudo apt install libcurl4-openssl-dev"
echo "   - Usar BROADCAST_DRIVER=redis como alternativa"
echo "   - Configurar proxy WebSocket con nginx"
echo ""
echo "2. Si hay errores de permisos:"
echo "   - sudo chown -R www-data:www-data /var/www/smarttransit/storage"
echo "   - sudo chmod -R 775 /var/www/smarttransit/storage"
echo ""
echo "3. Para monitoreo en tiempo real:"
echo "   - sudo tail -f /var/www/smarttransit/storage/logs/laravel.log"
echo "   - sudo supervisorctl tail -f smarttransit-queue"
echo ""
echo "=== FIN DEL DIAGNÓSTICO ==="
