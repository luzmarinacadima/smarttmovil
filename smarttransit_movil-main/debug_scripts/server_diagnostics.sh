#!/bin/bash
# Diagnóstico completo del servidor SmartTransit
echo "🔍 ============ DIAGNÓSTICO SERVIDOR SMARTTRANSIT ============"
echo "🕐 Timestamp: $(date)"
echo "🖥️  Servidor: $(hostname) - $(whoami)"
echo ""

# 1. Verificar servicios básicos
echo "📡 1. SERVICIOS BÁSICOS:"
echo "   - Nginx: $(systemctl is-active nginx)"
echo "   - PHP-FPM: $(systemctl is-active php8.3-fpm)"
echo "   - MySQL: $(systemctl is-active mysql)"
echo ""

# 2. Verificar puertos
echo "🔌 2. PUERTOS ACTIVOS:"
echo "   - Puerto 80 (HTTP):"
sudo netstat -tlnp | grep :80 | head -2
echo "   - Puerto 8080 (Reverb):"
sudo netstat -tlnp | grep :8080 | head -2
echo ""

# 3. Verificar Supervisor
echo "👨‍💼 3. SUPERVISOR:"
if command -v supervisorctl &> /dev/null; then
    echo "   - Supervisor instalado: ✅"
    echo "   - Estado de servicios:"
    sudo supervisorctl status
else
    echo "   - Supervisor: ❌ NO INSTALADO"
fi
echo ""

# 4. Verificar procesos Laravel
echo "🚀 4. PROCESOS LARAVEL:"
echo "   - Procesos Reverb:"
ps aux | grep -v grep | grep reverb || echo "     ❌ No hay procesos Reverb"
echo "   - Procesos Queue:"
ps aux | grep -v grep | grep "queue:work" || echo "     ❌ No hay procesos Queue"
echo "   - Procesos Schedule:"
ps aux | grep -v grep | grep "schedule:work" || echo "     ❌ No hay procesos Schedule"
echo ""

# 5. Verificar archivos de configuración Supervisor
echo "📄 5. CONFIGURACIÓN SUPERVISOR:"
if [ -f "/etc/supervisor/conf.d/smarttransit-reverb.conf" ]; then
    echo "   - smarttransit-reverb.conf: ✅"
else
    echo "   - smarttransit-reverb.conf: ❌ NO EXISTE"
fi

if [ -f "/etc/supervisor/conf.d/smarttransit-queue.conf" ]; then
    echo "   - smarttransit-queue.conf: ✅"
else
    echo "   - smarttransit-queue.conf: ❌ NO EXISTE"
fi
echo ""

# 6. Verificar logs recientes
echo "📋 6. LOGS RECIENTES:"
echo "   - Laravel Log (últimas 3 líneas):"
if [ -f "/var/www/smarttransit/storage/logs/laravel.log" ]; then
    tail -3 /var/www/smarttransit/storage/logs/laravel.log
else
    echo "     ❌ No existe laravel.log"
fi

echo "   - Reverb Log (últimas 3 líneas):"
if [ -f "/var/www/smarttransit/storage/logs/reverb.log" ]; then
    tail -3 /var/www/smarttransit/storage/logs/reverb.log
else
    echo "     ❌ No existe reverb.log"
fi
echo ""

# 7. Verificar crontab
echo "⏰ 7. CRON JOBS:"
crontab -l | grep artisan || echo "   ❌ No hay cron jobs de Laravel"
echo ""

# 8. Test de conectividad local
echo "🌐 8. TEST CONECTIVIDAD LOCAL:"
echo "   - Curl a API local:"
curl -s -o /dev/null -w "Status: %{http_code}" http://localhost/api 2>/dev/null || echo "❌ Error"
echo ""
echo "   - Curl a Reverb local:"
curl -s -o /dev/null -w "Status: %{http_code}" http://localhost:8080 2>/dev/null || echo "❌ Error"
echo ""

echo "🔍 ============ FIN DIAGNÓSTICO ============"
