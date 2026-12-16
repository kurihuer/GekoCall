# GekoCall 🦎 — Llamadas y Contactos Inteligentes

App **Flutter real** (Android) que fusiona lo mejor de **Sync.ME + Eyecon + CallApp + Truecaller + Peachy Calls**.

**v2.3 — funciones reales, sin datos ni interruptores de demostración.** Todo lo que tocas funciona y se guarda.

## ✅ Funciones reales

| Función | Cómo funciona |
|---|---|
| 📇 Directorio real del teléfono | Lee tus contactos (READ_CONTACTS) y se actualiza al volver a la app |
| 📞 Llamadas / SMS / WhatsApp / email | Intents reales del sistema, con un toque |
| 🕑 Historial real de llamadas | CallLog nativo (nombre, tipo, fecha, duración) con permiso y estado reales |
| 🛡️ Identificador de llamadas y bloqueo | `CallScreeningService` con rol de Android: dice quién llama y rechaza los números de tu lista |
| 🕵️ Modo incógnito | `NotificationListenerService`: captura mensajes de WhatsApp, Telegram, Messenger, Instagram y Signal sin abrir las apps; se guardan en disco y sobreviven al cierre de la app |
| 🔎 Búsqueda en redes | Abre la búsqueda real en Google, Facebook, X, Instagram, Telegram, TikTok y LinkedIn |
| 🔒 Privacidad real | Captura de mensajes en pausa/activa y bloqueo de capturas de pantalla (`FLAG_SECURE`) persistentes |
| 🌗 Temas | Azul Marino (claro) y Negro Ónix (oscuro), guardados entre sesiones |

## 🚀 Compilar

```bash
cd GekoCall
flutter pub get
flutter run                    # probar en dispositivo/emulador
flutter build apk --release    # → build/app/outputs/flutter-apk/app-release.apk
```

> `android/` e `ios/` vienen configurados (permisos, servicios nativos e icono).
> La fuente Manrope va incluida en `assets/fonts/` (no necesita internet al arrancar).

## ⚙️ Activar las funciones nativas (una sola vez)

Desde **Ajustes → Activar funciones del sistema** o desde el onboarding:

1. **Contactos** → concede el permiso de contactos.
2. **Identificador de llamadas** → acepta el rol "Identificación de llamadas y spam" de Android. Si estás en Android 13+, permite también las notificaciones para ver los avisos.
3. **Modo incógnito** → activa "GekoCall Incógnito" en *Acceso a notificaciones*.
4. **Historial de llamadas** → concede el permiso.

Cada fila muestra **Activo** cuando el permiso ya está concedido. Los interruptores de Protección y Privacidad se guardan y los aplican los servicios nativos.

## 🧩 Correcciones de la v2.3

- Arranque más rápido: fuentes empaquetadas (se eliminó la descarga de `google_fonts`) y temas cacheados.
- Historial, contactos, búsqueda, incógnito y ajustes se refrescan al volver a la app o cambiar de pestaña.
- La búsqueda de contactos por nombre ya no devuelve todos los contactos.
- Se distingue "sin permiso" de "sin llamadas / agenda vacía".
- El modo incógnito persiste los mensajes en disco, evita duplicados y muestra el estado real del acceso a notificaciones.
- Los interruptores de Ajustes (bloqueo, avisos, incógnito, capturas) son reales y persistentes.
- El identificador de llamadas ya no usa números de spam de ejemplo: bloquea exactamente tu lista.
- El tema oscuro se guarda entre sesiones.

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
    ├── incognito_screen.dart   # Bandeja incógnito real (captura persistente)
    ├── onboarding_screen.dart  # Permisos con estado real
    └── ajustes_screen.dart     # Permisos, protección, privacidad y temas
android/.../kotlin/com/gekocall/gekocall/
├── MainActivity.kt               # Puente Flutter↔Android (permisos, estado, CallLog, ajustes)
├── GekoCallScreeningService.kt   # Identificador/bloqueo de llamadas
├── GekoNotificationListener.kt   # Captura de mensajes (incógnito persistente)
└── NumberUtils.kt                # Comparación de números con/sin prefijo
```

## 🔌 Roadmap

1. **Multi-cuenta** (hasta 4 cuentas por app de mensajería).
2. **Grabación de llamadas**.
3. **Base de reputación de números en la nube** (antispam comunitario).
4. **Firma de producción + Google Play** (`flutter build appbundle`).

---
GekoCall v2.3 · App Flutter · Edición Azul Marino
