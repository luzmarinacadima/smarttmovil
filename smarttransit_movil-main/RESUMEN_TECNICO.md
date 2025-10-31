# SmartTransit - Resumen Técnico del Proyecto

## 📱 Información General

**SmartTransit** es una aplicación móvil multiplataforma para el sistema de transporte público que permite a pasajeros y conductores gestionar pagos, rutas, turnos y comunicación en tiempo real.

- **Tipo de Proyecto:** Aplicación móvil de transporte público
- **Versión:** 1.0.0+1
- **Plataformas Soportadas:** Android
- **Estado:** En desarrollo/producción

---

## 🛠️ Stack Tecnológico

### **Lenguaje de Programación**
- **Dart** (SDK ^3.8.1) - Lenguaje principal para el desarrollo en Flutter

### **Framework Principal**
- **Flutter** - Framework de desarrollo multiplataforma de Google
  - Permite compilación nativa para Android e iOS
  - Renderizado con motor Impeller (OpenGL ES)
  - Hot Reload para desarrollo rápido

### **Arquitectura y Patrones**
- **Provider Pattern** - Para gestión de estado global
- **MVVM (Model-View-ViewModel)** - Separación de lógica de negocio
- **Repository Pattern** - Para abstracción de datos
- **Singleton Pattern** - Para servicios críticos (NFC, WebSocket)

---

## 📚 Dependencias y Librerías Principales

### **Gestión de Estado**
```yaml
provider: ^6.1.2                    # Gestión de estado reactivo
```

### **Comunicación de Red**
```yaml
http: ^1.2.1                        # Cliente HTTP para API REST
socket_io_client: ^2.0.3+1          # WebSockets para tiempo real
```

### **Almacenamiento Local**
```yaml
shared_preferences: ^2.2.2          # Preferencias del usuario
flutter_secure_storage: ^9.2.4      # Almacenamiento seguro (tokens)
```

### **Servicios de Firebase**
```yaml
firebase_core: ^3.15.1              # Core de Firebase
firebase_messaging: ^15.2.9         # Push notifications
flutter_local_notifications: ^19.3.0 # Notificaciones locales
```

### **Geolocalización y Mapas**
```yaml
geolocator: ^11.1.0                 # Servicios de ubicación GPS
google_maps_flutter: ^2.12.3        # Integración con Google Maps
permission_handler: ^11.3.1         # Gestión de permisos del sistema
```

### **Tecnología NFC**
```yaml
nfc_manager: ^4.0.2                 # Lectura de tarjetas NFC
flutter_nfc_hce: ^0.1.8            # Host Card Emulation (Android 11-13)
```

### **UI/UX y Utilidades**
```yaml
google_fonts: ^6.2.1                # Fuentes personalizadas
image_picker: ^1.1.2                # Selección de imágenes
intl: ^0.19.0                       # Internacionalización y fechas
cupertino_icons: ^1.0.8             # Iconos iOS
```

---

## 🌐 Protocolos de Comunicación

### **API REST**
- **Protocolo:** HTTP/HTTPS
- **Formato:** JSON
- **Servidor:** Laravel (PHP)
- **URL Base:** `http://208.68.39.86/api`
- **Autenticación:** Bearer Token (Laravel Sanctum)

**Endpoints principales:**
- `/login` - Autenticación de usuarios
- `/register` - Registro de pasajeros
- `/lineas` - Información de líneas de transporte
- `/turnos/*` - Gestión de turnos de conductores
- `/ubicaciones/*` - Tracking en tiempo real
- `/pagos/*` - Procesamiento de pagos NFC

### **WebSockets (Tiempo Real)**
- **Protocolo:** WebSocket (ws://)
- **Implementación:** Laravel Reverb
- **Host:** `208.68.39.86:8080`
- **Canales:**
  - `turno-{turnoId}` - Actualizaciones de turno
  - `ubicaciones-conductor-{conductorId}` - Tracking GPS
  - `linea-{lineaId}` - Estado de líneas

### **NFC (Near Field Communication)**
- **Protocolo:** ISO 14443 Type A/B
- **Tecnología:** Host Card Emulation (HCE)
- **AID:** `A000DADADADADA`
- **Soporte:** Android 11-13 (limitaciones en Android 14+)
- **Fallback:** Tarjetas NFC físicas

### **Firebase Cloud Messaging (FCM)**
- **Push Notifications:** Mensajes en tiempo real
- **Channels:** `high_importance_channel`
- **Triggers:** Eventos de turno, pagos, alertas

---

## 🏗️ Arquitectura del Sistema

### **Estructura de Módulos**

```
lib/
├── config/                 # Configuraciones globales
├── models/                 # Modelos de datos
├── providers/              # Gestión de estado (Provider)
├── screens/                # Interfaces de usuario
│   ├── auth/              # Autenticación
│   ├── conductor/         # Funcionalidades del conductor
│   └── pasajero/          # Funcionalidades del pasajero
├── services/              # Servicios de negocio
├── theme/                 # Temas y estilos
├── utils/                 # Utilidades
└── widgets/               # Componentes reutilizables
```

### **Servicios Principales**

1. **AuthProvider** - Gestión de autenticación y sesiones
2. **NFCService** - Lectura/emisión de tarjetas NFC
3. **ApiService** - Comunicación con backend
4. **LocationService** - Geolocalización GPS
5. **WebSocketService** - Comunicación en tiempo real
6. **AppLifecycleService** - Gestión del ciclo de vida

---

## 🎯 Funcionalidades Principales

### **Para Pasajeros**
- ✅ Visualización de líneas y rutas en mapa
- ✅ Pago NFC (con limitaciones técnicas)
- ✅ Recarga de saldo
- ✅ Historial de pagos
- ✅ Tracking de autobuses en tiempo real
- ✅ Perfil de usuario y verificación estudiantil

### **Para Conductores**
- ✅ Gestión de turnos (iniciar/finalizar)
- ✅ Tracking GPS automático
- ✅ Lectura de tarjetas NFC para pagos
- ✅ Historial de turnos y estadísticas
- ✅ Información del vehículo asignado
- ✅ Reportes de recorrido

---

## 📱 Configuración Android

### **Versiones SDK**
- **Target SDK:** Definido por Flutter
- **Min SDK:** Definido por Flutter  
- **Compile SDK:** Definido por Flutter
- **NDK Version:** 27.0.12077973

### **Permisos Requeridos**
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.NFC" />
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

### **Características NFC**
```xml
<uses-feature android:name="android.hardware.nfc.hce" android:required="false"/>
<service android:name="androidx.transition.OverlayService" android:exported="false"/>
```

---

## 🔒 Seguridad y Autenticación

### **Almacenamiento Seguro**
- **Tokens de acceso:** Flutter Secure Storage
- **Preferencias:** SharedPreferences (datos no sensibles)
- **Caché de imágenes:** Almacenamiento temporal

### **Autenticación**
- **Sistema:** Laravel Sanctum (Bearer Tokens)
- **Expiración:** Configurada en backend
- **Refresh:** Automático en cada API call

### **NFC Security**
- **AID único:** Evita conflictos con otras apps
- **Validación:** Verificación de datos en backend
- **Fallback:** Tarjetas físicas para máxima seguridad

---

## 🌍 Compatibilidad y Limitaciones

### **Plataformas Soportadas**
- ✅ **Android 5.0+** (API 21+)
- ✅ **iOS 11.0+** 
- ❌ Web (no soportado por dependencias nativas)
- ❌ Desktop (fuera del alcance)

### **Limitaciones Conocidas**

#### **NFC Host Card Emulation**
- ⚠️ **Android 14+:** Limitaciones de plugins disponibles
- ✅ **Android 11-13:** Funcionalidad completa
- ❌ **iOS:** No soporta HCE (hardware limitado)
- 💡 **Solución:** Tarjetas NFC físicas como fallback

#### **Geolocalización**
- 🔋 **Consumo de batería:** Tracking GPS continuo
- 📶 **Conectividad:** Requiere conexión a internet estable
- 🛡️ **Permisos:** Usuario debe otorgar permisos de ubicación

#### **Comunicación en Tiempo Real**
- 📱 **Background:** Limitaciones iOS/Android en segundo plano
- 🌐 **WebSocket:** Requiere reconexión automática
- 🔄 **Sincronización:** Manejo de estados desconectados

---

## 🚀 Despliegue y Distribución

### **Environments**
- **Desarrollo:** `flutter run --debug`
- **Testing:** `flutter build apk --debug`
- **Producción:** `flutter build apk --release`

### **Assets Incluidos**
```
assets/
├── qr_simulado.jpg         # QR de ejemplo
└── bus_icon.png           # Icono de autobús
```

### **Configuración de Firebase**
- **Android:** `google-services.json`
- **iOS:** `GoogleService-Info.plist`
- **FCM:** Configurado para notificaciones push

---

## 📊 Métricas y Monitoreo

### **Performance**
- **Rendering:** Motor Impeller para mejor rendimiento
- **Memory:** Gestión automática de memoria Dart
- **Network:** Retry automático en APIs
- **Offline:** Manejo graceful de pérdida de conexión

### **Analytics Potenciales**
- 📈 Uso de funcionalidades por tipo de usuario
- 🗺️ Rutas más utilizadas
- 💳 Patrones de pago NFC vs físico
- ⏱️ Tiempos de respuesta de servicios

---

## 🔮 Tecnologías Futuras Consideradas

### **Próximas Mejoras**
- **Flutter 3.x+:** Actualizaciones del framework
- **NFC Improvements:** Mejor soporte Android 14+
- **Web Support:** Versión web responsive
- **Offline Mode:** Funcionalidad sin conexión
- **Real-time Maps:** WebRTC para video en tiempo real

### **Integraciones Potenciales**
- **Wearables:** Apple Watch, WearOS
- **IoT:** Sensores en autobuses
- **AI/ML:** Predicción de rutas y tiempos
- **Blockchain:** Pagos descentralizados

---

## 🛠️ Herramientas de Desarrollo

### **IDE Recomendado**
- **VS Code** con extensiones de Flutter/Dart
- **Android Studio** para debugging avanzado
- **Xcode** para desarrollo iOS

### **Testing**
```yaml
dev_dependencies:
  flutter_test: sdk: flutter
  flutter_lints: ^5.0.0
```

### **Build Tools**
- **Gradle** (Android)
- **Xcode Build** (iOS)
- **Flutter CLI** (Multiplataforma)

---

**📝 Última actualización:** Julio 2025  
**👥 Tipo de proyecto:** Taller de Grado - Sistema de Transporte Inteligente  
**🎯 Estado:** Funcional con limitaciones documentadas en NFC/HCE  

---

> **Nota Técnica:** Este proyecto representa una implementación completa de un sistema de transporte inteligente con enfoque en tecnologías modernas como Flutter, NFC, tiempo real y geolocalización. Las limitaciones identificadas en NFC/HCE están documentadas y cuentan con alternativas funcionales.
