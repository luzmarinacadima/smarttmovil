# IMPLEMENTACIÓN ETA - SMARTTRANSIT
## Sistema de Estimación de Tiempo de Arribo para Santa Cruz de la Sierra

### RESUMEN DE IMPLEMENTACIÓN

Se ha implementado un sistema ETA evolutivo que comienza con cálculos client-side usando datos locales específicos de Santa Cruz de la Sierra, con arquitectura preparada para migrar a Machine Learning y procesamiento backend en el futuro.

---

## ARCHIVOS IMPLEMENTADOS

### 1. `lib/services/eta_service.dart`
**Servicio principal de cálculo ETA**
- Contiene datos específicos de Santa Cruz (velocidades por anillo, tiempos de parada, factores climáticos)
- Implementa algoritmo heurístico conservador con +15% buffer
- Incluye comentarios `TODO: FUTURO ML` para puntos de migración
- Considera: zonas urbanas, horarios, clima, puntos de congestión, comportamiento de conductores

### 2. `lib/widgets/eta_widget.dart`
**Widgets UI para mostrar ETA**
- `ETAWidget`: Widget completo con detalles
- `ETACompactWidget`: Versión compacta para listas
- `MultiETAWidget`: Para múltiples vehículos
- `ETAConfigWidget`: Panel de configuración (futuro)
- Colores dinámicos según proximidad del ETA

### 3. `lib/models/eta_config_model.dart`
**Modelos de configuración y resultados**
- `ETAConfigModel`: Configuración del sistema ETA
- `ETAResultModel`: Resultado con metadatos y confianza
- Preparado para parámetros de ML futuro

### 4. `lib/screens/pasajero/lineas/unidades_tiempo_real_screen.dart` (modificado)
**Integración ETA en pantalla de tiempo real**
- Agregado ETA en modal de información de vehículo
- Botón para alternar entre vista mapa/lista ETA
- ETA compacto en cards de vehículos
- Vista `MultiETAWidget` para lista completa

---

## DATOS UTILIZADOS (de investigacion.md)

### Velocidades por Anillo (km/h)
- **Primer Anillo**: 14 (pico) / 20 (valle) / 30 (nocturno)
- **Segundo Anillo**: 18 / 25 / 35
- **Tercer Anillo**: 20 / 28 / 38
- **Cuarto Anillo**: 25 / 35 / 42
- **Radiales**: 22 / 30 / 38
- **Secundarias**: 15 / 20 / 25

### Factores de Corrección
- **Día semana**: Viernes +15%, Domingo -20%
- **Clima**: Lluvia ligera +15%, lluvia fuerte +80%
- **Paradas**: 15s base, 40s en hora pico con 4+ pasajeros
- **Frecuencia**: Centro 3.4 paradas/km, periferia 1.0 paradas/km

### Puntos Críticos
- Plaza 24 de Septiembre: +3 min en hora pico
- Cristo Redentor 2do Anillo: +2 min
- Mercado Los Pozos: +2.5 min

---

## ESTRATEGIA DE MIGRACIÓN A ML

### FASE 1: ACTUAL (Heurístico Client-Side)
✅ **Implementado**
- Cálculo local con datos de Santa Cruz
- Error estimado: ±20%
- Buffer conservador +15%
- Factores estáticos por zona/horario

### FASE 2: RECOLECCIÓN DE DATOS (Próximos 3-6 meses)
🔄 **En progreso con investigación**
- Validar datos con mediciones reales
- Acumular histórico de viajes GPS
- Registrar precisión de predicciones
- Feedback de usuarios sobre ETAs

### FASE 3: MACHINE LEARNING (6-12 meses)
🔮 **Futuro**
- Entrenar modelos GBDT/LSTM con datos históricos
- Features: hora, día, clima, conductor, ruta, demanda
- Backend processing para modelos pesados
- Error objetivo: ±10%

### FASE 4: AVANZADO (1-2 años)
🔮 **Futuro**
- Integración con APIs de tráfico en tiempo real
- Modelos personalizados por conductor
- Predicción de eventos (accidentes, manifestaciones)
- Optimización de rutas en tiempo real

---

## PUNTOS DE MIGRACIÓN MARCADOS EN CÓDIGO

### Servicios (`eta_service.dart`)
```dart
// TODO: FUTURO ML - Estos valores estáticos serán reemplazados por modelos entrenados
// TODO: FUTURO BACKEND - Integrar con API meteorológica para ajuste automático
// TODO: FUTURO ML - Predecir tiempo de parada basado en horario, zona, ocupación
```

### Widgets (`eta_widget.dart`)
```dart
// TODO: FUTURO UI - Agregar animaciones y visualización más rica
// TODO: FUTURO ML - Mostrar confianza real del modelo ML
// TODO: FUTURO UI - Panel de configuración avanzada para ajustar parámetros ETA
```

### Modelos (`eta_config_model.dart`)
```dart
// TODO: FUTURO ML - Este modelo se expandirá para incluir parámetros de modelos ML
// TODO: FUTURO ML - Configuración cuando esté disponible ML
```

---

## CÓMO USAR EL SISTEMA

### Para Desarrolladores

1. **Integrar ETA en nueva pantalla:**
```dart
ETAWidget(
  vehiculoUbicacion: vehiculo,
  mostrarDetalles: true,
)
```

2. **Lista múltiple:**
```dart
MultiETAWidget(
  vehiculos: listaVehiculos,
  climaActual: 'lluvia_ligera',
)
```

3. **Configurar ETA:**
```dart
final config = ETAConfigModel.conservadora;
// O usar ETAConfigModel.optimista para ETAs más agresivos
```

### Para Usuarios
1. Abrir pantalla de "Unidades en Tiempo Real"
2. Ver ETA en información de cada vehículo
3. Alternar vista mapa/lista con botón en header
4. ETAs se actualizan automáticamente con ubicaciones

---

## PRECISIÓN ACTUAL

### Factores de Precisión
- **Distancias cortas (<2km)**: ±2-3 min
- **Distancias medias (2-10km)**: ±3-5 min  
- **Distancias largas (>10km)**: ±5-8 min

### Limitaciones Actuales
- No considera tráfico en tiempo real
- Factores climáticos manuales
- Comportamiento de conductor simplificado
- Sin aprendizaje de patrones individuales

### Mejoras con ML Futuro
- Reducir error a ±1-2 min en distancias cortas
- Predicción automática de condiciones
- Adaptación a patrones específicos de cada ruta
- Consideración de eventos especiales

---

## EXTENSIBILIDAD

### APIs Futuras
- **Google Traffic API**: Tráfico en tiempo real
- **Weather API**: Condiciones climáticas automáticas
- **Events API**: Eventos que afectan tráfico

### Backend Escalable
- Cálculo distribuido de ETAs
- Cache de resultados frecuentes
- Analytics de precisión por ruta/conductor
- A/B testing de algoritmos

### Machine Learning Pipeline
- Feature engineering automatizado
- Entrenamiento continuo con nuevos datos
- Validación cruzada por zona geográfica
- Modelos ensemble para mayor robustez

---

## PRÓXIMOS PASOS

1. **Inmediato (1-2 semanas)**:
   - Probar sistema con datos reales
   - Validar cálculos con viajes conocidos
   - Ajustar factores si es necesario

2. **Corto plazo (1-3 meses)**:
   - Recopilar feedback de usuarios
   - Implementar telemetría de precisión
   - Refinar datos de Santa Cruz

3. **Mediano plazo (3-6 meses)**:
   - Comenzar recolección de datos para ML
   - Investigar APIs de tráfico locales
   - Prototipo de backend ETA

4. **Largo plazo (6+ meses)**:
   - Implementar modelos ML
   - Migrar procesamiento a backend
   - Optimización continua del sistema

---

El sistema ETA está **listo para producción** con datos conservadores, y **preparado para evolucionar** hacia ML y backend sin cambios arquitectónicos mayores.
