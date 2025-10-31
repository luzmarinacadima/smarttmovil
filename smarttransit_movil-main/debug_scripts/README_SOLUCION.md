# SmartTransit - Guía de Solución de Problemas de Broadcasting

## Estado Actual del Problema

**Problema Principal:** Los pasajeros no reciben ubicaciones en tiempo real de los conductores, aunque el WebSocket se conecta correctamente.

**Errores Identificados:**
1. **cURL Protocol Error:** `Protocol "ws" not supported or disabled in libcurl`
2. **Permission Denied:** Laravel no puede escribir logs por permisos incorrectos
3. **Queue Workers FATAL:** Los workers no pueden procesar jobs debido a los errores anteriores

## Soluciones Implementadas

### 📁 Scripts Creados

1. **`final_implementation.sh`** - Script principal que resuelve todos los problemas
2. **`advanced_diagnostics.sh`** - Diagnóstico completo del sistema
3. **`fix_curl_and_permissions.sh`** - Solución específica para cURL y permisos
4. **`setup_redis_broadcasting.sh`** - Configuración alternativa con Redis

### 🚀 Ejecución Paso a Paso

#### Paso 1: Ejecutar la Solución Principal
```bash
# En el servidor (208.68.39.86)
cd /var/www/smarttransit
wget -O fix_smarttransit.sh https://raw.githubusercontent.com/[tu-repo]/smarttransit/main/debug_scripts/final_implementation.sh
chmod +x fix_smarttransit.sh
sudo ./fix_smarttransit.sh
```

#### Paso 2: Monitorear el Sistema
```bash
# Script de monitoreo creado automáticamente
monitor_smarttransit

# O manualmente:
sudo supervisorctl status
sudo tail -f /var/www/smarttransit/storage/logs/laravel.log
```

#### Paso 3: Probar la Aplicación
1. **Conductor:**
   - Abrir app SmartTransit
   - Iniciar sesión como conductor
   - Iniciar un turno
   - Verificar que se envían ubicaciones

2. **Pasajero:**
   - Abrir app en otro dispositivo/emulador
   - Iniciar sesión como pasajero
   - Verificar que se reciben ubicaciones en tiempo real

### 🔧 Configuraciones Aplicadas

#### Backend (.env)
```
BROADCAST_DRIVER=reverb
REVERB_SCHEME=http
REVERB_HOST=208.68.39.86
REVERB_PORT=8080
QUEUE_CONNECTION=database
```

#### Frontend (Flutter)
```dart
// config/app_config.dart
static const String reverbScheme = 'ws'; // Convertido automáticamente desde http
static const String reverbHost = '208.68.39.86';
static const int reverbPort = 8080;
```

### 🛠️ Soluciones Alternativas

#### Si cURL sigue fallando:
```bash
# Opción 1: Usar Redis Broadcasting
cd /var/www/smarttransit
bash debug_scripts/setup_redis_broadcasting.sh

# Opción 2: Actualizar libcurl
sudo apt update
sudo apt install libcurl4-openssl-dev
sudo systemctl restart php8.1-fpm
```

#### Si hay problemas de permisos:
```bash
sudo chown -R www-data:www-data /var/www/smarttransit/storage
sudo chmod -R 775 /var/www/smarttransit/storage
sudo supervisorctl restart smarttransit-queue:*
```

### 📊 Diagnóstico de Problemas

#### Comandos de Verificación:
```bash
# 1. Estado de servicios
sudo supervisorctl status

# 2. Verificar puertos
netstat -tlnp | grep -E "(8080|6379|3306)"

# 3. Probar cURL manualmente
curl -s "http://208.68.39.86:8080/"

# 4. Test de queue worker
cd /var/www/smarttransit
php artisan queue:work --verbose --once

# 5. Logs en tiempo real
sudo tail -f storage/logs/laravel.log
```

### 🔍 Verificación de Funcionamiento

#### Indicadores de Éxito:
1. **Supervisor Status:** Todos los servicios en estado `RUNNING`
2. **Reverb:** Puerto 8080 abierto y respondiendo
3. **Queue Workers:** Procesando jobs sin errores
4. **App Flutter:** WebSocket conectado y recibiendo eventos

#### Logs a Monitorear:
```bash
# Laravel
tail -f /var/www/smarttransit/storage/logs/laravel.log

# Queue Workers
sudo supervisorctl tail -f smarttransit-queue

# Reverb
sudo supervisorctl tail -f smarttransit-reverb
```

### 🚨 Solución de Problemas Específicos

#### Error: "Protocol ws not supported"
**Solución:** Actualizar libcurl o usar Redis broadcasting
```bash
sudo apt install libcurl4-openssl-dev
# O alternativamente:
sed -i 's/BROADCAST_DRIVER=reverb/BROADCAST_DRIVER=redis/' .env
```

#### Error: "Permission denied"
**Solución:** Corregir permisos de storage
```bash
sudo chown -R www-data:www-data /var/www/smarttransit/storage
sudo chmod -R 775 /var/www/smarttransit/storage
```

#### Error: "Queue workers FATAL"
**Solución:** Reiniciar después de corregir otros errores
```bash
sudo supervisorctl restart smarttransit-queue:*
```

### 📱 Configuración de la App

#### Si cambias el esquema del backend:
1. Actualizar `lib/config/app_config.dart`
2. Recompilar la app: `flutter clean && flutter build apk`
3. Reinstalar en dispositivos de prueba

### 🎯 Próximos Pasos

1. **Ejecutar `final_implementation.sh`** en el servidor
2. **Verificar que todos los servicios estén RUNNING**
3. **Probar la app con conductor y pasajero**
4. **Si hay problemas, ejecutar `advanced_diagnostics.sh`** para más detalles
5. **Considerar usar Redis** si WebSocket sigue fallando

### 📞 Comandos de Emergencia

```bash
# Reiniciar todo el sistema
sudo supervisorctl restart all
sudo systemctl restart nginx
sudo systemctl restart redis

# Limpiar completamente y recomenzar
sudo supervisorctl stop all
sudo rm -f /var/www/smarttransit/storage/logs/*.log
sudo ./final_implementation.sh
```

---

**Nota:** Todos los scripts están diseñados para ser ejecutados de forma segura con backups automáticos de configuración.
