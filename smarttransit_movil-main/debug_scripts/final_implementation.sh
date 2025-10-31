#!/bin/bash

echo "=== SmartTransit - Implementación Final de Soluciones ==="
echo "Fecha: $(date)"
echo ""

# Función para verificar y crear logs de errores
log_error() {
    echo "❌ ERROR: $1" | tee -a /tmp/smarttransit_fix.log
}

log_success() {
    echo "✅ SUCCESS: $1" | tee -a /tmp/smarttransit_fix.log
}

log_info() {
    echo "ℹ️  INFO: $1" | tee -a /tmp/smarttransit_fix.log
}

# Crear log file
echo "=== SmartTransit Fix Log - $(date) ===" > /tmp/smarttransit_fix.log

# 1. Verificar si estamos en el servidor correcto
if [[ ! -d "/var/www/smarttransit" ]]; then
    log_error "Directorio /var/www/smarttransit no encontrado. ¿Estás en el servidor correcto?"
    exit 1
fi

log_info "Iniciando proceso de corrección..."

# 2. Detener todos los servicios
log_info "Deteniendo servicios existentes..."
sudo supervisorctl stop smarttransit-queue:* 2>/dev/null
sudo supervisorctl stop smarttransit-reverb 2>/dev/null

# 3. Backup de configuración actual
log_info "Creando backup de configuración..."
cd /var/www/smarttransit
sudo cp .env .env.backup-$(date +%Y%m%d_%H%M%S)
log_success "Backup creado"

# 4. Limpiar logs existentes y arreglar permisos
log_info "Limpiando logs y corrigiendo permisos..."
sudo rm -f /var/www/smarttransit/storage/logs/*.log
sudo chown -R www-data:www-data /var/www/smarttransit/storage
sudo chown -R www-data:www-data /var/www/smarttransit/bootstrap/cache
sudo chmod -R 775 /var/www/smarttransit/storage
sudo chmod -R 775 /var/www/smarttransit/bootstrap/cache
log_success "Permisos corregidos"

# 5. Verificar y arreglar configuración de .env
log_info "Verificando configuración de .env..."

# Verificar variables requeridas
REQUIRED_VARS=("BROADCAST_DRIVER" "REVERB_APP_ID" "REVERB_APP_KEY" "REVERB_APP_SECRET" "REVERB_HOST" "REVERB_PORT")
for var in "${REQUIRED_VARS[@]}"; do
    if ! grep -q "^$var=" .env; then
        log_error "Variable $var no encontrada en .env"
    fi
done

# Configurar variables específicas
sudo sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=reverb/' .env
sudo sed -i 's/REVERB_SCHEME=.*/REVERB_SCHEME=http/' .env
sudo sed -i 's/REVERB_HOST=.*/REVERB_HOST=208.68.39.86/' .env
sudo sed -i 's/REVERB_PORT=.*/REVERB_PORT=8080/' .env
sudo sed -i 's/QUEUE_CONNECTION=.*/QUEUE_CONNECTION=database/' .env

log_success "Configuración .env actualizada"

# 6. Verificar soporte de cURL y protocolos
log_info "Verificando soporte de cURL..."
CURL_PROTOCOLS=$(curl --version | grep -i protocols)
log_info "Protocolos soportados: $CURL_PROTOCOLS"

if echo "$CURL_PROTOCOLS" | grep -q "ws"; then
    log_success "cURL soporta protocolo WebSocket"
else
    log_error "cURL NO soporta protocolo WebSocket - usando HTTP como fallback"
    # Instalar/actualizar libcurl
    sudo apt update && sudo apt install -y libcurl4-openssl-dev php-curl
fi

# 7. Verificar instalación de Redis como alternativa
log_info "Verificando Redis como alternativa..."
if command -v redis-cli &> /dev/null; then
    if redis-cli ping | grep -q "PONG"; then
        log_success "Redis está disponible y funcionando"
    else
        log_error "Redis instalado pero no responde"
    fi
else
    log_info "Instalando Redis como alternativa..."
    sudo apt update
    sudo apt install -y redis-server php-redis
    sudo systemctl enable redis
    sudo systemctl start redis
    if redis-cli ping | grep -q "PONG"; then
        log_success "Redis instalado y funcionando"
    else
        log_error "Error al instalar Redis"
    fi
fi

# 8. Limpiar cache de Laravel
log_info "Limpiando cache de Laravel..."
php artisan config:clear
php artisan cache:clear
php artisan optimize:clear
log_success "Cache limpiado"

# 9. Probar configuración con diferentes drivers
log_info "Probando diferentes configuraciones de broadcast..."

# Test 1: Reverb HTTP
log_info "Test 1: Reverb con HTTP"
sudo sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=reverb/' .env
sudo sed -i 's/REVERB_SCHEME=.*/REVERB_SCHEME=http/' .env
php artisan config:clear

# Crear un job de prueba
echo "Creando job de prueba..."
cat > /tmp/test_job.php << 'EOF'
<?php
require_once '/var/www/smarttransit/vendor/autoload.php';
$app = require_once '/var/www/smarttransit/bootstrap/app.php';
$app->make('Illuminate\Contracts\Console\Kernel')->bootstrap();

use App\Jobs\EnviarUbicacionTurno;
use App\Models\TurnoVehiculo;

try {
    echo "Creando job de prueba...\n";
    
    // Crear datos de prueba
    $datosUbicacion = [
        'turno_id' => 1,
        'ruta_id' => 1,
        'vehiculo_id' => 1,
        'conductor_id' => 1,
        'nombre_conductor' => 'Test Conductor',
        'placa_vehiculo' => 'TEST123',
        'ubicacion' => [
            'latitud' => -17.7833,
            'longitud' => -63.1821,
            'precision' => 10.0,
            'timestamp' => now()->toIso8601String()
        ]
    ];
    
    $job = new EnviarUbicacionTurno($datosUbicacion);
    dispatch($job);
    
    echo "✅ Job creado y enviado a la cola\n";
    
} catch (Exception $e) {
    echo "❌ Error: " . $e->getMessage() . "\n";
}
EOF

# Ejecutar el job de prueba
php /tmp/test_job.php
rm /tmp/test_job.php

# Intentar procesar el job
log_info "Probando procesamiento de queue worker..."
timeout 10s php artisan queue:work --verbose --once 2>&1 | tee /tmp/queue_test.log

if grep -q "Processing:" /tmp/queue_test.log; then
    log_success "Queue worker está procesando jobs correctamente"
else
    log_error "Queue worker no puede procesar jobs"
    echo "Log del queue worker:"
    cat /tmp/queue_test.log
fi

# 10. Verificar que Reverb esté corriendo
log_info "Verificando estado de Reverb..."
if netstat -tlnp | grep -q ":8080"; then
    log_success "Reverb está corriendo en puerto 8080"
else
    log_error "Reverb NO está corriendo en puerto 8080"
fi

# 11. Reiniciar servicios
log_info "Reiniciando servicios..."
sudo supervisorctl start smarttransit-reverb
sleep 3
sudo supervisorctl start smarttransit-queue:*
sleep 2

# 12. Verificar estado final
log_info "Estado final de servicios:"
sudo supervisorctl status | tee -a /tmp/smarttransit_fix.log

# 13. Crear script de monitoreo
log_info "Creando script de monitoreo..."
cat > /tmp/monitor_smarttransit.sh << 'EOF'
#!/bin/bash
echo "=== SmartTransit Monitor ==="
echo "Fecha: $(date)"
echo ""

echo "1. Estado de servicios Supervisor:"
sudo supervisorctl status

echo ""
echo "2. Procesos relacionados:"
ps aux | grep -E "(reverb|queue:work)" | grep -v grep

echo ""
echo "3. Puertos en uso:"
netstat -tlnp | grep -E "(8080|6379|3306)"

echo ""
echo "4. Últimos logs de error:"
tail -5 /var/www/smarttransit/storage/logs/laravel-*.log 2>/dev/null | head -20

echo ""
echo "5. Test de conectividad:"
curl -s -m 3 "http://208.68.39.86:8080/" && echo "✅ Reverb responde" || echo "❌ Reverb no responde"
redis-cli ping && echo "✅ Redis responde" || echo "❌ Redis no responde"
EOF

chmod +x /tmp/monitor_smarttransit.sh
sudo cp /tmp/monitor_smarttransit.sh /usr/local/bin/monitor_smarttransit
log_success "Script de monitoreo creado en /usr/local/bin/monitor_smarttransit"

# 14. Resumen final
echo ""
echo "=== RESUMEN FINAL ==="
echo "Log completo guardado en: /tmp/smarttransit_fix.log"
echo ""
echo "Para monitorear el sistema:"
echo "  monitor_smarttransit"
echo ""
echo "Para ver logs en tiempo real:"
echo "  sudo tail -f /var/www/smarttransit/storage/logs/laravel.log"
echo "  sudo supervisorctl tail -f smarttransit-queue"
echo ""
echo "Para probar la app:"
echo "  1. Abrir app como conductor"
echo "  2. Iniciar turno"
echo "  3. Abrir app como pasajero en otra instancia"
echo "  4. Verificar que se reciben ubicaciones en tiempo real"
echo ""

# Mostrar errores encontrados
ERROR_COUNT=$(grep "❌ ERROR:" /tmp/smarttransit_fix.log | wc -l)
SUCCESS_COUNT=$(grep "✅ SUCCESS:" /tmp/smarttransit_fix.log | wc -l)

echo "Errores encontrados: $ERROR_COUNT"
echo "Operaciones exitosas: $SUCCESS_COUNT"

if [[ $ERROR_COUNT -gt 0 ]]; then
    echo ""
    echo "ERRORES ENCONTRADOS:"
    grep "❌ ERROR:" /tmp/smarttransit_fix.log
fi

echo ""
echo "=== FIN DE LA IMPLEMENTACIÓN ==="
