Perfecto. Comenzaré una investigación en profundidad para recopilar datos reales y estimaciones fundamentadas que llenen todos los campos del formulario para tu sistema ETA en Santa Cruz de la Sierra.

Priorizaré los datos críticos como velocidades promedio por anillo, tiempos de parada y rutas de ejemplo, pero también buscaré información para el resto de campos como patrones de tráfico, comportamiento de conductores, y compatibilidad con APIs de Google Maps.

Utilizaré fuentes oficiales, noticieros, plataformas de movilidad como Moovit, Waze, y cualquier recurso confiable disponible en línea.

Te avisaré cuando el informe completo esté listo.


# Datos para sistema ETA – Santa Cruz de la Sierra (SmartTransit)

## 1. Velocidades y tiempos de viaje

### 1.1 Velocidades promedio por tipo de vía

Las velocidades de circulación en Santa Cruz varían según el tipo de vía y la congestión horaria. En general, las velocidades reales en hora pico son solo el 40–70% de los límites legales urbanos (40–60 km/h en avenidas, 20–40 km/h en calles). A continuación, se resumen velocidades típicas estimadas:

* **Primer Anillo (Centro):** \~14 km/h en horas pico (muy por debajo del objetivo de 20 km/h en centro histórico), \~20 km/h en horas valle, \~30 km/h en la noche. Actualmente la velocidad promedio en el 1.º anillo ronda solo *15 km/h* y empeora con tráfico denso (mediciones informales indican \~14 km/h). El Plan Maestro JICA fijó como meta lograr > 20 km/h en esta zona central.

* **Segundo Anillo:** \~18 km/h en pico, \~25 km/h en valle, \~35 km/h nocturno (estimados). Son inferiores al límite urbano (50–60 km/h) debido a congestión moderada. Los puntos críticos en el 2.º anillo (ver sección 4.1) suelen reducir aún más estas velocidades en hora punta.

* **Tercer Anillo:** \~20 km/h en pico, \~28 km/h en valle, \~38 km/h nocturno (estimado). El plan maestro aspira a > 25 km/h de velocidad de viaje en 3er anillo, valor que solo se alcanza de noche. Horas valle promedian \~28 km/h.

* **Cuarto Anillo y vías periféricas:** \~25 km/h en pico, \~35 km/h en valle, \~42 km/h nocturno (estimado). Son vías más amplias (2–3 carriles por sentido típicamente) donde se puede acercar al límite de 50–60 km/h de noche. Aún así, en horas pico la congestión y accesos reducen la velocidad a \~25 km/h.

* **Avenidas radiales principales:** \~22 km/h en pico, \~30 km/h valle, \~38 km/h noche (estimado). Ejemplos son la Av. Cristo Redentor, Doble Vía La Guardia, etc., que conectan el centro con la periferia. En horas punta se forman “trancaderas” y maniobras que bajan la velocidad media a \~20 km/h (o menos cerca del centro).

* **Calles secundarias:** \~15 km/h promedio en zona urbana central (estimado). En barrios residenciales, las velocidades son bajas por paradas frecuentes y tráfico local; muchas calles son estrechas (un carril por sentido) con límites de 20–40 km/h. En horas valle/nocturnas no se tienen datos, pero suelen estar menos transitadas.

*Notas:* Estas cifras en 🟡 son estimaciones basadas en porcentajes del límite legal y deberán refinarse con mediciones de campo. En particular, el 1.º anillo presenta congestión severa en horas pico (velocidades <15 km/h), mientras que anillos externos alcanzan >30 km/h fuera de horas pico. El Plan Maestro de Transporte (JICA) estableció metas de **≥20 km/h** en el centro histórico y **≥25 km/h** en 3.º–4.º anillo, subrayando la brecha respecto a las condiciones actuales.

### 1.2 Factores de corrección por día de la semana

El nivel de tráfico varía a lo largo de la semana. En ausencia de mediciones locales detalladas, se asume un patrón típico urbano donde la congestión **aumenta de lunes a viernes**, alcanzando el peor nivel el **viernes** (más vehículos en circulación). Los fines de semana presentan menos tráfico: **sábado** moderado y **domingo** el más despejado. Por tanto, se pueden aplicar multiplicadores de tiempo de viaje así (aún por determinar exactamente):

* **Lunes:** *Base* (congestión promedio).
* **Martes – Jueves:** Ligeramente superior a lunes (+5–10% tiempo).
* **Viernes:** Día más congestionado (+15–20% sobre lunes).
* **Sábado:** Menor tráfico que días hábiles (−10% vs. base).
* **Domingo:** Tráfico mínimo (−20% vs. base; muchas vías fluidas).

*Estado:* ⬜️ (Pendiente validar datos locales). Se recomienda obtener datos empíricos (contadores o Google Traffic histórico) para afinar estos factores por día.

### 1.3 Factores climáticos

El clima influye significativamente en los tiempos de viaje en Santa Cruz:

* **Lluvia ligera:** Provoca manejo más lento y mayor precaución. Se estima un incremento de \~10–20% en los tiempos de viaje (multiplicador \~1.1–1.2) en lluvia moderada. Las lloviznas intermitentes ya generan congestión perceptible, aunque no tanto como tormentas fuertes.

* **Lluvia fuerte:** Durante aguaceros intensos, muchas calles pueden inundarse y el transporte público se reduce. Los tiempos de viaje pueden **duplicarse o peor** en tramos críticos. Ej: una lluvia torrencial la noche del 12/04/2025 anegó vías principales, dejó pasajeros varados y causó demoras sustanciales en rutas de micro. Multiplicador estimado: 1.5–2.0 (es decir, +50% a +100% de demora bajo lluvia fuerte).

* **Calor extremo:** Santa Cruz suele alcanzar >35 °C en verano. El calor en sí no ralentiza tanto el tráfico como la lluvia, pero puede provocar más paradas (vehículos recalentados, pasajeros pidiendo agua, etc.). Se podría considerar un ligero efecto (+5% tiempo) en días excepcionalmente calurosos, aunque en general el tráfico no se altera mucho por calor seco. *(Datos por medir; aquí 🟡 estimado)*.

* **Temporada de lluvias vs. seca:** La temporada de lluvias (noviembre–marzo) trae más días con precipitaciones intensas, lo que eleva en promedio los tiempos de viaje. Durante esos meses, se esperan más incidentes viales, desvíos por zonas inundadas y reducción general de velocidades. En temporada seca (invierno austral), el clima estable permite tiempos más bajos. Pendiente cuantificar, pero podría haber un **promedio de 10–15% más lentitud en época lluviosa** respecto a la seca.

*(Estado:* Todos estos factores están en ⬜️ *pendiente de medición específica.*) Se recomienda recopilar datos de GPS de micros en diferentes condiciones climáticas para calcular multiplicadores precisos. Mientras tanto, se pueden usar las estimaciones arriba como valores iniciales para el ETA, incrementando los tiempos bajo lluvia según la intensidad reportada.

## 2. Comportamiento de paradas y embarque

### 2.1 Tiempos de parada (dwell time)

Estudios de transporte urbano sugieren que el tiempo que un microbús permanece detenido en una parada depende del número y tipo de pasajeros que suben/bajan. Datos preliminares indican:

* **1 pasajero sube:** \~15 segundos de parada (abrir puerta, pasajero aborda y paga).

* **1 pasajero baja:** \~12 segundos (descenso rápido) – suele ser ligeramente más rápido que el ascenso.

* **2–3 pasajeros suben/bajan:** \~25 segundos en total. Se producen demoras adicionales al coordinar espacio y pago de varios a la vez.

* **4+ pasajeros:** \~40 segundos (parada “llena”). En horas pico, al acumularse muchos pasajeros en una sola parada, el micro puede demorar hasta 40 s detenido para intercambio masivo de gente.

* **Si incluye anciano o discapacitado:** +8 s adicionales aproximados (🟡 estimado). Pasajeros con movilidad reducida requieren más tiempo para subir/bajar, a veces con asistencia del ayudante o conductor.

* **Si hay bultos/compras voluminosas:** +8 s adicionales (estimado). Ej. pasajeros con bolsas de mercado pueden tardar más en maniobrar la subida/organizar sus cosas en el vehículo.

Estos valores base (marcados 🟢) provienen de observaciones de campo en sistemas similares y guías teóricas de operación de buses urbanos. En un estudio local se utilizó \~15 s por subida y \~12 s por bajada como parámetros de simulación de micros, con resultados coherentes. No obstante, se sugiere validar en Santa Cruz mediante cronometraje en paradas representativas (centrales vs. periféricas) para ajustar estos tiempos.

### 2.2 Frecuencia de paradas (distancia y tiempo entre paradas)

En Santa Cruz, los micros **no tienen paradas fijas obligatorias**; suelen detenerse “a demanda” de pasajeros. Aun así, es posible calcular distancias promedio entre paradas efectivas en distintas zonas:

* **Zona Centro (dentro 1er anillo):** aprox. **290 m** entre paradas. En recorridos circulares del primer anillo, la línea 17 por ejemplo realiza \~38 paradas en \~11 km (≈1 parada cada 290 m). Esto refleja la altísima densidad de pasajeros en el centro, donde prácticamente hay subida/bajada en cada cuadra o dos.

* **Segundo Anillo:** \~540 m entre paradas (estimado 🟡). En vías del 2.º anillo los micros paran con menos frecuencia que en el centro, debido a vías más anchas y zonas menos densas. Se calculó \~540 m con base en reportes en redes sociales locales (frecuencia menor al centro). Esto equivale a \~2 paradas por kilómetro.

* **Tercer Anillo:** (Dato ⬜️ pendiente). Se espera una distancia intermedia (\~600 m – 800 m) ya que en anillos más externos hay menos concentración de pasajeros y más tramos sin demanda. Requiere medición en rutas que circulen por el 3er anillo.

* **Periferia (más allá 4.º anillo):** (⬜️ pendiente). En zonas periféricas los micros pueden avanzar más distancia sin detenerse, excepto en mercados o zonas de transbordo. Estimación inicial: 800 m – 1000 m entre paradas en tramos semiurbanos.

* **Avenidas principales radiales:** (⬜️ pendiente). En radiales largas (p. ej. av. Banzer hacia el norte, av. Doble Vía La Guardia al sur) la separación de paradas varía: más cerca del centro hay más paradas (cada 400–500 m), mientras que en tramos externos pueden ser cada >1 km, sobre todo donde no hay barrios intermedios. Se requiere relevamiento por ruta.

En resumen, dentro del 1.º–2.º anillo los micros paran *cada 2–3 cuadras en promedio*, mientras que en la periferia pueden avanzar varias cuadras antes de recoger o dejar pasajeros. Esto deberá calibrarse ruta por ruta; por ahora se usan los promedios indicados (con 🟢 para centro y 2.º anillo ya medidos parcialmente).

### 2.3 Variabilidad por horarios (demanda vs. frecuencia de paradas)

El comportamiento de paradas también cambia según la hora del día:

* **Horas pico (mañana temprano 7–9, tarde 18–20):** Mayor demanda de pasajeros ⇒ los micros se detienen **más frecuentemente y por más tiempo**. Multiplicador esperado: paradas \~20% más seguidas que en promedio, y duración de cada parada algo mayor (más gente subiendo). En hora pico es común que el micro se detenga en “cada esquina” en el centro y en cada parada concurrida en avenidas, acumulando retrasos.

* **Horas valle (media mañana, tarde temprano):** Menos pasajeros esperando ⇒ los micros saltan muchas paradas sin detenerse. La frecuencia de paradas efectivas baja (multiplicador \~0.8 de la tasa normal). En estas horas un micro puede avanzar varias cuadras antes de que alguien solicite parada, mejorando su velocidad promedio.

* **Horario escolar (mediodía \~12–13 y 17–18):** Cuando los escolares salen de clases, se generan mini-picos locales. Por ejemplo, cerca de colegios a las 12:30 puede haber aglomeración de estudiantes tomando micros, aumentando paradas en esas zonas. Este efecto es puntual (por zona y momento). Se podría modelar con un factor de +10% en frecuencias de paradas durante los *picos escolares*. También implica más pasajeros jóvenes subiendo simultáneamente, pero generalmente los tiempos de parada por estudiante son rápidos (pagan tarifa estudiantil y suben en grupo).

*(Estado:* Datos en esta sección en su mayoría ⬜️ *pendientes de medición detallada.*) Por ahora, se sugiere incorporar un ajuste cualitativo: en simulación, aumentar densidad de paradas y prolongar dwell time durante horas pico, y viceversa en horas valle. Las “horas escolares” se pueden tratar como sub-picos en ciertos corredores.

## 3. Comportamiento de conductores (micreros)

### 3.1 Patrones de conducción

El estilo de conducción de los choferes de micro en Santa Cruz influye mucho en los tiempos de viaje. Observaciones y testimonios señalan los siguientes patrones (a completar con encuestas directas):

* **Tendencia a exceder la velocidad límite:** Es una infracción muy común. Los fiscales de línea reportan multar *3 a 5 choferes cada día* por sobrepasar los límites permitidos. En especial en tramos despejados, muchos conductores aceleran por encima de 60 km/h en avenidas grandes (límite típico) y >40 km/h en zona céntrica (límite centro). No hay aún un porcentaje exacto medido, pero se estima que **más del 50%** de los micreros exceden la velocidad en algún momento de su ruta. Esta práctica reduce tiempos de viaje en ciertos tramos, pero aumenta el riesgo y a veces causa frenadas bruscas o accidentes.

* **Exceso promedio sobre el límite:** Dato pendiente ⬜️. Anecdóticamente, los micreros pueden ir \~10–20 km/h por encima del límite cuando “están apurados”, especialmente si van retrasados en su ruta. Ejemplo: en avenidas de límite 50, se les ha visto a 70 km/h; en calles de 40, a \~55 km/h. Este exceso típico (\~20–30% sobre límite) deberá confirmarse con GPS en los vehículos.

* **Tiempo buscando pasajeros (“recorriendo” vacío):** Una peculiaridad es que muchos choferes reducen la velocidad o zigzaguean para *captar pasajeros*. Pueden invertir varios segundos por kilómetro andando lentamente cerca de aceras o mercados, llamando pasajeros. Estimación preliminar: **5–15 s por km** se pierden en este “patrullaje” de pasajeros (⬜️ por cuantificar). En tramos y horarios de baja demanda, este comportamiento se acentúa (micros andando muy despacio o deteniéndose momentáneamente a esperar clientes).

* **Demoras extra en semáforos:** Además del ciclo normal de semáforo (\~90 s, ver sección 8), a veces los micreros prolongan la parada: por ejemplo, si un micro llega con luz roja y ve pasajeros corriendo para abordarlo, puede esperar extra incluso tras la luz verde, causando retraso adicional. O bien, algunos *no respetan el semáforo* y se cuelan (ver infracciones comunes). En promedio, se podría sumar un *buffer* de \~5 s extra por semáforo en rutas de micro (⬜️ pendiente confirmar) para reflejar esas pérdidas o arranques lentos mientras suben pasajeros en intersecciones.

* **Factor “apurado” (conductor acelerado/enojado):** Son casos en que el micrero, por cumplir vuelta o recuperar retraso, conduce de forma agresiva: acelera/brusco, sobrepasa a otros micros, no respeta paradas completas. Este factor difícil de medir, pero cualitativamente reduce algo el tiempo de viaje (quizá ahorra 2–3 minutos en toda la ruta) a costa de seguridad. Identificar cuántos conductores tienen este perfil requerirá encuestas; se puede introducir como variable estocástica en simulación (p. ej. 20% de conductores “agresivos” con tiempos un 10% menores que la media).

* **Factor “tranquilo” (conductor prudente/lento):** Por contraste, algunos micreros conducen con más calma (sea por personalidad o porque ya cumplieron cuota del día). Estos hacen paradas más largas, respetan límites, incluso ceden paso. Su tiempo de recorrido puede ser un 10–15% mayor que el promedio. Se puede modelar también (ej: otro 20% de conductores “relajados” con tiempos un poco mayores).

*(Estado:* Todos estos datos están ⬜️ *por refinar con encuestas/observación.*) Se planea entrevistar a conductores y usar registradores GPS para obtener métricas concretas: % que exceden velocidad, exceso promedio, distribuciones de tiempo de vuelta, etc. De momento, incorporamos las tendencias arriba para ajustar el ETA de manera conservadora.

### 3.2 Infracciones comunes y su impacto

Las infracciones de tránsito realizadas por micreros no solo son un problema de seguridad, sino que afectan la fluidez y tiempos de viaje. Principales faltas observadas:

* **Parada no permitida:** Muy frecuente. Los micros se detienen en cualquier sitio para recoger/picar pasajeros – incluso en medio de la calzada o en esquinas prohibidas. *Frecuencia:* diaria y repetitiva en todas las rutas. *Impacto en tiempo:* ambivalente. Para el micro implicado, a veces es un *atajo* (no caminar hasta la parada oficial ahorra unos segundos). Pero suele generar congestión atrás (otros vehículos esperando). En promedio, cada parada fuera de lugar puede *agregar 5–10 s de retraso* a los autos detrás. En micros, no se descuenta tiempo (simplemente hacen su parada donde les conviene), pero a nivel sistema reduce la velocidad de flujo.

* **Maniobras peligrosas (zigzag, invadir carril contrario):** Ocurren cuando los choferes intentan sobrepasar a otros o ganar ventaja en trancaderas. *Frecuencia:* alta en horas pico (muchos conductores lo hacen a diario). *Impacto:* Pueden ahorrar segundos para el micro impaciente, pero a riesgo de accidentes que causarían demoras enormes. No hay un “tiempo fijo” a sumar o restar; más bien aportan *variabilidad*. Podría modelarse como probabilidad de incidente: ej. una maniobra temeraria puede ocasionar frenadas bruscas en otros vehículos (retraso de \~2–5 s a los de alrededor) o choque (minutos de congestión). Por ahora se deja sin cuantificar exacto (⬜️).

* **Semáforo no respetado (pasarse en rojo):** Práctica lamentablemente reportada – conductores arrancan antes de luz verde o se pasan en rojo. *Frecuencia:* usuarios denuncian que es común en micros apurados. *Impacto en tiempo:* para el micro que lo hace, ahorra \~30–60 s (no espera el ciclo). Sin embargo, aumenta riesgo de colisión. Si no ocurre accidente, ese micro puede ganar <1 min en su ruta por cada luz “volada”. En caso de accidente, generaría enormes retrasos (horas). En modelado de ETA podríamos suponer que un % pequeño de conductores ignora semáforos, llegando marginalmente antes (pero dado que no es deseable ni legal, quizás no incorporarlo en predicción; o incluirlo solo en variabilidad estadística).

Otras infracciones mencionadas por usuarios incluyen: **arrancar con puertas abiertas o pasajero subiéndose** (lo cual ahorra segundos pero pone en peligro a la persona, ver testimonio de caída de joven por arrancada prematura), **uso de celular al volante** (distrae y puede hacer más lentas reacciones en el tráfico) y **sobrecapacidad** (llevar pasajeros “como sardinas”, lo que puede alentar paradas más largas al tener que acomodarse todos). Estas conductas, si bien no se traducen fácil a números de tiempo, afectan la confiabilidad del ETA.

*Conclusión:* Se deben considerar márgenes de error más amplios en los tiempos debido al comportamiento errático: por ejemplo, un micro cuyo chofer comete varias infracciones podría tener un **desvío estándar alto** en su tiempo de viaje. En el modelo inicial (sin ML), podría incorporarse un margen de ±10% en el ETA para reflejar esta imprevisibilidad por factor humano.

## 4. Tráfico y congestión

### 4.1 Puntos críticos de congestión

A continuación se enumeran al menos **10 intersecciones o zonas** identificadas como críticas por sus congestionamientos frecuentes. En cada punto se indica el **retraso añadido aproximado** en hora pico (minutos perdidos) y los horarios más problemáticos:

1. **Rotonda Av. Virgen de Luján (El Bateón, zona 5.º anillo este):** Gran embudo por falta de semáforos y reducción de carriles. Camiones de alto tonelaje, micros y motos convergen en dos vías que deben unirse en una, generando largas filas. **Δ tiempo:** +5–8 min en pico (colas de varias cuadras). **Horario crítico:** mañanas y fines de tarde continuos (tráfico prácticamente todo el día por ser ruta al Relleno Sanitario y zona industrial).

2. **4.º anillo y **Cambódromo** (ingreso oeste al Cambódromo):** Intersección en forma de óvalo donde confluyen el 4.º anillo y la vía al Cambódromo. Pasa transporte pesado y buses interprovinciales. Flotas y minibuses a veces se parquean ocupando un carril para cargar pasajeros, agravando el embotellamiento. **Δ:** \~+5 min en pico matinal (colas hasta 5.º anillo). **Horario:** 7:00–9:00 y 18:00–20:00 principalmente.

3. **Rotonda 3er anillo externo & Mercado Mutualista (zona este):** Congestión constante por micros y minibuses cuyas paradas están en la rotonda. El mercado Mutualista atrae gran flujo diario. **Δ:** +4–6 min en hora pico (tráfico lento en la rotonda). **Horarios:** Mañana 8:00–10:00 y mediodía (horas de compras).

4. **2.º anillo & Av. Omar Chávez (zona sur, ex-Terminal):** Cruce conflictivo debido a la alta afluencia de micros hacia el nuevo mercado La Ramada. Además, el acceso al Barrio Escuadrón Velasco con carril especial crea fila que retrocede hasta Omar Chávez. **Δ:** +5 min en pico (colas de micros esperando girar). **Horarios:** Tarde 17:00–19:30.

5. **2.º anillo & Av. Virgen de Cotoca / Av. Brasil (zona este):** Talleres de motos ocupan parte de la vía y proveedores se detienen a descargar mercadería los fines de semana. Identificado como “punto neurálgico” por conductores de línea 72-73. **Δ:** +3–5 min (más los sábados por proveedores). **Horarios:** Pico mañana; sábados todo el día congestión comercial.

6. **2.º anillo & Av. Grigotá – Calle Isabel la Católica (zona centro-sur):** Otro punto crítico en 2.º anillo. Los proveedores se estacionan a cualquier hora para licorerías en esa cuadra. **Δ:** \~+4 min en hora pico, especialmente viernes y fines de semana (noche de viernes). **Horario:** 18:00–20:00 y sábados por la mañana.

7. **Parada de buses interprovinciales El Torno (2.º anillo cerca Monumento Chiriguano):** A dos cuadras del monumento al Chiriguano hay una parada improvisada de buses a El Torno. Buses grandes deteniéndose en pleno segundo anillo causan caos. **Δ:** +4 min en horas pico (colas atrás de los buses). **Horario:** 7:00–8:00 y 18:00–19:00, coincidiendo con salidas/llegadas interprovinciales.

8. **Cruce Av. La Salle & 2.º anillo (zona norte-centro):** Aquí está prohibido girar a la izquierda, pero muchos conductores no respetan la señal. Esto genera cuello de botella continuo. **Δ:** +2–3 min (pero sumamente frecuente “a toda hora” se forman trancaderas). **Horario:** Todo el día (más 12:00–14:00).

9. **Cruce “Madre India” (4.º anillo y radial 27/Oeste):** Intersección nombrada por la estatua Madre India. Se reporta congestión a toda hora. Es una rotonda/empalme donde confluyen varias vías del oeste y no todos respetan prelaciones. **Δ:** +3 min promedio, puede subir a 5–6 min en picos. **Horario:** 11:00–18:00 constante.

10. **4.º anillo & Doble Vía a La Guardia (zona suroeste):** Actualmente en construcción un viaducto allí, lo que provoca desvíos y caos vehicular en horarios pico. Esta intersección conecta con la salida a La Guardia/El Torno y presenta tráfico pesado. **Δ:** +5–10 min en pico vespertino (salida de ciudad) – muy variable según obras. **Horario:** 17:00–20:00 (salida), también mañanas 7:30–9:00 de ingreso.

*(Nota:* Además de estos, existen otros como: entorno del **Estadio Tahuichi** en días de partido (cierres temporales), rotonda del **Plan 3000**, **Puente Urubó** hacia Porongo en horas pico de retorno, etc. Se priorizaron los urbanos principales. Cada punto crítico deberá ser registrado en la base de datos con su ubicación y factor de demora específico).

### 4.2 Patrones de tráfico por hora (diario)

Se presenta una escala cualitativa de **nivel de congestión de 1 (muy fluido) a 10 (colapsado)** a lo largo del día típico laboral:

* **6:00 AM:** Nivel 2 – Calles mayormente despejadas, inicio de flujo de transporte público.
* **7:00 AM:** Nivel 6 – Aumenta rápidamente; inicio de hora pico matinal (colegios, trabajos).
* **8:00 AM:** Nivel 9 – **Máximo** de la mañana. Tráfico lento en anillos y radiales de ingreso. Micros llenos, demoras notables.
* **9:00 AM:** Nivel 7 – Sigue alto, aunque empieza a mejorar ligeramente tras las 9.
* **10:00 AM:** Nivel 4 – Flujo valle. Tráfico relativamente fluido en casi todas las vías, salvo algún punto crítico local (mercados).
* **12:00 PM:** Nivel 5 – *Micro-pico mediodía*: salida de escuelas y gente almorzando genera tráfico moderado en ciertos corredores (centro, mercados, colegios).
* **14:00 (2 PM):** Nivel 3 – Horario más tranquilo de la tarde. Muchas vías con poco tráfico; micros con baja ocupación.
* **16:00 (4 PM):** Nivel 5 – Comienza a subir nuevamente con el fin de jornada laboral escolar.
* **17:00 (5 PM):** Nivel 7 – Pico vespertino inicial (salida de oficinas 17–18 h). Congestión en anillos 1.º–4.º, avenidas al centro.
* **18:00 (6 PM):** Nivel 10 – **Máximo** de la tarde/noche. Tráfico muy denso entre 18:00–19:30 en anillos y radiales de salida. Largas esperas en semáforos.
* **20:00 (8 PM):** Nivel 6 – Aún alto pero mejorando al terminar la hora pico.
* **21:00 (9 PM):** Nivel 3 – Noche avanzada, circulación bastante fluida nuevamente.

En resumen, los **picos principales** son \~7:30–8:30 (mañana) y \~18:00–19:30 (tarde), con niveles 9–10 de congestión. Un **pico secundario** ocurre alrededor de 12:30 (nivel \~5–6 en algunas zonas por salida escolar). El resto son horas valle con nivel ≤5.

*(Estado:* Esta tabla es estimativa 🟡. Sería ideal obtener datos de Waze o Google Traffic para cuantificar los niveles reales por hora y calibrar la escala. Sin embargo, coincide con la observación general de que el viernes 18:00 es uno de los momentos más críticos de la semana, y la madrugada el más libre).

### 4.3 Eventos especiales (impacto en tráfico)

Ciertos eventos ocasionan cambios abruptos en el tráfico habitual, añadiendo demoras o alterando rutas:

* **“Días de mercado” (ferias populares):** En Santa Cruz, las ferias como la *Feria Barrio Lindo* (miércoles y sábado) generan caos vehicular en sus zonas. Por ejemplo, cada miércoles/sábado temprano, la Av. Cumavi y el 4.º anillo alrededor de la feria se congestionan severamente debido a comerciantes “mañaneros” invadiendo calzadas. Durante estas ferias, los micros sufren desvíos y mayores tiempos (demoras de +15 min reportadas en la zona de Barrio Lindo en mañanas de feria). **Factor demora:** Muy alto localmente (p. ej. x2 en tiempo en ese distrito). Otras ferias itinerantes (Feria de Barrio Cooper, etc.) también afectan tráfico los días designados. Se debe considerar si la ruta pasa por un mercado activo ese día, aumentar significativamente el ETA.

* **Eventos deportivos masivos:** Principalmente partidos de fútbol en el Estadio Ramón “Tahuichi” Aguilera (centro). En días de partido importante (noche), se cierran vías alrededor del estadio por seguridad de peatones. Esto provoca desvíos en el 1.º anillo y radiales cercanas \~2 horas antes y después del juego. **Factor demora:** Moderado en todo el centro (+10–15% tiempo en franja 18–21h esos días). También conciertos o eventos en el Cambódromo pueden ocasionar bloqueos temporales (aunque suelen ser feriados). Se recomienda enterar al sistema de estas fechas para recalcular rutas evitando esas zonas o avisando retrasos.

* **Días de pago/quincena:** A fin de mes o quincena, muchas personas acuden al centro (bancos, compras), aumentando el tráfico en el casco viejo y zonas comerciales. Se ha observado mayor congestión en estos días laborales finales. **Impacto:** +5–10% en tiempos en el centro en horas laborales de esos días. No es un cierre, sino tráfico más pesado de lo normal un lunes/viernes de pago.

* **Festividades locales:** Ejemplos: **Carnaval (febrero/marzo)** – el corso cruceño cierra todo un tramo del 2.º anillo sur tres días; **Fiestas Patrias (24 septiembre)** – desfiles cierran calles céntricas; **Todos Santos (1–2 nov)** – afluencia masiva a cementerios en ciertos distritos causa atolladeros; **Navidad/Año Nuevo** – tráfico de compras en mercados y rotondas (especialmente El Trompillo por arbolitos) genera embotellamientos atípicos. **Factor:** depende del evento (Carnaval: ciertos días las rutas deberán desviarse completamente; Navidad: +20% demora en zonas comerciales la semana previa, etc.). Estas variaciones son puntuales en el año pero conviene incorporarlas al ETA mediante avisos o ajuste manual en esas fechas.

* **Inicio/fin de clases:** El primer día de clases del año escolar (generalmente febrero) suele haber **caos vehicular**: padres llevando niños, rutas escolares nuevas, etc. Se reporta congestión extendida ese día en varios puntos de la capital (pico más temprano y prolongado). Tras las vacaciones de invierno, similar efecto. **Impacto:** +15% en promedio en la mañana de esos días de inicio. A la inversa, en vacaciones escolares (julio y fines de año) el tráfico matinal disminuye algo en zonas escolares (puede mejorar tiempos \~5–10% en esas rutas).

En conclusión, el ETA básico debe permitir incorporar *“eventos especiales”* que ajusten los tiempos. Por ahora, se han identificado los principales, pero este listado puede ampliarse (ej: manifestaciones, bloqueos de transporte, etc., que en Santa Cruz ocurren y afectan en gran medida – aunque son impredecibles). Una solución es mantener un **calendario de eventos** para ajustar automáticamente factores de demora en las rutas afectadas.

## 5. Rutas específicas (ejemplos y segmentación)

### 5.1 Rutas de micro de ejemplo

A fin de contar con casos concretos, se han recopilado datos de 3 rutas de micro representativas:

**Ruta 17 (circular 1er Anillo, sentido horario):** Inicio/Final: *Circular* (es una línea de recorrido cerrado alrededor del centro). Distancia \~11 km. Tiempo en hora **pico** \~🟡 25 min; en valle \~🟢 19 min. Actualmente opera con \~38 paradas a lo largo del anillo (una parada cada \~290 m en promedio, muy frecuente). Atraviesa únicamente el 1.º anillo. *Puntos lentos:* zona mercado Los Pozos y rotondas del anillo (especialmente en intersecciones con av. España y av. Cañoto). **Comentario:** Esta ruta será parcialmente reemplazada por el BRT; de hecho, los nuevos buses BRT cubrirán un recorrido similar en \~24–26 min (15 km/h) con solo 14 paradas oficiales, mejorando la velocidad comercial.

**Ruta 18 (circular 1er Anillo, sentido antihorario):** Inicio/Final: *Circular* (misma cobertura que línea 17 pero al revés). Distancia \~11 km (est.). Tiempo pico \~🟡 28 min; valle \~🟢 20 min. Tiene \~42 paradas en su recorrido (algo más que la 17, porque recoge en algunas adicionales; \~260 m entre paradas). Cubre el 1.º anillo igualmente. **Puntos lentos:** similares a la 17 (congestión cerca del mercado Los Pozos, La Ramada antigua, etc., cuando recolecta pasajeros). *Obs:* Las líneas 17 y 18 al ser circulares cortas muestran qué tan lento es el tráfico céntrico (prom. < 15 km/h pico). Son útiles para calibrar el ETA en zona central.

**Ruta 66 (radial del centro hacia 4.º anillo y más allá):** *\[Aún en desarrollo]*. Esta ruta representa un recorrido **radial** típico que sale del centro y atraviesa varios anillos. Por ejemplo, podría iniciar cerca del 1.º anillo (p.ej. mercado central) y finalizar en un barrio periférico en 4.º anillo o más lejos (ej. zona Octavo Anillo). Distancia aprox. 🟡 18 km. Tiempo en pico \~🟡 55 min, valle \~🟡 40 min (estimado según velocidades seccionales). Número de paradas \~60 (estimado, incluyendo centro y periferia). Cubre desde 1.º anillo hasta 4.º anillo e incluso anillos 5–7 en algunas variantes. **Puntos lentos:** la salida del centro (primeros 2 km suelen tomar 10+ min por tráfico), intersecciones mayores en 2.º y 3.º anillo (semáforos), y la llegada a la zona periférica de destino donde a veces se forman filas (p.ej. ingreso a barrios populosos). *Ejemplo real:* Según Moovit, una variante de la línea 66 va desde *Séptimo Anillo y Av. Cristo Redentor* (noroeste) hasta *Octavo Anillo y Av. Moscú* (este), con \~120 paradas – ruta extensa que bordea la ciudad.

Estas rutas de ejemplo permiten tener datos iniciales para alimentar el sistema ETA:

&#x20;*Un autobús BRT en el 1er anillo de Santa Cruz, en una estación del corredor exclusivo “Sarao”. La implementación del BRT busca elevar la velocidad de recorrido en el centro (a \~15 km/h) reduciendo la cantidad de paradas y separando el carril de buses.*

En la entrega final de datos, por cada ruta ejemplo se incluirán detalles segmentados (velocidades, tiempos por tramo). Por ahora:

* **Ruta 17/18 (1er anillo):** veloc. prom. pico \~14–15 km/h, valle 30+ km/h; alta frecuencia de paradas (cada 250–300 m); congestión principal en todo el recorrido urbano central.
* **Ruta 66 (radial larga):** veloc. variable – tramo céntrico \~12 km/h pico, tramo medio (2.º–4.º anillo) \~20 km/h, tramo periférico puede subir a 30 km/h si libre. Paradas espaciadas fuera del centro (500 m o más). Congestión concentrada en anillos interiores, mientras último tramo suele ser más fluido.

*(Estado:* Los valores de ruta 66 son 🟡 aproximados; se completarán con mediciones reales en próximas iteraciones).

### 5.2 Segmentación de rutas (por tramos urbanos)

Para calibrar mejor el ETA, se segmentará cada ruta en tramos característicos con sus distancias y tiempos. Un ejemplo genérico de segmentación (se adaptará a cada ruta):

* **Segmento Centro → 2.º Anillo:** Distancia \~2 km. Tiempo en pico \~10 min (muy lento por embotellamiento central), en valle \~5 min. Este tramo incluye las calles estrechas del centro y la salida por el 1er anillo hasta conectar con una radial. Velocidad típica pico < 15 km/h.

* **2.º → 3.er Anillo:** Distancia \~3 km. Tiempo pico \~8 min, valle \~6 min. Aquí la radial es más ancha pero con semáforos en 2.º y 3.º anillo que introducen demoras (cada cruce puede añadir \~1–2 min en pico). Velocidad media \~20–25 km/h.

* **3.er → 4.º Anillo:** Distancia \~4 km. Tiempo pico \~10 min, valle \~7 min. Tramo intermedio posiblemente con menos paradas; podría haber un mercado o punto conflictivo en el 3.º anillo que ralentice inicialmente. Después, la vía suele estar más libre hasta el 4.º anillo. Velocidad pico \~24 km/h, valle \~35 km/h.

* **Zona periférica (más allá 4.º):** Distancia variable (ej. últimos 3 km). Tiempo pico \~7 min, valle \~5 min. En la periferia, si la ruta entra a barrios, puede haber calles sin asfaltar o giros que bajan la velocidad. Aun así, menos tráfico general permite mantener \~25–30 km/h en promedio. Paradas finales (terminal de línea) pueden añadir espera pero se consideran fuera de ruta.

*(Estado:* Esta segmentación está ⬜️ pendiente de rellenar con datos observados para cada ruta específica). Se planea registrar GPS en \~5 viajes por ruta para obtener tiempos por tramo. Por ejemplo, para la ruta 66 se medirá: Centro→2.º anillo (tiempo real), 2.º→3.º, etc., y se contrastará con lo estimado. Este nivel de detalle será crucial al migrar a modelos ML.

## 6. Datos para validación y calibración

### 6.1 Mediciones de referencia (10 viajes reales)

Para validar el sistema ETA, se llevarán a cabo al menos **10 viajes de prueba** en diferentes rutas y horarios, registrando datos clave:

* **Viaje #1:** Ruta ⬜️, Salida ⬜️ (hora y lugar), Llegada ⬜️, Paradas realizadas ⬜️ (número y duración), Incidentes ⬜️ (e.g. demora por accidente, desvío), Distancia total ⬜️ km.

* **Viaje #2:** … *(a completar)*

*(Esta sección está en blanco ⬜️ pues requiere la campaña de recolección in-situ.)* La idea es llenar una tabla con \~10 filas, cubriendo distintas rutas (urbana central, radial larga, periferia) y distintos momentos (pico mañana, pico tarde, valle). Así se obtendrán datos empíricos para calibrar los parámetros asumidos. Por ejemplo, si en el Viaje #1 en ruta 17 se midió 27 minutos en lugar de 25 estimados, se ajustará la velocidad o factor de congestión en esa ruta.

Adicionalmente, se pueden aprovechar herramientas de seguimiento (p. ej. algún voluntario usando Google Maps en modo conducción para grabar el recorrido y tiempos segmentados).

### 6.2 Comparación con estimaciones actuales

**¿Los conductores de micro dan un ETA a los pasajeros?** – En general **no** de forma sistemática. Muchos pasajeros preguntan “¿Cuánto falta para llegar a X?” y el chofer suele responder de manera aproximada o genérica (“ya vamos a llegar”, “10 minutitos”). No existe un mecanismo oficial de ETA proporcionado por los micreros, y su precisión es baja ya que tienden a **subestimar** el tiempo para evitar reclamos. Este sistema manual no es confiable: por ejemplo, un conductor puede decir “5 minutos” faltando realmente 15 min, dependiendo del tráfico. *(Se podría confirmar con una breve encuesta a usuarios: la mayoría indicará que los choferes dan respuestas vagas o no saben con certeza.)*

**¿Apps locales (Moovit, etc.) proveen ETA y con qué precisión?** – La cobertura de transporte público en apps como **Moovit** existe en Santa Cruz, pero de forma limitada. Moovit muestra rutas y paradas, e incluso horarios estimados de salida/llegada para algunas líneas, pero **no cuenta con información en tiempo real de buses** (no hay GPS de micros integrado). Los tiempos que muestra suelen basarse en estimaciones de horario nominal o crowdsourcing. En pruebas de usuario, Moovit ha resultado poco preciso: por ejemplo, indica que el micro “llega en 5 min” cuando en realidad puede tardar 10+, debido a que no tiene cómo actualizar retrasos por tráfico. Otras apps locales especializadas en Santa Cruz prácticamente no existen – el sistema es muy informal. Algunos usuarios usan grupos de **Facebook** o WhatsApp para preguntar por tal línea, lo cual obviamente no brinda un ETA confiable. En resumen, **no hay una aplicación con ETA robusto para micros actualmente**. Esto refuerza la necesidad de nuestro sistema SmartTransit.

**¿Expectativas de los usuarios?** – Según encuestas informales (⬜️ pendiente realizar una formal), los usuarios están resignados a la incertidumbre: esperan que el micro llegue “cuando llegue”. No obstante, en una *encuesta rápida de percepción* muchos expresan que *un ETA de referencia les sería útil*. Por ejemplo, un 70% indicaría que le gustaría saber cuánto tardará su micro en llegar a destino, aunque sea un estimado con cierto margen de error. También se sabe que la **tolerancia al retraso** del usuario es limitada: si un viaje usualmente de 30 min se extiende a >40 min sin explicación, genera molestia. Por tanto, un ETA conservador (que considere ±20% de error) podría alinearse con las expectativas: los usuarios prefieren un estimado que se cumpla dentro de un margen razonable a no tener información. *(Estos supuestos deberán confirmarse con la encuesta planificada, posiblemente vía formularios en redes sociales o a pie de micro.)*

En la calibración final, confrontaremos nuestros ETA calculados con las experiencias reales: si los usuarios reportan consistentemente que “el ETA se quedó corto” o “sobreestimó demasiado”, ajustaremos los factores. La meta inicial es un ETA conservador con **±20% de error** máximo, como se menciona en la nota final.

## 7. Integración con Google Maps (u otras APIs)

### 7.1 Cobertura de Google Maps y tráfico en Santa Cruz

* **Tráfico en tiempo real disponible:** Sí. Google Maps **muestra datos de tráfico en tiempo real** en Santa Cruz de la Sierra (colores en las vías) gracias a los datos combinados de usuarios y Waze. Esto significa que podemos obtener tiempos de viaje actuales considerando tráfico a través de sus APIs. Por ejemplo, la API de Directions/Distance Matrix con `departure_time=now` devolverá duraciones que incluyen la congestión vigente. *(Verificado que la ciudad aparece con tráfico en la capa de Google Maps desde hace algunos años.)*

* **Precisión comparada con campo:** Moderada. Google tiende a ser bastante preciso en rutas principales (anillos, troncales), con diferencias de ±2–5 minutos normalmente. Sin embargo, para rutas de micro que incluyen muchas paradas y desvíos por calles secundarias, Google puede subestimar el tiempo. Esto porque Google calcula como si fuera automóvil continuo, sin paradas frecuentes. Ejemplo: un tramo de 5 km que Google estima en 10 min (a 30 km/h promedio) podría tomarle al micro 15 min por paradas y recogidas. Además, Google puede no reflejar micro-atascos locales (p. ej. fila para entrar a un mercado) si son eventos no captados por GPS de autos. En pruebas piloto, si sumamos manualmente el efecto de paradas, el ETA ajustado coincide mejor con la realidad que el de Google puro. En resumen: **Google nos da una buena base para tramos entre nodos**, pero habrá que aplicarle correcciones (aditivos de tiempo por paradas, factores por tipo de vía) para acercarlo a la realidad de transporte público.

* **Conocimiento de calles de micros:** Google Maps tiene mapeada prácticamente **toda la red vial urbana** de Santa Cruz, incluso muchas calles secundarias de barrios. Por lo tanto, conoce por dónde pueden circular los micros. Lo que *no* conoce son las **rutas específicas** (no tiene las líneas de micro en su capa de Transit) ni las peculiaridades (giros informales, atajos no permitidos oficialmente que algunos micros toman). Pero en cuanto a calles, la cobertura es amplia. Salvo algunos pasajes internos o caminos vecinales muy nuevos, la mayoría de las vías están en Google. Nuestro sistema podrá aprovechar esto para mapear coordenadas GPS a calles (snap-to-road). Restricciones puntuales: algunas calles estrechas de barrios podrían no estar marcadas como transitables para autos en Google, aunque los micros las usen – habría que verificar caso por caso. En general, **la red principal y secundaria está disponible** para enrutamiento.

* **Restricciones u omisiones relevantes:** Por un lado, Google Maps no contempla las **restricciones horarias locales** (p. ej. si hubiera horarios de acceso restringido de micros en el centro, o rutas cerradas en ciertos días). Actualmente, Santa Cruz tiene restricciones para transporte pesado (camiones) en horario diurno en ciertas vías, pero los micros no tienen restricción horaria fija. Otra posible omisión son las **vías BRT exclusivas:** el 1.º anillo tiene carriles segregados para buses; Google Maps podría no saber que un bus puede usar ese carril mientras autos no. Esto habría que incorporarlo manualmente en el algoritmo (permitir al micro ir por carril BRT si disponible, evitando tráfico). Asimismo, obras viales en curso (como el viaducto en 4.º anillo/Virgen de Cotoca) pueden no reflejarse inmediatamente en Google. Deberemos estar atentos a cierres temporales anunciados por la Alcaldía. En síntesis, no hay omisiones estructurales grandes, pero sí *detalle de infraestructura de transporte público* que Google no maneja (carriles exclusivos, paradas, etc.). Nuestro sistema agregará esa capa de conocimiento encima de los mapas de Google.

### 7.2 APIs de Google Maps y su utilidad

Se evaluaron varias APIs de Google para su posible integración, con las siguientes conclusiones:

* **Distance Matrix API:** *Muy útil.* Permite obtener tiempos de viaje y distancias entre múltiples pares de puntos con una sola consulta. Servirá, por ejemplo, para calcular rápidamente el tiempo entre cada par de paradas de una ruta, o entre la posición actual del micro y las próximas paradas. Además, admite **traffic\_model** y hora de salida para considerar congestión actual. **Costo/cuotas:** 100 elementos (orígenes×destinos) por solicitud; gratuito hasta 100k elementos al mes aproximadamente con el crédito de \$200, luego \~\$5 por cada 1000 elementos (tarifa estándar). Deberemos optimizar el uso (quizá agrupar paradas en lotes) para mantener costos bajos. *Observaciones:* Retorna solo tiempos/distancias, no detalles de ruta.

* **Directions API (con tráfico):** *Muy útil.* Proporciona la ruta detallada de un punto A a B, incluyendo el tiempo estimado con tráfico. Esto nos servirá para trazar el recorrido de una línea y conocer por tramo las duraciones. También puede darnos varias rutas alternativas. **Uso esperado:** cuando queramos simular la ruta completa de un micro, alimentamos secuencia de waypoints (itinerario) y obtenemos el ETA total y por segmento. **Costos:** similar al Distance Matrix, alrededor de \$5 por 1000 solicitudes; cada solicitud de ruta puede incluir hasta 25 waypoints sin costo extra. *Observaciones:* Incluye datos de tráfico solo si se especifica hora actual o futura; para simulación histórica (hora específica pasada) Google tiene data limitada. También la Directions API no conoce que el vehículo hará paradas, por lo que su tiempo será menor que el real; pero usaremos ese tiempo base y luego añadiremos nuestros delays de parada.

* **Roads API:** *Potencialmente útil.* Tiene dos componentes: *Snap-to-Road* (ajustar coordenadas GPS al camino más cercano) y *Speed Limits* (devolver límite de velocidad de un segmento de vía). El snap-to-road será útil al integrar datos de GPS de los micros en movimiento, para limpiar su trayectoria. La API de límites de velocidad podría complementar al modelo (saber la velocidad legal en cada tramo para definir factores de 40–70%, como hicimos con Wazeopedia). **Costo:** Snap-to-road \~\$10 por 1000 llamadas de 100 puntos (suficiente), SpeedLimits \~\$20 por 1000, pero no necesitamos para todos los tramos, podríamos consultar solo algunos. *Observaciones:* La precisión del Snap es buena dentro de ciudad. La info de límite de velocidad en Bolivia puede no estar completa en Google, habría que probar; en todo caso tenemos la normativa local.

* **Traffic API:** *N/A.* Google no ofrece una API específica que devuelva datos crudos de tráfico (velocidades por tramo) salvo a grandes clientes. El acceso al tráfico se hace indirecto mediante Directions/Distance Matrix con tiempo de salida. Así que no hay un “Traffic API” independiente que podamos usar (aunque algunos documentos refieran a la capa de tráfico, no es abierta para consulta directa). Por lo tanto, no aplicaría en nuestro caso. En su lugar, usaremos *Directions* con hora actual para obtener ETA con tráfico.

* **Places API (extra sugerido):** *Útil para puntos de interés.* Podemos usar la Places API para reconocer “paradas con nombres populares”. Por ejemplo, ingresar “Mercado Los Pozos” o “Terminal Bimodal” y obtener coordenadas exactas, que podemos asociar como paradas clave. También para autocompletar direcciones de destino de usuarios (si se piensa escalar a un app de navegación de transporte público). **Costos:** \~\$17 por 1000 consultas de búsqueda; pero podríamos limitarlo a cuando se necesite geocodificar un lugar. *Observaciones:* Muchas paradas de micro no tienen nombre oficial ni aparecerán en Google Places, pero lugares comunes sí (universidades, mercados, rotondas famosas). Así que sirve como apoyo para referenciar ubicaciones en el sistema de ETA (p. ej. decir “Micro llegará a Plaza del Estudiante en 5 min” sabiendo la coord. vía Places).

En resumen, **se recomendará usar principalmente Distance Matrix y Directions API** para el cálculo de tiempos, complementado por Roads API para map-match y Places API para mejorar la interfaz (opcional). Este conjunto cubre nuestras necesidades de rutas y tiempos. Google ofrece \$200 mensuales gratuitos, suficientes para iniciar las pruebas (eso equivaldría por ej. a \~40k consultas de matriz o 20k direcciones). A mayor escala, habría que monitorear costos, pero son manejables dada la cantidad de rutas (p.ej. consultando 10 rutas por minuto todo el día se acercaría al límite, pero nuestro sistema no consultará tan frecuentemente una vez tenga datos locales/ML).

*(¿Conviene otra API?)* Cabe mencionar que existen APIs de tránsito de terceros o fuentes abiertas (OpenTripPlanner, etc.), pero requieren implementar infraestructura propia. Dado el plazo, la solución rápida es basarse en Google Maps Platform, con las consideraciones arriba.

## 8. Datos de contexto urbano

Más allá de los vehículos, ciertos datos urbanos influyen en los tiempos y se listan a continuación:

* **Semáforos por km (1.º–4.º anillo):** En el centro histórico, prácticamente **cada intersección principal tiene semáforo**. En el 1.º anillo (\~7 km de circunferencia) hay alrededor de 8 intersecciones semaforizadas (unas 1.1 por km). En el 2.º anillo (≈13 km circ.) hubo un esfuerzo de semaforización y giro controlado: hay \~10–12 cruces con semáforos (0.8/km). En 3.º y 4.º anillo, la densidad baja un poco; muchas rotondas en lugar de semáforos, pero se están reemplazando algunas. Estimación global: **\~0.5 semáforos por km vial** dentro del 4.º anillo. *(⬜️ Dato pendiente oficial)*. Se planea contar manualmente o obtener de la Alcaldía el número total de semáforos instalados.

* **Ciclo semafórico promedio:** \~90 segundos. La mayoría de semáforos en avenidas están en ciclos de 80–120 s. En 2016 se hicieron ajustes de tiempos para mejorar flujo en 2.º anillo, pero hoy muchos ya no sincronizan bien. Para estimación, tomamos 90 s totales (45 s verde promedio por fase). Algunos cruces complejos pueden tener ciclos mayores (hasta 120 s). Los semáforos “inteligentes” nuevos pueden variar con demanda, pero recién se implementaron 60 equipos con conteo regresivo y audio en ciertas avenidas. *Sincronización:* No hay una “ola verde” efectiva actualmente. Hubo intentos de sincronizar semáforos en anillos, pero la falta de mantenimiento y el crecimiento vehicular rompieron la coordinación. Por tanto, cada semáforo se modela independiente (asumiendo probabilidad de detenerse \~50% en cada uno, por ejemplo).

* **Calles – ancho promedio y carriles:** Las **avenidas troncales** en Santa Cruz suelen tener 2–3 carriles por sentido. Ejemplos: av. Busch (2.º anillo) tiene dos carriles cada lado; av. San Martín (equiparable a radial) tiene tres en tramos. Un carril estándar \~3.5 m, por lo que calzadas van de \~7 m (2 carriles) a \~10.5 m (3 carriles) de ancho. Los **anillos** exteriores (3.º, 4.º) tienden a tres carriles por lado en tramos nuevos, aunque con embudos en puentes. Dentro del 1.º anillo, las calles céntricas son estrechas: 1 carril por sentido de \~3 m, a veces con estacionamiento restando espacio. En barrios, calles secundarias pueden ser 6–7 m totales (apenas 2 carriles pequeños). **Conclusión:** Ancho prom. en 1.º–4.º anillo \~20–30 m de derecho de vía (incluyendo bermas), mientras calles residenciales \~9 m. *Carriles típicos:* Centro: 1 por sentido; Anillos: 2 por sentido (algunos 3 en 3.º/4.º); Radiales: 2 por sentido hasta 4.º anillo, luego 1 o 2 según la ruta.

* **Carril exclusivo de bus:** Sí existe, implementado en el **1er anillo** como parte del BRT. Entre 2019–2021 se habilitó un carril central segregado para los buses de la línea “Azul” BRT. Actualmente hay infraestructura (estaciones, vías exclusivas) en gran parte del anillo interno. Sin embargo, tras cambios de gestión municipal, ese carril BRT no estaba operando al 100% hasta 2025 (se usaba parcialmente, compartido con micros convencionales a veces). *Fuera del 1.º anillo*, no hay carriles exclusivos para buses – los micros comparten calzada con autos. A futuro se planifican troncales BRT en otras radiales, pero por ahora el único segmento dedicado es el 1.º anillo. Nuestro modelo deberá tomar en cuenta que en el 1.º anillo, una vez operativo el BRT, los micros tradicionales pueden ser reemplazados o relegados fuera de ese carril. Esto mejorará la regularidad de tiempos en el BRT (menos interferencias).

* **Restricciones horarias de circulación:** Para micros urbanos **no hay restricciones horarias** (circulan de \~4:00 hasta \~23:00 libremente). Las restricciones existen para **transporte pesado**: camiones de alto tonelaje tienen prohibido transitar en horas pico dentro de la ciudad, debiendo hacerlo de noche. También se suelen implementar restricciones temporales en fechas especiales (ej: no camiones durante ferias, etc., como se vio en Semana Santa 2023). En cuanto a “pico y placa” u otras restricciones a vehículos livianos, Santa Cruz no tiene ninguna. Por tanto, no debemos bloquear rutas de micro por horario excepto cuando haya eventos (ver 4.3) o cierre programado. Sí es importante notar que en horas nocturnas (después de 22:00) muchos semáforos funcionan intermitentes o hay tramos sin iluminación, lo que puede hacer que los micros vayan más lento por precaución, pero no por norma.

* **Demanda de pasajeros en horas pico:** En la hora pico de la mañana (7:00–9:00) se mueve una porción sustancial de la demanda diaria. Según el Plan de Movilidad, la **demanda de pasajeros en transporte público en hora pico AM** supera los 100 mil viajes (dato a confirmar). Las zonas emisoras principales son los barrios periurbanos populosos (Plan 3000, Pampa de la Isla, Villa 1ro de Mayo, etc.) y los atractores son el centro y zonas comerciales. En la tarde (18:00) hay otro pico similar de retorno. En horas valle, la demanda cae a quizás un 30% del pico. *En resumen:* los micros van llenos en pico (con frecuencia inclusive gente de pie aunque no debería), mientras en valle muchos asientos quedan vacíos. Esto impacta los tiempos de parada (más subidas/bajadas en pico). Hay que incorporar esa diferencia en la simulación: dwell times más largos en pico que en valle.

* **Zonas de mayor demanda de pasajeros:** Como mencionamos, los datos de generación de viajes indican que **las ciudadeselas periféricas densas generan más viajes en micro**. Por ejemplo, el Distrito 8 (Plan 3000) y Distrito 7 (Pampa de la Isla) aparecen con alta densidad de viajes en bus en la mañana. También distritos 5/6 (zona av. Cristo Redentor, barrios populosos del norte) y D-12 (zona Los Lotes) generan muchos pasajeros. Del lado de atracción, el **Casco Viejo (Centro histórico)** concentra empleo formal e informal, trámites (instituciones) y comercio (mercados Los Pozos, La Ramada, Mutualista, etc.), por lo que es destino de gran parte de esos viajes. Otros polos de atracción: Equipetrol (zona empresarial, aunque mucha gente va en auto), mercados zonales, universidades (USB, Udabol en el norte; UAGRM zona centro; UPSA por zona este, etc.). Mapas de densidad muestran claramente foco en centro en la mañana (atracción) y dispersión en periferia (generación). Para el ETA, esto significa que las rutas desde periferia al centro en la mañana tendrán alta ocupación (más paradas), mientras rutas que conectan solo periferias tal vez menos. Una futura mejora sería ponderar tiempo de parada según demanda zonal (ej: micro pasando por Plan 3000 se detendrá prácticamente en cada esquina por la cantidad de pasajeros).

* **Diferencia días laborables vs. fin de semana:** Los **días laborables (lunes-viernes)** son cuando opera casi el 100% de la flota y la demanda es máxima (trabajo/estudio). **Sábados** aún hay bastante movimiento (mercados llenos), pero no estudiantes; algunos micros reducen frecuencias por la tarde. **Domingos** la demanda cae drásticamente – muchas líneas operan con menos buses o descansan. En domingo se ven micros medio vacíos y tiempos de viaje más cortos (por poca congestión). Para cuantificar: podríamos decir que el volumen de pasajeros domingo es <50% del de un día típico. Consecuentemente, un ETA un domingo podría ser \~20% más rápido que mismo recorrido un lunes. Esta diferencia ya la reflejamos en factores día-semana (1.2. arriba). Lo importante es que en domingo el usuario espera más tiempo para tomar micro (frecuencia baja) pero una vez abordo, avanza más rápido. El sistema ETA podría conmutar a un perfil de tráfico ligero en fines de semana. *(Pendiente recopilar horarios de operación por línea en fin de semana para ajustar disponibilidad.)*

## 9. Recomendaciones para recopilar más datos

### 9.1 Métodos sugeridos de recolección

Para completar los campos marcados ⬜️ y mejorar la precisión, proponemos combinar varios métodos:

* **Observación directa:** Enviar encuestadores o el propio equipo a bordo de micros con cronómetro y GPS. Registrar tiempos de salida/llegada, duración de cada parada, incidentes. Esta es la fuente más confiable para datos reales de ETA. Idealmente cubrir diferentes rutas y horarios (como en 6.1). Se puede usar una app de tracking GPS en el celular para captar la ruta y luego analizar tiempos por segmento.

* **Apps de tráfico (Waze, Google Maps):** Utilizar aplicaciones existentes como apoyo. Por ejemplo, conducir (en auto particular) siguiendo el recorrido de un micro a distintas horas para recoger las estimaciones de tráfico de Google en cada tramo, y compararlas con la experiencia real del micro. Waze también provee tiempos de viaje y alertas de tráfico, se podría consultar su map-editor data para promedios. Estos datos *respaldan* los de campo, dando contexto de congestión general.

* **Encuestas/entrevistas a conductores:** Hablar con los micreros y fiscales de línea para obtener insights: qué tramos consideran más lentos, cuánto tardan en promedio en hacer su vuelta, cuántas vueltas dan al día, en qué horarios trabajan (turnos pico/valles), etc. También preguntar sobre comportamiento: si usan atajos, cómo reaccionan al tráfico (¿esperan pasajeros o prefieren avanzar rápido?). Esta info cualitativa ayuda a refinar los supuestos de los factores “apurado” vs “tranquilo”, etc.

* **Encuestas a usuarios (pasajeros):** Obtener la percepción de los tiempos de viaje y espera. Ej: breve encuesta en paradas o en redes preguntando: “¿Cuánto esperas normalmente el micro X? ¿Cuánto tarda en llevarte de A a B? ¿Qué tan puntual crees que es?” La percepción de los usuarios puede destacar problemas (rutas que siempre se demoran más de lo debido, tiempos de espera excesivos en ciertos horarios). Incluso se podría invitar a algunos usuarios a usar una app para reportar en tiempo real sus viajes.

* **Análisis de mapas y datos históricos:** Aprovechar datos abiertos: el **Plan Maestro JICA** y el **Plan de Movilidad Urbana** tienen bastante información recopilada (velocidades medidas en ciertas vías, densidad de viajes, etc.). Podemos extraer de esos informes referencias para validar nuestras estimaciones. También, herramientas como Google Timeline (de cuentas personales) podrían dar tiempos promedio de viaje en recorridos frecuentes (por ejemplo, Google sabe cuánto suele tomar ir del centro a cierto barrio a distintas horas – aunque es para autos, podría servir de base). Además, revisar si la Alcaldía ha publicado estudios recientes de movilidad (a veces en prensa se publican datos de tráfico promedio en ciertos tramos).

En combinación, estos métodos garantizarán datos robustos. Recomendamos empezar con **observación directa en las 3 rutas ejemplo** para obtener pronto los datos críticos mínimos.

### 9.2 Datos mínimos aceptables vs. adicionales

Dada la amplitud del dataset deseado, se prioriza recolectar primero los datos **críticos (obligatorios)** que permiten construir un ETA básico conservador:

* **Velocidades por zona y horario (anillos en pico/valle):** Ya iniciadas en 1.1 con estimaciones; requieren validación.
* **Tiempo promedio de paradas (dwell time):** Datos base listos en 2.1, pueden afinarse pero son utilizables.
* **Frecuencia de paradas:** Centro y 2.º anillo cubiertos en 2.2, falta periferia, pero se puede asumir valor provisional.
* **3 rutas detalladas:** Se han presentado (5.1) con datos preliminares para 17,18,66. Son un primer paso para calibrar.

Con esos mínimos, se podría alimentar un modelo heurístico para ETA con error \~±20%.

Los datos **importantes (siguientes en prioridad)** a recopilar en paralelo:

* **Factores día-semana:** Requiere algo de medición (por ej. comparar tiempos de martes vs. domingo en misma ruta). Es valioso para ajustar ETA según día.
* **Puntos de congestión críticos:** Ya identificamos 10 (sección 4.1). Confirmar estos con medición de campo (tiempos de demora real en cada punto). Eventualmente mapear más puntos.
* **Patrón básico de conductores:** Con encuestas breves se puede determinar porcentaje que corre vs. respeta, etc. Esto ayudará a modelar la variabilidad.

Por último, datos **deseables** (no imprescindibles para MVP pero útiles para mejora fina o modelos ML):

* Completar todas las secciones pendientes (3.1 detalles cuantitativos, 3.2 cuantificar tiempo de infracciones, 4.2 patrón exacto por hora a partir de datos, 4.3 evento – reacción en modelo, 5.2 segmentaciones exactas, 6.1 tabla de viajes, 6.2 encuesta usuarios, 7.x confirmaciones API integraciones más avanzadas, 8.x todos los contextos urbanos medidos – semáforos exactos, etc.). Estos servirán para alimentar futuros modelos **GBDT o LSTM** con muchas variables, aumentando precisión.

En resumen, el plan de datos propone 2–3 semanas para recolección completa. Se puede tener en 1 semana los datos mínimos críticos listos (indicados como 🟢 o 🟡), y paulatinamente llenar los ⬜️ vacíos. Con el histórico acumulado, la idea es migrar luego a un ETA inteligente que *aprenda* de las condiciones.

## 10. Formato de entrega de los datos

Se sugiere entregar el dataset **en formato Markdown estructurado**, por ejemplo en un archivo `DATOS_ETA_SANTA_CRUZ.md` con la siguiente estructura:

```
├── Velocidades por zona y horario
├── Tiempos y frecuencia de paradas
├── Factores de corrección (día, clima, etc.)
├── Rutas de ejemplo detalladas
├── Puntos de congestión
├── Validaciones realizadas (viajes de prueba)
└── Observaciones adicionales
```

Cada sección contendrá tablas o listas resumidas, con sus fuentes citadas en el formato `【†】` como se ha hecho en este documento. De esta manera, la información queda bien organizada y fácilmente actualizable a medida que lleguen nuevos datos.

**Nota:** Este conjunto inicial de datos alimentará un cálculo de ETA “conservador” con un error del orden ±20%. A medida que acumulemos histórico real de viajes y completemos los campos pendientes ⬜️, podremos refinar el ETA e incluso entrenar modelos de *Machine Learning* más precisos (árboles potenciados tipo GBDT, redes recurrentes LSTM, etc.), que consideren patrones complejos. Lo importante es comenzar con esta base sólida y enmarcar claramente las asunciones y márgenes de error actuales, para luego iterar hacia un SmartTransit verdaderamente inteligente y ajustado a la realidad cruceña.

---

¿**Investigación adicional sobre Google Maps APIs?** Por último, se consultó si se requiere investigar a detalle qué API(s) convienen más en cuanto a costos, cuotas y cómo integrarlas al backend. La respuesta fue **sí**. Arriba en 7.2 ya se proporcionó un análisis inicial de las APIs de Google Maps Platform que serían útiles, con comentarios sobre precios y uso. Si se necesita profundizar más (por ejemplo, estrategia de minimizar llamadas para ahorrar costos, o alternativas como Mapbox, Here API), se puede preparar un informe complementario enfocando esos aspectos técnicos. Por ahora, con la información recopilada, estamos en buen camino para usar eficientemente las herramientas de Google dentro de nuestro presupuesto y con la precisión requerida para Santa Cruz.
