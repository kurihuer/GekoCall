# GekoCall 🦎 — Llamadas y Contactos Inteligentes

App **Flutter real** (Android) que fusiona lo mejor de **Sync.ME + Eyecon + CallApp + Truecaller + Peachy Calls**:

- **Directorio real**: lee los contactos de tu teléfono (con permiso) y los gestiona desde una interfaz azul marino elegante.
- **Llamadas, SMS, WhatsApp y email reales** con un toque.
- **Buscador multi-red**: busca en tu directorio + abre la búsqueda real en Google, Facebook, X, Instagram, Telegram, TikTok y LinkedIn.
- **Fichas enriquecidas (demo)**: ID de llamadas con redes sociales, reputación antispam y "guardar/actualizar contacto con toda la información".
- **Modo incógnito multi-cuenta (demo de UX)**: hasta 4 cuentas por app, bandeja privada sin "visto azul", siempre en oscuro.
- **Temas**: Azul Marino (claro) y Negro Ónix (oscuro) funcionales.

## ✅ Qué es real hoy y qué es demo

| Función | Estado |
|---|---|
| Ver tu directorio del teléfono | ✅ Real (permiso READ_CONTACTS) |
| Llamadas / SMS / WhatsApp / email | ✅ Real (intents del sistema) |
| Búsqueda en redes (Google, FB, X, IG, TG, TikTok, LinkedIn) | ✅ Real (abre la búsqueda) |
| Temas claro/oscuro | ✅ Real |
| Historial de llamadas | 🔶 Demo (siguiente paso: `call_log`) |
| ID de llamadas + antispam | 🔶 Demo de UX — requiere API/backend tipo Truecaller |
| Modo incógnito (leer sin abrir) | 🔶 Demo de UX — requiere NotificationListenerService nativo |
| Multi-cuenta WhatsApp/Telegram | 🔶 Demo de UX — requiere perfiles/clonación |

## 🚀 Compilar

Requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+ (Dart 3.2+).

```bash
cd GekoCall
flutter pub get
flutter run                    # probar en dispositivo/emulador
flutter build apk --release    # → build/app/outputs/flutter-apk/app-release.apk
```

> Las carpetas `android/` e `ios/` ya vienen preparadas (permisos de contactos
> e intents incluidos). Si las borras, regenera con:
> `flutter create . --org com.gekocall --platforms=android,ios`

## 📂 Estructura

```
lib/
├── main.dart                 # App + navegación inferior
├── theme.dart                # Paleta azul marino + temas claro/oscuro
├── state.dart                # Estado global (modo oscuro)
├── models.dart               # Modelos de datos demo
├── data/demo_data.dart       # Datos demo (fichas, llamadas, chats)
├── services/
│   └── device_services.dart  # Contactos reales, llamadas, SMS, WhatsApp, búsquedas
├── widgets/
│   ├── common.dart           # Avatares, iconos de redes, tarjetas
│   └── sheets.dart           # Fichas, teclado, pantalla de llamada
└── screens/
    ├── recientes_screen.dart
    ├── contactos_screen.dart # Directorio real + demo
    ├── buscar_screen.dart    # Directorio + búsqueda en redes real + fichas
    ├── incognito_screen.dart # Modo incógnito multi-cuenta
    └── ajustes_screen.dart
```

## 📱 Permisos

Declarados en `android/app/src/main/AndroidManifest.xml`:
`READ_CONTACTS` + intents de `tel`, `sms`, `mailto` y `https`.

## 🔌 Roadmap

1. **Historial de llamadas real** (`call_log`).
2. **ID de llamadas / antispam real**: `CallScreeningService` + API de reputación.
3. **Modo incógnito real**: `NotificationListenerService` (leer sin abrir la app).
4. **Multi-cuenta real**: perfiles de Android / clonación de apps.
5. **Firma de producción + Google Play** (`flutter build appbundle`).

---
GekoCall v1.1 · App Flutter · Edición Azul Marino
