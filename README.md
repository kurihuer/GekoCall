# GekoCall 🦎 — Llamadas y Contactos Inteligentes

App **Flutter real** (Android) que fusiona lo mejor de **Sync.ME + Eyecon + CallApp + Truecaller + Peachy Calls**.

**v2.0 — 100% real: no hay datos de demostración. Todo lo que toques funciona.**

## ✅ Funciones reales

| Función | Cómo funciona |
|---|---|
| 📇 Directorio real del teléfono | Lee tus contactos (READ_CONTACTS) |
| 📞 Llamadas / SMS / WhatsApp / email | Intents reales del sistema, con un toque |
| 🕑 Historial real de llamadas | CallLog nativo (nombre, tipo, fecha, duración) |
| 🛡️ Identificador de llamadas y spam | `CallScreeningService`: dice quién llama y bloquea números reportados |
| 🕵️ Modo incógnito | `NotificationListenerService`: lee mensajes de WhatsApp/Telegram/Messenger/Instagram sin abrir las apps (sin "visto" ni "en línea", incluso mensajes borrados) |
| 🔎 Búsqueda en redes | Abre la búsqueda real en Google, Facebook, X, Instagram, Telegram, TikTok y LinkedIn |
| 🌗 Temas | Azul Marino (claro) y Negro Ónix (oscuro) |

## 🚀 Compilar

```bash
cd GekoCall
flutter pub get
flutter run                    # probar en dispositivo/emulador
flutter build apk --release    # → build/app/outputs/flutter-apk/app-release.apk
```

> `android/` e `ios/` vienen configurados (permisos, servicios nativos e icono).
> Si los borras: `flutter create . --org com.gekocall --platforms=android,ios`

## ⚙️ Activar las funciones nativas (una sola vez)

Desde **Ajustes → Activar funciones del sistema**:

1. **Identificador de llamadas** → acepta el rol "Identificación de llamadas y spam" de Android.
2. **Modo incógnito** → activa "GekoCall Incógnito" en *Acceso a notificaciones*.
3. **Historial de llamadas** → concede el permiso.

## 📂 Estructura

```
lib/
├── main.dart                 # Navegación inferior
├── theme.dart                # Paleta azul marino + temas claro/oscuro
├── state.dart                # Estado global (tema oscuro)
├── services/
│   └── device_services.dart  # Contactos, llamadas, SMS, WhatsApp, búsquedas, puente nativo
├── widgets/
│   ├── common.dart           # Avatares, iconos de redes, tarjetas
│   └── sheets.dart           # Ficha de contacto real + teclado
└── screens/
    ├── recientes_screen.dart   # Historial real de llamadas
    ├── contactos_screen.dart   # Directorio real
    ├── buscar_screen.dart      # Directorio + búsqueda real en redes
    ├── incognito_screen.dart   # Bandeja incógnito real (captura de notificaciones)
    └── ajustes_screen.dart     # Permisos del sistema, protección, temas
android/.../kotlin/com/gekocall/gekocall/
├── MainActivity.kt               # Puente Flutter↔Android (permisos, CallLog)
├── GekoCallScreeningService.kt   # Identificador/bloqueo de llamadas
└── GekoNotificationListener.kt   # Captura de mensajes (incógnito)
```

## 🔌 Roadmap

1. **Multi-cuenta** (hasta 4 cuentas por app de mensajería).
2. **Grabación de llamadas**.
3. **Base de reputación de números en la nube** (antispam comunitario).
4. **Firma de producción + Google Play** (`flutter build appbundle`).

---
GekoCall v2.0 · App Flutter · Edición Azul Marino
