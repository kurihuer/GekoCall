# GekoCall — Llamadas & Contactos Inteligentes 📱

App Flutter real (Android + iOS) que fusiona lo mejor de **Sync.ME + Eyecon + CallApp + Truecaller + Peachy Calls**:

- **ID de llamadas visual** con redes sociales integradas en la vista de llamada (estilo Eyecon/CallApp).
- **Buscador multi-red** (Teléfono, Facebook, X, Telegram, Instagram, TikTok, LinkedIn, WhatsApp) con ficha completa al instante.
- **Guardar / actualizar contactos con toda la información** encontrada (fotos, redes, emails, empresas, direcciones).
- **Protección antispam** con reputación y reportes por número (estilo Truecaller).
- **Modo incógnito**: lee WhatsApp, Telegram, Messenger e Instagram sin abrirlos (sin visto azul, sin “en línea”, con anti-borrado y audios sin reproducir).
- **Multi-cuenta**: hasta **4 cuentas por app**, cada una con su bandeja incógnito independiente.
- **Modo oscuro**: la sección Incógnito siempre en oscuro + tema global “Negro Ónix”.
- Estética **azul marino elegante** con tema claro “Azul Marino”.

## 🚀 Compilar y ejecutar

Requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+ (Dart 3.2+).

```bash
cd GekoCall

# 1) Generar las carpetas de plataformas (android/ios) la primera vez:
flutter create . --org com.gekocall --platforms=android,ios

# 2) Dependencias
flutter pub get

# 3) Ejecutar en un dispositivo o emulador
flutter run

# 4) Compilar el APK de Android (instalable)
flutter build apk --release
# → build/app/outputs/flutter-apk/app-release.apk
```

## 📂 Estructura

```
lib/
├── main.dart               # App + navegación inferior con buscador central
├── theme.dart              # Paleta azul marino, temas claro/oscuro
├── state.dart              # Estado global (modo oscuro)
├── models.dart             # Contacto, llamada, conversación, cuenta…
├── data/demo_data.dart     # Datos demo (sustituir por tu API)
├── widgets/
│   ├── common.dart         # Avatares, iconos de redes, tarjetas, snacks
│   └── sheets.dart         # Ficha, actualización, vista previa, llamada, teclado
└── screens/
    ├── recientes_screen.dart   # Historial + vista de llamada + teclado
    ├── contactos_screen.dart   # Agenda enriquecida
    ├── buscar_screen.dart      # Buscador multi-red con ficha completa
    ├── incognito_screen.dart   # Modo incógnito + submenú multi-cuenta
    └── ajustes_screen.dart     # Ajustes, redes, temas, multi-cuenta
assets/images/              # Avatares demo
```

## 📱 Permisos (AndroidManifest.xml)

Añade dentro de `<manifest>` al generar las plataformas:

```xml
<uses-permission android:name="android.permission.READ_CONTACTS"/>
<uses-permission android:name="android.permission.CALL_PHONE"/>
<uses-permission android:name="android.permission.RECORD_AUDIO"/>
<uses-permission android:name="android.permission.READ_PHONE_STATE"/>
<uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
```

> **Modo incógnito**: en producción se basa en *Acceso a notificaciones*
> (NotificationListenerService en Android / extensiones en iOS). Captura cada
> mensaje al llegar y lo muestra en la bandeja privada de GekoCall, sin abrir la
> app original: ni visto, ni “en línea”, ni marcar como leído.

## 🔌 Siguientes pasos (roadmap)

1. **Identificación de llamadas real**: servicios tipo NumVerify/Twilio o base propia + `CallScreeningService` (Android).
2. **Perfiles sociales**: APIs de Facebook/X/Telegram/LinkedIn (o enriquecimiento por servidor).
3. **Sincronización de agenda**: `flutter_contacts` + fusión inteligente de duplicados.
4. **Grabación de llamadas** y bloqueo de spam con listas comunitarias.
5. **Multi-cuenta real**: instancias/clonación por perfil de usuario (Android Work Profile / perfiles múltiples).
6. Publicación en **Google Play** y **App Store** (`flutter build appbundle`).

---
GekoCall v1.0 · Prototipo funcional Flutter · Edición Azul Marino
