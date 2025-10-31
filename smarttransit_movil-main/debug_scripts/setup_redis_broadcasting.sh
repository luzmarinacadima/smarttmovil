# Configuración alternativa usando Redis Broadcasting
# Esta configuración es más confiable que WebSocket para broadcasting

# 1. Instalar Redis (si no está instalado)
sudo apt update
sudo apt install redis-server

# 2. Verificar que Redis esté corriendo
sudo systemctl status redis
sudo systemctl enable redis
sudo systemctl start redis

# 3. Instalar PHP Redis extension
sudo apt install php-redis

# 4. Configurar .env para usar Redis
sed -i 's/BROADCAST_DRIVER=.*/BROADCAST_DRIVER=redis/' /var/www/smarttransit/.env
sed -i 's/REDIS_HOST=.*/REDIS_HOST=127.0.0.1/' /var/www/smarttransit/.env
sed -i 's/REDIS_PASSWORD=.*/REDIS_PASSWORD=null/' /var/www/smarttransit/.env
sed -i 's/REDIS_PORT=.*/REDIS_PORT=6379/' /var/www/smarttransit/.env

# 5. Limpiar cache
cd /var/www/smarttransit
php artisan config:clear
php artisan cache:clear

# 6. Reiniciar servicios
sudo supervisorctl restart smarttransit-queue:*

echo "Redis Broadcasting configurado. Verifica con:"
echo "sudo supervisorctl status"
echo "redis-cli ping"
