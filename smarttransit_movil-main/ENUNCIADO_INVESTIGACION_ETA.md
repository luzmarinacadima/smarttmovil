# ENUNCIADO DE INVESTIGACIÓN: DATOS PARA SISTEMA ETA - SMARTTRANSIT
## Santa Cruz de la Sierra, Bolivia

### OBJETIVO
Recopilar datos específicos de Santa Cruz de la Sierra para implementar un sistema de Estimación de Tiempo de Arribo (ETA) realista y preciso para el transporte público (micros), con capacidad de extensión futura hacia sistemas más complejos basados en Machine Learning.

---

## 1. DATOS DE VELOCIDADES Y TIEMPOS DE VIAJE

### 1.1 Velocidades Promedio por Tipo de Vía
**Necesitamos velocidades promedio en km/h para cada tipo de vía:**

- **Primer Anillo (Centro):**
  - Velocidad promedio en horas pico (7-9 AM, 6-8 PM): ___ km/h
  - Velocidad promedio en horas valle (10 AM-5 PM): ___ km/h
  - Velocidad promedio en horario nocturno (8 PM-6 AM): ___ km/h

- **Segundo Anillo:**
  - Velocidad promedio en horas pico: ___ km/h
  - Velocidad promedio en horas valle: ___ km/h
  - Velocidad promedio en horario nocturno: ___ km/h

- **Tercer Anillo:**
  - Velocidad promedio en horas pico: ___ km/h
  - Velocidad promedio en horas valle: ___ km/h
  - Velocidad promedio en horario nocturno: ___ km/h

- **Cuarto Anillo y Periférico:**
  - Velocidad promedio en horas pico: ___ km/h
  - Velocidad promedio en horas valle: ___ km/h
  - Velocidad promedio en horario nocturno: ___ km/h

- **Avenidas Radiales (del centro hacia afuera):**
  - Velocidad promedio en horas pico: ___ km/h
  - Velocidad promedio en horas valle: ___ km/h
  - Velocidad promedio en horario nocturno: ___ km/h

- **Calles Secundarias:**
  - Velocidad promedio general: ___ km/h

### 1.2 Factores de Corrección por Día de la Semana
**Multiplicadores de velocidad (1.0 = velocidad normal):**

- Lunes: ___ (ej: 0.85 si es 15% más lento)
- Martes: ___
- Miércoles: ___
- Jueves: ___
- Viernes: ___ (usualmente el más congestionado)
- Sábado: ___
- Domingo: ___

### 1.3 Factores Climáticos
**Multiplicadores de velocidad en condiciones especiales:**

- Lluvia ligera: ___ (ej: 0.8)
- Lluvia fuerte: ___ (ej: 0.6)
- Días con mucho sol (calor extremo): ___
- Temporada de lluvias vs seca: ___

---

## 2. COMPORTAMIENTO DE PARADAS Y EMBARQUE

### 2.1 Tiempos de Parada
**Tiempo promedio que toma cada parada (en segundos):**

- Parada para 1 pasajero subiendo: ___ segundos
- Parada para 1 pasajero bajando: ___ segundos
- Parada para 2-3 pasajeros: ___ segundos
- Parada para 4+ pasajeros: ___ segundos
- Tiempo adicional cuando hay ancianos/discapacitados: ___ segundos
- Tiempo adicional cuando suben con bultos/compras: ___ segundos

### 2.2 Frecuencia de Paradas
**En promedio, cada cuántos metros/minutos ocurre una parada:**

- En el centro (Primer Anillo): Cada ___ metros o cada ___ minutos
- En Segundo Anillo: Cada ___ metros o cada ___ minutos  
- En Tercer Anillo: Cada ___ metros o cada ___ minutos
- En zonas periféricas: Cada ___ metros o cada ___ minutos
- En avenidas principales: Cada ___ metros o cada ___ minutos

### 2.3 Variabilidad por Horarios
**¿Cómo cambia la frecuencia de paradas según la hora?**

- Horas pico (más demanda): Factor multiplicador ___
- Horas valle: Factor multiplicador ___
- Horario escolar (entrada/salida): Factor multiplicador ___

---

## 3. COMPORTAMIENTO DE CONDUCTORES (MICREROS)

### 3.1 Patrones de Conducción
**Comportamientos observados que afectan los tiempos:**

- **Velocidad por encima del límite:**
  - ¿Qué porcentaje conducen más rápido de lo permitido? ___%
  - ¿Cuánto más rápido en promedio? ___% sobre el límite

- **Detenciones no planificadas:**
  - Tiempo promedio perdido por buscar pasajeros: ___ segundos por km
  - Tiempo promedio perdido en semáforos (por exceso de velocidad): ___ segundos por semáforo

- **Variabilidad por estado de ánimo:**
  - Factor de velocidad cuando están "apurados/enojados": ___ (ej: 1.15)
  - Factor de velocidad cuando van "tranquilos": ___ (ej: 0.95)

### 3.2 Infracciones Comunes que Afectan Tiempo
**Frecuencia y tiempo perdido:**

- Paradas en lugares no permitidos: ___% de las paradas, ___ segundos extra
- Maniobras peligrosas que generan tráfico: ___% de probabilidad, ___ segundos perdidos
- No respetar semáforos: ___% del tiempo, ___ segundos ganados/perdidos

---

## 4. DATOS DE TRÁFICO Y CONGESTIÓN

### 4.1 Puntos de Congestión Críticos
**Ubicaciones específicas donde siempre hay tráfico lento:**

1. **Intersección/Zona:** ___________
   - Tiempo adicional promedio: ___ minutos
   - Horarios más afectados: ___

2. **Intersección/Zona:** ___________
   - Tiempo adicional promedio: ___ minutos
   - Horarios más afectados: ___

3. **Intersección/Zona:** ___________
   - Tiempo adicional promedio: ___ minutos
   - Horarios más afectados: ___

[Continuar para al menos 10 puntos críticos más importantes]

### 4.2 Patrones de Tráfico por Horas
**Nivel de congestión (escala 1-10, donde 10 = completamente congestionado):**

- 6:00 AM: ___
- 7:00 AM: ___
- 8:00 AM: ___
- 9:00 AM: ___
- 10:00 AM: ___
- 11:00 AM: ___
- 12:00 PM: ___
- 1:00 PM: ___
- 2:00 PM: ___
- 3:00 PM: ___
- 4:00 PM: ___
- 5:00 PM: ___
- 6:00 PM: ___
- 7:00 PM: ___
- 8:00 PM: ___
- 9:00 PM: ___

### 4.3 Eventos Especiales
**Factores que afectan el tráfico regularmente:**

- **Días de mercado:** ¿Qué días? ___, Factor de demora: ___
- **Eventos deportivos:** Factor de demora: ___
- **Días de pago (quincena/fin de mes):** Factor de demora: ___
- **Festividades locales:** Lista de fechas y factor de impacto: ___
- **Inicio/fin de clases:** Fechas y factor de impacto: ___

---

## 5. DATOS DE RUTAS ESPECÍFICAS

### 5.1 Rutas de Ejemplo para Análisis
**Seleccionar 3-5 rutas más importantes y para cada una proporcionar:**

**RUTA 1: [Nombre/Número de la ruta]**
- Punto de inicio: ___
- Punto final: ___
- Distancia total: ___ km
- Tiempo promedio total en horas pico: ___ minutos
- Tiempo promedio total en horas valle: ___ minutos
- Número promedio de paradas: ___
- Anillos que cruza: ___
- Puntos más lentos de la ruta: ___

**RUTA 2: [Nombre/Número de la ruta]**
[Mismos datos...]

**RUTA 3: [Nombre/Número de la ruta]**
[Mismos datos...]

### 5.2 Segmentación de Rutas
**Para cada ruta, dividir en segmentos y proporcionar:**

- **Segmento Centro → Segundo Anillo:** ___ km, ___ minutos promedio
- **Segmento Segundo → Tercer Anillo:** ___ km, ___ minutos promedio
- **Segmento Tercer → Cuarto Anillo:** ___ km, ___ minutos promedio
- **Segmento en zona periférica:** ___ km, ___ minutos promedio

---

## 6. DATOS PARA VALIDACIÓN Y CALIBRACIÓN

### 6.1 Mediciones de Referencia
**Viajes de prueba para validar el sistema:**

Realizar al menos 10 viajes en diferentes rutas y horarios, registrando:
- Hora de inicio exacta: ___
- Hora de llegada exacta: ___
- Número de paradas realizadas: ___
- Incidentes que causaron demora: ___
- Distancia según GPS: ___ km
- Ruta utilizada: ___

### 6.2 Comparación con Estimaciones Actuales
**¿Existen estimaciones actuales que la gente usa?**

- ¿Los conductores dan estimaciones? ¿Qué tan precisas son?
- ¿Hay aplicaciones locales? ¿Qué precisión tienen?
- ¿Los usuarios ya tienen expectativas de tiempo? ¿Cuáles?

---

## 7. DATOS PARA INTEGRACIÓN CON GOOGLE MAPS

### 7.1 Verificación de Cobertura
**Probar y reportar:**

- ¿Google Maps tiene datos de tráfico en tiempo real para Santa Cruz? (Sí/No)
- ¿Qué tan precisos son los datos de tráfico de Google Maps comparado con la realidad?
- ¿Google Maps conoce las calles donde circulan los micros?
- ¿Hay restricciones o calles que Google Maps no considera?

### 7.2 APIs de Google Maps Relevantes
**Investigar y probar:**

- **Distance Matrix API:** ¿Proporciona tiempos realistas para las rutas de micros?
- **Directions API con tráfico:** ¿Los tiempos son precisos?
- **Roads API:** ¿Puede ayudar con map-matching de las ubicaciones GPS?
- **Traffic API:** ¿Proporciona datos útiles para Santa Cruz?

---

## 8. DATOS DE CONTEXTO URBANO

### 8.1 Infraestructura de Semáforos
- Número promedio de semáforos por kilómetro en cada anillo: ___
- Tiempo promedio de ciclo de semáforos: ___ segundos
- ¿Los semáforos están sincronizados? (Sí/No) ¿En qué avenidas?

### 8.2 Características de Calles
- **Ancho promedio de calles en cada anillo:** ___
- **Número de carriles típico:** ___
- **¿Hay carriles exclusivos para transporte público?** ___
- **¿Existen restricciones horarias en algunas calles?** ___

### 8.3 Patrones de Demanda de Pasajeros
- **Horas de mayor demanda:** ___
- **Zonas de mayor demanda:** ___
- **¿Hay diferencias entre días laborales y fines de semana?** ___

---

## 9. RECOMENDACIONES PARA RECOPILACIÓN DE DATOS

### 9.1 Métodos Sugeridos
1. **Observación directa:** Cronometrar viajes en diferentes rutas y horarios
2. **Aplicaciones de GPS:** Usar apps como Waze o Google Maps durante los viajes
3. **Encuestas a conductores:** Preguntarles sobre tiempos típicos y variaciones
4. **Encuestas a usuarios frecuentes:** Conocer sus expectativas y experiencias
5. **Análisis de mapas:** Usar Google Maps para medir distancias y revisar tráfico

### 9.2 Datos Mínimos Aceptables
Si no es posible obtener todos los datos, priorizar:

1. **CRÍTICOS (obligatorios):**
   - Velocidades promedio por anillo en horas pico/valle
   - Tiempo promedio de paradas
   - Frecuencia de paradas por zona
   - 3 rutas de ejemplo completamente documentadas

2. **IMPORTANTES:**
   - Factores de corrección por día de semana
   - Principales puntos de congestión
   - Comportamiento básico de conductores

3. **DESEABLES:**
   - Todos los demás datos para mayor precisión

---

## 10. FORMATO DE ENTREGA

Una vez recopilados los datos, organizarlos en el siguiente formato:

```
DATOS_ETA_SANTA_CRUZ.md
├── Velocidades por zona y horario
├── Tiempos y frecuencia de paradas  
├── Factores de corrección
├── Rutas de ejemplo detalladas
├── Puntos de congestión
├── Validaciones realizadas
└── Observaciones adicionales
```

---

**NOTA:** Estos datos servirán para implementar un sistema ETA que será extensible hacia versiones más avanzadas con Machine Learning, análisis de patrones complejos, y procesamiento en el backend. El sistema inicial será conservador pero podrá evolucionar con más datos y tecnología.

**PLAZO SUGERIDO:** 2-3 semanas para recopilación completa, o 1 semana para datos mínimos críticos.

---

### PREGUNTA ADICIONAL SOBRE GOOGLE MAPS APIs

¿Quieres que investigue qué APIs específicas de Google Maps podrían ser más útiles para nuestro sistema ETA, considerando las características específicas de Santa Cruz de la Sierra?
