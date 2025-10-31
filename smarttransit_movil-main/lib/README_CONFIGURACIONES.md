# SmartTransit - Configuraciones de Entorno

## 📁 Estructura de Archivos de Configuración

```
lib/
├── config/
│   ├── app_config.dart                    # 🟢 PRODUCCIÓN (Servidor 208.68.39.86)
│   └── backup_original/
│       └── app_config_original.dart       # 🔵 DESARROLLO LOCAL (localhost)
└── services/
    ├── websocket_service.dart             # 🟢 PRODUCCIÓN (con conversión HTTP->WS)
    └── backup_original/
        └── websocket_service_original.dart # 🔵 DESARROLLO LOCAL (WebSocket directo)
```

## 🔄 Cómo Cambiar Entre Configuraciones

### Para **DESARROLLO LOCAL** (localhost):

1. **Reemplazar AppConfig:**
   ```bash
   cp lib/config/backup_original/app_config_original.dart lib/config/app_config.dart
   ```

2. **Reemplazar WebSocketService:**
   ```bash
   cp lib/services/backup_original/websocket_service_original.dart lib/services/websocket_service.dart
   ```

3. **Asegurar que el backend local use:**
   ```env
   REVERB_SCHEME=ws
   REVERB_HOST=localhost
   ```

### Para **PRODUCCIÓN** (Servidor 208.68.39.86):

1. **Reemplazar AppConfig:**
   ```bash
   # Los archivos ya están configurados para producción
   # Pero si necesitas restaurar:
   git checkout lib/config/app_config.dart
   ```

2. **Verificar configuración del servidor:**
   ```bash
   # En el servidor:
   grep REVERB_SCHEME /var/www/smarttransit/.env
   # Debe mostrar: REVERB_SCHEME=http
   ```

## ⚙️ Configuraciones por Entorno

### 🔵 **DESARROLLO LOCAL**
- **Backend Laravel:** `REVERB_SCHEME=ws`
- **Flutter AppConfig:** `reverbScheme = 'ws'`
- **WebSocketService:** Sin conversión de esquemas
- **Host:** `localhost:8080`

### 🟢 **PRODUCCIÓN** 
- **Backend Laravel:** `REVERB_SCHEME=http` (por limitación cURL)
- **Flutter AppConfig:** `reverbScheme = 'ws'` (convertido automáticamente)
- **WebSocketService:** Con conversión automática HTTP->WebSocket
- **Host:** `208.68.39.86:8080`

## 🚀 Scripts de Cambio Rápido

### Script para cambiar a LOCAL:
```bash
#!/bin/bash
echo "Cambiando a configuración LOCAL..."
cp lib/config/backup_original/app_config_original.dart lib/config/app_config.dart
cp lib/services/backup_original/websocket_service_original.dart lib/services/websocket_service.dart
echo "✅ Configuración LOCAL aplicada"
echo "Asegúrate de que el backend use REVERB_SCHEME=ws"
```

### Script para cambiar a PRODUCCIÓN:
```bash
#!/bin/bash
echo "Cambiando a configuración PRODUCCIÓN..."
git checkout lib/config/app_config.dart
git checkout lib/services/websocket_service.dart
echo "✅ Configuración PRODUCCIÓN aplicada"
echo "El servidor ya usa REVERB_SCHEME=http"
```

## 🔍 Verificación de Configuración Actual

### Verificar AppConfig:
```bash
grep -n "reverbHost\|reverbScheme" lib/config/app_config.dart
```

**Salida esperada LOCAL:**
```
reverbHost = 'localhost';
reverbScheme = 'ws';
```

**Salida esperada PRODUCCIÓN:**
```
reverbHost = '208.68.39.86';
reverbScheme = 'ws'; # (con conversión automática)
```

### Verificar WebSocketService:
```bash
grep -A 10 "Determinar el esquema correcto" lib/services/websocket_service.dart
```

**Si encuentra la función:** Versión de PRODUCCIÓN  
**Si NO encuentra:** Versión de DESARROLLO LOCAL

## 🐛 Troubleshooting

### Error "Protocol ws not supported":
- **En LOCAL:** Actualizar libcurl o cambiar a producción
- **En PRODUCCIÓN:** Ya resuelto con HTTP backend

### WebSocket no conecta:
- **LOCAL:** Verificar que Reverb esté corriendo en localhost:8080
- **PRODUCCIÓN:** Verificar que los servicios estén RUNNING en el servidor

### No recibe ubicaciones:
1. Verificar que el conductor esté enviando ubicaciones
2. Verificar suscripción al canal correcto (`ruta.{rutaId}`)
3. Revisar logs de Flutter y Laravel

## 📝 Notas Importantes

- **NUNCA** commitear cambios de configuración local al repositorio principal
- Siempre verificar la configuración antes de hacer build para producción
- Los archivos de backup están versionados para mantener sincronización
- El servidor de producción requiere `REVERB_SCHEME=http` debido a limitaciones de cURL
