#!/bin/bash

echo "=== Solucionando problemas de producción SmartTransit ==="

# 1. Corregir permisos específicamente para logs de Laravel
echo "1. Corrigiendo permisos de logs..."
sudo chown -R www-data:www-data /var/www/smarttransit/storage/logs
sudo chmod -R 755 /var/www/smarttransit/storage/logs

# Eliminar logs problemáticos y recrearlos con permisos correctos
sudo rm -f /var/www/smarttransit/storage/logs/laravel-*.log
sudo touch /var/www/smarttransit/storage/logs/laravel-$(date +%Y-%m-%d).log
sudo chown www-data:www-data /var/www/smarttransit/storage/logs/laravel-$(date +%Y-%m-%d).log
sudo chmod 644 /var/www/smarttransit/storage/logs/laravel-$(date +%Y-%m-%d).log

echo "2. Verificando versión de cURL y soporte WebSocket..."
curl --version | grep -i protocols

echo "3. Instalando/actualizando libcurl con soporte WebSocket..."
sudo apt update
sudo apt install -y libcurl4-openssl-dev curl

echo "4. Verificando configuración de PHP..."
php -m | grep curl
php -i | grep -i curl

echo "5. Reiniciando servicios PHP..."
sudo systemctl restart php8.3-fpm 2>/dev/null || sudo systemctl restart php8.1-fpm 2>/dev/null || sudo systemctl restart php8.2-fpm 2>/dev/null || sudo systemctl restart php-fpm

echo "5.1. Verificando si cURL soporta WebSocket..."
if curl --version | grep -i protocols | grep -q "ws"; then
    echo "✅ cURL soporta WebSocket"
else
    echo "❌ cURL NO soporta WebSocket - Aplicando solución alternativa..."
    echo "Configurando Laravel para usar HTTP en lugar de WebSocket..."
    
    # Backup del .env actual
    cp .env .env.backup-ws-fix-$(date +%Y%m%d_%H%M%S)
    
    # Cambiar configuración para usar HTTP interno
    sed -i 's/REVERB_SCHEME=.*/REVERB_SCHEME=http/' .env
    
    # Verificar que la configuración se aplicó
    echo "Nueva configuración REVERB_SCHEME:"
    grep REVERB_SCHEME .env
fi

echo "6. Limpiando caché de Laravel..."
cd /var/www/smarttransit
sudo -u www-data php artisan config:clear
sudo -u www-data php artisan cache:clear
sudo -u www-data php artisan optimize

echo "7. Verificando tabla jobs en base de datos..."
sudo -u www-data php artisan queue:table 2>/dev/null || echo "Tabla jobs ya existe"

echo "8. Probando Queue Worker manualmente..."
sudo -u www-data php artisan queue:work --timeout=30 --tries=1 --once

echo "9. Reiniciando Supervisor..."
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl restart smarttransit-queue:*

echo "10. Verificando estado de servicios..."
sudo supervisorctl status

echo "=== Diagnóstico completado ==="
