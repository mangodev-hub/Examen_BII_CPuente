# Cumbre Segura

App móvil en Flutter para ascensos en la montaña (Cotopaxi, Chimborazo). Conecta a dos personas:

- **El andinista**, que va subiendo. La app comparte su ubicación cada 15 segundos y vigila el acelerómetro para detectar caídas.
- **El rescatista de guardia**, que está en el refugio. Ve en un mapa en tiempo real dónde va el andinista, consulta el clima en ese punto, chatea con él y recibe el aviso si se cae y no responde.

Si el teléfono detecta una posible caída, el andinista tiene **20 segundos** para tocar "Estoy bien". Si no lo hace, la caída se guarda con su posición, aparece un mensaje en el chat y el rescatista ve la alerta.

## Descarga

El APK para Android está en [Releases](https://github.com/mangodev-hub/Examen_BII_CPuente/releases/latest). Descárgalo en el teléfono, ábrelo y acepta instalar apps de origen desconocido.

## Capturas

<table>
  <tr>
    <td align="center"><img src="docs/evidencia/splash.png" width="200"><br>Splash</td>
    <td align="center"><img src="docs/evidencia/inicio_roles.png" width="200"><br>Inicio: elegir rol</td>
    <td align="center"><img src="docs/evidencia/inicio_andinista.png" width="200"><br>Andinista: ubicación y sensor</td>
    <td align="center"><img src="docs/evidencia/cuenta_regresiva_caida.png" width="200"><br>Posible caída: 20 s para responder</td>
  </tr>
  <tr>
    <td align="center"><img src="docs/evidencia/inicio_rescatista_clima.png" width="200"><br>Rescatista: altitud y clima</td>
    <td align="center"><img src="docs/evidencia/mapa_andinista_corregido.png" width="200"><br>Mapa en tiempo real</td>
    <td align="center"><img src="docs/evidencia/chat_andinista.png" width="200"><br>Chat</td>
    <td align="center"><img src="docs/evidencia/sensor_lectura_real.png" width="200"><br>Acelerómetro real</td>
  </tr>
</table>

## Funcionalidades

| Módulo | Qué hace |
|---|---|
| Sesión | Pantalla de inicio para entrar como andinista o como rescatista. "Salir" vuelve al inicio y deja de enviar la ubicación. |
| Ubicación y mapa | El andinista guarda su posición GPS cada 15 s en Supabase. El rescatista ve el marcador moverse en un mapa de OpenStreetMap sin recargar. Si no hay permiso, la app explica para qué lo necesita y no se cierra. |
| Clima | Temperatura, sensación térmica, viento y ráfagas en la última posición del andinista, desde Open-Meteo. Si la API falla, muestra un mensaje y el botón "Reintentar". |
| Chat | Conversación en tiempo real entre los dos roles. Los avisos de caída aparecen como mensajes del sistema. |
| Detección de caídas | Busca un patrón de caída libre seguida de un golpe fuerte en el acelerómetro. Tiene un simulador para probar sin tirar el teléfono, con una etiqueta "REAL" o "SIMULADA" que indica la fuente. |
| Animaciones | Animaciones Lottie de los personajes según el estado: respiración, entrada, alerta de caída, linterna de noche, "en camino", micrófono en el chat y gris sin conexión. En el inicio, el Cotopaxi y el Chimborazo se dibujan solos y luego las nubes, los pájaros, el sol y la bandera se mueven en bucle. Si el sistema pide reducir el movimiento, se muestran quietas. |

## Arquitectura

Se usó **Clean Architecture organizada por funcionalidad** (*feature-first*). Cada módulo tiene tres capas y las dependencias apuntan hacia el dominio:

```mermaid
flowchart LR
  subgraph Presentación
    P[Páginas y widgets] --> C[Cubits<br/>flutter_bloc]
  end
  subgraph Dominio
    U[Casos de uso] --> R[Repositorios<br/>interfaces]
    E[Entidades]
  end
  subgraph Datos
    RI[Repositorios<br/>implementación] --> DS[Fuentes de datos]
    M[Modelos JSON]
  end
  C --> U
  RI -. implementa .-> R
  DS --> SB[(Supabase<br/>Postgres + Realtime)]
  DS --> OM[Open-Meteo]
  DS --> HW[GPS y acelerómetro]
```

- **Dominio** (`domain/`): entidades, interfaces de repositorios y casos de uso. Es Dart puro, sin Flutter ni Supabase, así que se prueba sin dispositivo. Aquí vive el detector de caídas (`FallDetector`).
- **Datos** (`data/`): implementa los repositorios con fuentes concretas (Supabase, Open-Meteo, `geolocator`, `sensors_plus`) y convierte JSON en entidades.
- **Presentación** (`presentation/`): páginas, widgets y Cubits que exponen estados inmutables a la interfaz.

Decisiones principales:

| Tema | Solución |
|---|---|
| Estado | `flutter_bloc` (Cubits) con estados inmutables comparables mediante `equatable` |
| Errores | `fpdart`: los repositorios devuelven `Either<Failure, T>` en lugar de lanzar excepciones, así la interfaz siempre recibe un fallo que puede mostrar |
| Inyección de dependencias | `get_it`, configurado en `lib/core/di/injection_container.dart` |
| Navegación | `go_router`, con redirección según el rol de la sesión |
| Backend | Supabase: tablas `positions`, `messages` y `fall_events`, con Realtime para el mapa, el chat y las alertas |
| Mapa | `flutter_map` con teselas de OpenStreetMap |
| Sensores | `geolocator` para el GPS y `sensors_plus` para el acelerómetro, con una fuente simulada intercambiable en vivo |
| Animaciones | `lottie` y `flutter_svg`. Las animaciones se hicieron en LottieFiles a partir de los SVG de los personajes |
| Splash e ícono | `flutter_native_splash` y el andinista de frente en `assets/branding/` |

### Estructura

```text
lib/
├── core/            # Lo compartido: tema, rutas, DI, errores, constantes, widgets comunes
└── features/
    ├── session/         # Elegir rol y salir
    ├── tracking/        # Ubicación cada 15 s y mapa en tiempo real
    ├── weather/         # Clima en la posición del andinista
    ├── chat/            # Chat en tiempo real
    └── fall_detection/  # Acelerómetro real o simulado, detector y alertas
        ├── data/            # datasources, models, repositories (implementación)
        ├── domain/          # entities, repositories (interfaces), usecases, services
        └── presentation/    # bloc (Cubits), pages, widgets
supabase/migrations/ # Esquema de la base de datos, políticas RLS y Realtime
test/                # Pruebas unitarias y de flujo
```

## Cómo ejecutarlo

Requisitos: Flutter con Dart 3.14 o superior (se desarrolló con Flutter 3.50.1) y un proyecto de Supabase.

1. Crea las tablas con la migración `supabase/migrations/20261216000000_cumbre_segura.sql`. Puedes pegarla en el editor SQL de Supabase o usar `supabase db push`.
2. Copia `env.example.json` como `env.json` y pon la URL y la clave publicable de tu proyecto. `env.json` no se sube al repositorio.
3. Ejecuta:

   ```bash
   flutter pub get
   flutter run --dart-define-from-file=env.json
   ```

Si falta la configuración, la app abre una pantalla que explica qué falta en lugar de cerrarse.

Para generar el APK:

```bash
flutter build apk --release --dart-define-from-file=env.json
```

## Pruebas

```bash
flutter test
```

Hay 42 pruebas:

- **Unitarias:** detector de caídas, fuentes del acelerómetro, caso de uso de alerta, clima y orden del recorrido.
- **De Cubits:** uso de tiempo simulado para los intervalos de 15 s y la cuenta de 20 s.
- **De flujo con widgets:** sesión, mapa, clima, chat y la caída completa.

El detalle de cada escenario, cómo se probó y su evidencia está en [verificacion.md](verificacion.md).

## Notas

- Es una demo de examen. Las políticas RLS permiten leer y escribir con la clave pública sin iniciar sesión, y la sesión se elige con un botón (`DemoSessionRepository`). Para usarla en producción haría falta autenticación de Supabase y políticas por usuario.
- El APK del release está firmado con la clave de depuración de Flutter. Sirve para instalarlo a mano, pero no para publicarlo en Google Play.
