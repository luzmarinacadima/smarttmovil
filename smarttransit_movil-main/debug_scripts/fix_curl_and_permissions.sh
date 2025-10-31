#!/bin/bash

echo "=== SmartTransit - Solucionando problemas de cURL y permisos ==="

# 1. Detener todos los servicios
echo "1. Deteniendo servicios..."
sudo supervisorctl stop smarttransit-queue:*
sudo supervisorctl stop smarttransit-reverb

# 2. Limpiar logs existentes y regenerar permisos
echo "2. Limpiando logs y regenerando permisos..."
sudo rm -f /var/www/smarttransit/storage/logs/*.log
sudo chown -R www-data:www-data /var/www/smarttransit/storage
sudo chown -R www-data:www-data /var/www/smarttransit/bootstrap/cache
sudo chmod -R 775 /var/www/smarttransit/storage
sudo chmod -R 775 /var/www/smarttransit/bootstrap/cache

# 3. Verificar y actualizar cURL
echo "3. Verificando soporte de cURL para WebSockets..."
curl --version | grep -i protocols
echo ""

# 4. Instalar/actualizar libcurl con soporte WebSocket
echo "4. Actualizando libcurl..."
sudo apt update
sudo apt install -y curl libcurl4-openssl-dev php-curl

# 5. Verificar soporte de WebSocket en PHP
echo "5. Verificando extensiones PHP..."
php -m | grep -i curl
php -r "print_r(curl_version());"

# 6. Temporalmente cambiar a HTTP para testing
echo "6. Cambiando temporalmente a HTTP para testing..."
cd /var/www/smarttransit

# Crear backup del .env actual
cp .env .env.backup

# Cambiar REVERB_SCHEME temporalmente
sed -i 's/REVERB_SCHEME=ws/REVERB_SCHEME=http/' .env

echo "7. Configuración temporal aplicada:"
grep REVERB_ .env

# 8. Limpiar cache
echo "8. Limpiando cache de Laravel..."
php artisan config:clear
php artisan cache:clear
php artisan optimize

# 9. Test básico de conexión
echo "9. Probando conexión HTTP a Reverb..."
curl -s "http://208.68.39.86:8080/api/health" || echo "Endpoint health no disponible"

# 10. Reiniciar servicios
echo "10. Reiniciando servicios..."
sudo supervisorctl start smarttransit-reverb
sleep 3
sudo supervisorctl start smarttransit-queue:*

# 11. Verificar estado
echo "11. Estado de servicios:"
sudo supervisorctl status

echo ""
echo "=== SIGUIENTE PASO ==="
echo "Si los workers siguen fallando, ejecuta manualmente:"
echo "cd /var/www/smarttransit && php artisan queue:work --verbose"
echo "para ver errores detallados."
