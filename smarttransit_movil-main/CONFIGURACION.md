# SmartTransit - Configuración de Archivos Sensibles

## 🔧 Configuración Requerida

Antes de ejecutar la aplicación, debes configurar los siguientes archivos:

### 1. Firebase Configuration
```bash
# Copia el archivo de ejemplo
cp lib/firebase_options.dart.example lib/firebase_options.dart

# Configura con tus credenciales de Firebase
# Ve a https://console.firebase.google.com/
# Selecciona tu proyecto > Configuración del proyecto > Aplicaciones
# Descarga el archivo de configuración o copia las claves
```

### 2. App Configuration  
```bash
# Copia el archivo de configuración
cp lib/config/app_config.dart.example lib/config/app_config.dart

# Edita y configura:
# - Tu IP del servidor backend
# - Las claves de Laravel Reverb
# - Otros parámetros de configuración
```

### 3. Google Services (Android)
```bash
# Descarga google-services.json desde Firebase Console
# Colócalo en: android/app/google-services.json
```

## 🚨 Importante
- **NUNCA** subas los archivos reales con credenciales al repositorio
- Usa siempre los archivos `.example` como plantillas
- Configura cada ambiente (desarrollo, producción) por separado

## 📱 Comandos Flutter
```bash
# Después de configurar los archivos
flutter pub get
flutter run
```
