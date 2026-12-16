# Verificación — Cumbre Segura

Fecha: 16/12/2026  
Dispositivo: Samsung SM A175F (Android 17), conectado por USB con `flutter run --dart-define-from-file=env.json`  
Backend: Supabase (tablas `positions`, `messages`, `fall_events`)

Resumen:

- `flutter test`: **42 de 42 pruebas pasan**.
- `flutter analyze`: **No issues found**.
- Prueba en teléfono: todo lo probado funciona. Quedan sin ver tres animaciones del avatar (ver la última sección). El mapa en tiempo real falló en la primera prueba y quedó corregido (ver sección "Mapa").

Las capturas están en [docs/evidencia/](docs/evidencia/).

## Sesión

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Selección de rol | La pantalla de inicio muestra dos botones y cada uno abre su pantalla | Prueba de widget. En el teléfono entré como andinista | ✅ Pasa | [app_flow_test.dart](test/app_flow_test.dart) › "Sesión R1: inicio con dos botones; cada uno abre su pantalla" |
| Pantalla de inicio | El andinista y el rescatista se ven grandes, lado a lado, cada uno con su botón "Entrar" debajo; tocar el personaje también entra | En el teléfono abrí la app. La prueba de widget busca cada botón por su nombre accesible ("Entrar como andinista" / "Entrar como rescatista") y lo toca | ✅ Pasa. Se ven los dos personajes con su nombre y su botón, centrados y sin hueco | [inicio_roles.png](docs/evidencia/inicio_roles.png) · [app_flow_test.dart](test/app_flow_test.dart) › "Sesión R1" |
| Montañas animadas | Sobre "Cumbre Segura" se ven el Cotopaxi y el Chimborazo con el trazo de los personajes. Las líneas se dibujan al entrar; después las nubes, los pájaros, el sol y la bandera se mueven en bucle | En el teléfono abrí la app. En la prueba de widget (pantalla de 800×600) las montañas se achican y los botones se ven y se tocan sin desplazar | ✅ Se ve la escena completa sobre el título y los botones quedan a la vista | [inicio_roles.png](docs/evidencia/inicio_roles.png) · [app_flow_test.dart](test/app_flow_test.dart) › "Sesión R1" |
| Splash | Al abrir la app aparece el andinista de frente sobre el azul de la app | Cerré la app y la volví a abrir en el teléfono (Android 17) | ✅ Se ve el andinista de frente en un círculo blanco sobre azul | [splash.png](docs/evidencia/splash.png) |
| Ícono de la app | El ícono es el andinista de frente | Instalé la app y abrí "Información de la aplicación" en el teléfono | ✅ El ícono adaptativo muestra al andinista de frente | [icono_app.png](docs/evidencia/icono_app.png) |
| Salir | "Salir" vuelve al inicio y deja de enviar posiciones | Prueba de widget | ✅ Pasa | [app_flow_test.dart](test/app_flow_test.dart) › "Sesión R2" |

## Ubicación del andinista

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Envío de ubicación | Con permiso, guarda la posición al entrar y luego cada 15 s | Prueba del cubit con tiempo simulado. En el teléfono abrí la pantalla del andinista y consulté la tabla `positions` | ✅ Pasa. Hubo 16 filas entre 16:14 y 16:20, una cada ~15 s | [location_sharing_cubit_test.dart](test/features/tracking/location_sharing_cubit_test.dart) · [envio_ubicacion.png](docs/evidencia/envio_ubicacion.png) |
| Permiso negado | Sin permiso, la app explica para qué lo necesita, no envía nada y no se cierra | Prueba del cubit y prueba de widget | ✅ Pasa | [location_sharing_cubit_test.dart](test/features/tracking/location_sharing_cubit_test.dart) · [app_flow_test.dart](test/app_flow_test.dart) › "Mapa E2" |
| Permiso negado para siempre | El botón abre los ajustes del sistema | Prueba del cubit | ✅ Pasa | [location_sharing_cubit_test.dart](test/features/tracking/location_sharing_cubit_test.dart) › "Negado para siempre: el botón abre los ajustes" |
| GPS con fallo | Si el GPS falla, vuelve a intentar en el siguiente intervalo | Prueba del cubit | ✅ Pasa | [location_sharing_cubit_test.dart](test/features/tracking/location_sharing_cubit_test.dart) › "Si falla el GPS sigue intentando…" |

## Mapa

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Marcador en tiempo real (primera prueba) | Cada 15 s se guarda la posición y el marcador se mueve sin recargar | 1. Prueba de widget con datos falsos. 2. En el teléfono abrí "Mapa" a las 16:20 | ❌ La prueba pasaba, pero **en el teléfono falló**. El mapa mostraba "Actualizado a las 16:14" cuando `positions` ya tenía filas hasta las 16:20. La pantalla del rescatista tampoco avanzaba | [mapa_andinista.png](docs/evidencia/mapa_andinista.png) · [inicio_rescatista_clima.png](docs/evidencia/inicio_rescatista_clima.png) |
| Marcador en tiempo real (corregido) | Lo mismo, después de la corrección | 1. Nueva prueba del repositorio: la fuente entrega las posiciones en distinto orden y se comprueba que la primera sea la más nueva. Falla con el código anterior y pasa con el corregido. 2. En el teléfono entré como andinista a las 16:28 y abrí "Mapa" | ✅ Pasa. El mapa mostró "Actualizado a las 16:29", la hora del último envío | [tracking_repository_test.dart](test/features/tracking/tracking_repository_test.dart) · [app_flow_test.dart](test/app_flow_test.dart) › "Mapa E1" · [mapa_andinista_corregido.png](docs/evidencia/mapa_andinista_corregido.png) |

**Causa del fallo:** en `stream()` de Supabase, `order()` es descendente por defecto, así que llegaba primero la posición más nueva. El repositorio invertía la lista creyendo que venía de la más vieja a la más nueva, y la app mostraba como "última" la primera posición guardada. La corrección pide el orden descendente de forma explícita y el repositorio ordena por `recordedAt` sin depender de la fuente.

## Clima

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Clima en la posición | Muestra temperatura y viento en la última posición del andinista | Prueba de widget y prueba del repositorio. En el teléfono abrí la pantalla del rescatista | ✅ Pasa. Mostró 18,0 °C, nublado, viento de 8 km/h con ráfagas de 33 km/h | [weather_test.dart](test/features/weather/weather_test.dart) · [app_flow_test.dart](test/app_flow_test.dart) › "Clima E1" · [inicio_rescatista_clima.png](docs/evidencia/inicio_rescatista_clima.png) |
| Lectura de Open-Meteo | Lee temperatura, viento y condición de `current` y traduce los códigos WMO | Prueba unitaria | ✅ Pasa | [weather_test.dart](test/features/weather/weather_test.dart) › "Open-Meteo" |
| Sin posición | Si no hay posición, no consulta la API y lo indica | Prueba unitaria | ✅ Pasa | [weather_test.dart](test/features/weather/weather_test.dart) › "Sin posición…" |
| API caída | Si la API falla, se ve un mensaje y "Reintentar" se recupera | Prueba unitaria y prueba de widget | ✅ Pasa | [weather_test.dart](test/features/weather/weather_test.dart) · [app_flow_test.dart](test/app_flow_test.dart) › "Clima E2" |

## Chat

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Mensajes en tiempo real | Lo enviado aparece sin recargar, también lo que envía la otra persona | Prueba de widget. En el teléfono, el rescatista escribió "Hola" (16:16) y el andinista "Hola Amy" (16:19) | ✅ Pasa. Los dos mensajes llegan sin recargar | [app_flow_test.dart](test/app_flow_test.dart) › "Chat E1" · [chat_andinista.png](docs/evidencia/chat_andinista.png) |
| Historial | Los mensajes salen en orden y el del sistema se distingue | Prueba de widget | ✅ Pasa | [app_flow_test.dart](test/app_flow_test.dart) › "Chat E2" |

## Detección de caídas

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Detector | Teléfono quieto (≈ 9,8 m/s²) no es caída | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Detector | Caída libre y luego golpe fuerte es posible caída | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Detector | Golpe sin caída libre previa (un pisotón) no es caída | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Detector | Caída libre muy corta (vibración) no cuenta | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Detector | Caída libre sin golpe a tiempo no es caída | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Detector | Después de detectar una caída, la siguiente también se detecta | Prueba unitaria | ✅ Pasa | [fall_detector_test.dart](test/features/fall_detection/fall_detector_test.dart) |
| Sensor real | La lectura se actualiza con la etiqueta "REAL" | Prueba de widget. En el teléfono activé el acelerómetro real | ✅ Pasa. Muestra "LECTURA REAL · acelerómetro" con 9,97 m/s² en reposo | [fall_simulation_flow_test.dart](test/fall_simulation_flow_test.dart) › "R1" · [sensor_lectura_real.png](docs/evidencia/sensor_lectura_real.png) |
| Sensor real | Una caída del sensor real también abre la cuenta regresiva | Prueba de widget | ✅ Pasa | [fall_simulation_flow_test.dart](test/fall_simulation_flow_test.dart) › "E2: una caída del sensor real…" |
| Sensor real | Un teléfono sin acelerómetro se reporta como `SensorFailure` | Prueba unitaria | ✅ Pasa | [accelerometer_sources_test.dart](test/features/fall_detection/accelerometer_sources_test.dart) |
| Simulador | En reposo da ≈ 9,8 m/s² con la etiqueta "simulado"; el deslizador cambia la lectura | Prueba unitaria. En el teléfono abrí el panel del simulador | ✅ Pasa. Muestra "LECTURA SIMULADA · simulador" con 9,81 m/s² | [accelerometer_sources_test.dart](test/features/fall_detection/accelerometer_sources_test.dart) · [inicio_andinista.png](docs/evidencia/inicio_andinista.png) |
| Simulador | "Simular caída" produce el evento completo en el detector | Prueba unitaria | ✅ Pasa | [accelerometer_sources_test.dart](test/features/fall_detection/accelerometer_sources_test.dart) |
| Cambio de fuente | El interruptor pasa de real a simulado sin reconectarse; la etiqueta cambia y la gráfica se limpia | Prueba unitaria y prueba del cubit | ✅ Pasa | [accelerometer_sources_test.dart](test/features/fall_detection/accelerometer_sources_test.dart) · [fall_monitor_cubit_test.dart](test/features/fall_detection/fall_monitor_cubit_test.dart) |
| Cuenta regresiva | Tras una posible caída aparece "¿Estás bien?" con 20 s | Prueba del cubit. En el teléfono simulé una caída | ✅ Pasa. La cuenta bajaba (17 s en la captura) con "Estoy bien" y "Necesito ayuda" | [fall_monitor_cubit_test.dart](test/features/fall_detection/fall_monitor_cubit_test.dart) · [cuenta_regresiva_caida.png](docs/evidencia/cuenta_regresiva_caida.png) |
| "Estoy bien" | Cancela: no se guarda nada ni se avisa | Prueba del cubit y prueba de widget | ✅ Pasa | [fall_monitor_cubit_test.dart](test/features/fall_detection/fall_monitor_cubit_test.dart) · [fall_simulation_flow_test.dart](test/fall_simulation_flow_test.dart) › "E2" |
| Alerta sin respuesta | A los 20 s sin respuesta se guarda el evento con la posición, se escribe en el chat y el rescatista ve el aviso | Prueba del cubit y prueba de widget del flujo completo | ✅ Pasa | [fall_monitor_cubit_test.dart](test/features/fall_detection/fall_monitor_cubit_test.dart) · [fall_simulation_flow_test.dart](test/fall_simulation_flow_test.dart) › "E3" |
| Posición de la alerta | Guarda la posición actual del GPS; si el GPS falla, usa la última enviada | Prueba del caso de uso | ✅ Pasa | [send_fall_alert_test.dart](test/features/fall_detection/send_fall_alert_test.dart) |
| Alerta sin conexión | Si no se puede guardar, devuelve el fallo, no escribe en el chat y "Reintentar" la envía | Prueba del caso de uso y prueba del cubit | ✅ Pasa | [send_fall_alert_test.dart](test/features/fall_detection/send_fall_alert_test.dart) · [fall_monitor_cubit_test.dart](test/features/fall_detection/fall_monitor_cubit_test.dart) |

## Animaciones de los avatares (Lottie)

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Alerta de caída | En la cuenta regresiva, el andinista aparece con el pulso rojo | En el teléfono, durante una caída simulada | ✅ Se ve la animación (no el SVG de respaldo) | [cuenta_regresiva_caida.png](docs/evidencia/cuenta_regresiva_caida.png) |
| Avatar en la cabecera | El andinista y el rescatista aparecen en su cabecera | En el teléfono, en las dos pantallas de inicio | ✅ Se ven los dos avatares | [inicio_andinista.png](docs/evidencia/inicio_andinista.png) · [inicio_rescatista_clima.png](docs/evidencia/inicio_rescatista_clima.png) |
| Avatar en el chat | El avatar del mensaje más reciente se anima | En el teléfono, en el chat | ✅ Se ve el avatar junto al mensaje | [chat_andinista.png](docs/evidencia/chat_andinista.png) |
| Linterna, "en camino" y "sin conexión" | Linterna de 18:00 a 06:00, pulso verde tras confirmar una caída, gris sin conexión | No probado en el teléfono: la prueba fue a las 16:00 y no hubo pérdida de conexión ni caída confirmada | ⏳ Pendiente | — |

## Calidad del código

| Funcionalidad | Escenario | Cómo lo probé | Resultado | EVIDENCIA |
|---|---|---|---|---|
| Pruebas automáticas | Toda la suite | `flutter test` | ✅ 42 de 42 pasan | Salida: `00:09 +42: All tests passed!` |
| Análisis estático | Todo el proyecto | `flutter analyze` | ✅ Sin problemas | Salida: `No issues found!` |
