import 'package:flutter/services.dart';
import 'package:flutter_contacts/flutter_contacts.dart' as fc;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

/// Contacto real del teléfono (mínimo, sin dependencias cruzadas).
class DeviceContact {
  final String id, name;
  final List<String> phones, emails;
  DeviceContact({
    required this.id,
    required this.name,
    this.phones = const [],
    this.emails = const [],
  });

  String get initials {
    final parts = name.split(' ').where((w) => w.isNotEmpty).toList();
    return parts.isEmpty
        ? '?'
        : parts.take(2).map((w) => w[0]).join().toUpperCase();
  }

  String get firstPhone => phones.isNotEmpty ? phones.first : '';

  /// Color estable derivado del nombre.
  int get colorValue {
    final palette = [
      0xFF5B7CFA, 0xFF1FA971, 0xFFE5484D, 0xFF7C5CFF, 0xFFF5A623,
      0xFF0FA3B1, 0xFF2F6BFF, 0xFFDD2A7B,
    ];
    return palette[name.hashCode.abs() % palette.length];
  }
}

/// Acceso a las funciones reales del teléfono:
/// directorio de contactos, llamadas, SMS, WhatsApp y búsqueda en redes.
class DeviceServices {
  static const _channel = MethodChannel('gekocall/device');
  static List<DeviceContact>? _cache;

  /// Contactos ya cargados (para búsquedas instantáneas, p.ej. el teclado).
  static List<DeviceContact> get contactsCache => _cache ?? [];

  /* ---------- puente nativo: identificador de llamadas e incógnito ---------- */

  /// Abre la pantalla de Android para activar a GekoCall como
  /// "Identificador de llamadas y spam" (Call screening).
  static Future<bool> openCallScreeningSettings() async {
    try {
      return await _channel.invokeMethod('openCallScreeningSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Abre el acceso a notificaciones (necesario para el modo incógnito real).
  static Future<bool> openNotificationSettings() async {
    try {
      return await _channel.invokeMethod('openNotificationSettings') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Notificaciones de mensajería capturadas sin abrir las apps.
  static Future<List<Map<String, dynamic>>> capturedNotifications() async {
    try {
      final raw = await _channel.invokeMethod<List>('getCapturedNotifications');
      return (raw ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Permiso de historial de llamadas (READ_CALL_LOG).
  static Future<bool> requestCallLogPermission() async {
    try {
      return await _channel.invokeMethod('requestCallLogPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Historial REAL de llamadas del teléfono (CallLog nativo).
  static Future<List<Map<String, dynamic>>> loadCallHistory() async {
    try {
      final granted = await requestCallLogPermission();
      if (!granted) return [];
      final raw = await _channel.invokeMethod<List>('getCallHistory');
      return (raw ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (_) {
      return [];
    }
  }

  /// Carga los contactos reales del teléfono (con permiso).
  static Future<List<DeviceContact>> loadContacts({bool force = false}) async {
    if (_cache != null && !force) return _cache!;
    try {
      final granted = await fc.FlutterContacts.requestPermission(readonly: true);
      if (!granted) {
        _cache = [];
        return _cache!;
      }
      final list = await fc.FlutterContacts.getContacts(
          withProperties: true, withThumbnail: false, sorted: true);
      _cache = list
          .map((c) => DeviceContact(
                id: c.id,
                name: c.displayName.trim().isEmpty ? 'Sin nombre' : c.displayName.trim(),
                phones: c.phones.map((p) => p.number).toList(),
                emails: c.emails.map((e) => e.address).toList(),
              ))
          .where((c) => c.phones.isNotEmpty)
          .toList();
      return _cache!;
    } catch (_) {
      _cache = [];
      return _cache!;
    }
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Llamada real: abre el marcador/aplicación de teléfono del sistema.
  static Future<bool> callNumber(String number) =>
      _launch(Uri(scheme: 'tel', path: number.replaceAll(RegExp(r'\s'), '')));

  /// SMS real.
  static Future<bool> sendSms(String number) =>
      _launch(Uri(scheme: 'sms', path: number.replaceAll(RegExp(r'\s'), '')));

  /// WhatsApp real (wa.me).
  static Future<bool> openWhatsApp(String number) {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    final intl = digits.startsWith('00') ? digits.substring(2) : digits;
    return _launch(Uri.parse('https://wa.me/$intl'));
  }

  /// Email real.
  static Future<bool> sendEmail(String email) =>
      _launch(Uri(scheme: 'mailto', path: email));

  /// Búsqueda web real (Google).
  static Future<bool> searchWeb(String query) => _launch(
      Uri.parse('https://www.google.com/search?q=${Uri.encodeComponent(query)}'));

  /// Búsqueda real en cada red social.
  static Future<bool> searchNetwork(String net, String query) async {
    final q = Uri.encodeComponent(query);
    final urls = <String, String>{
      'google': 'https://www.google.com/search?q=$q',
      'facebook': 'https://www.facebook.com/search/top?q=$q',
      'x': 'https://x.com/search?q=$q',
      'instagram': 'https://www.instagram.com/explore/search/keyword/?q=$q',
      'telegram': 'https://www.google.com/search?q=site:t.me+${Uri.encodeComponent(query)}',
      'tiktok': 'https://www.tiktok.com/search?q=$q',
      'linkedin': 'https://www.linkedin.com/search/results/all/?keywords=$q',
      'whatsapp': 'https://www.google.com/search?q=site:wa.me+${Uri.encodeComponent(query)}',
    };
    final url = urls[net] ?? urls['google']!;
    return _launch(Uri.parse(url));
  }

  /* ---------- números bloqueados (persistencia nativa real) ---------- */

  /// Números que el identificador de llamadas rechazará.
  static Future<List<String>> blockedNumbers() async {
    try {
      final raw = await _channel.invokeMethod<List>('getBlockedNumbers');
      return (raw ?? []).cast<String>();
    } catch (_) {
      return [];
    }
  }

  /// Bloquea un número para llamadas entrantes (lo aplica GekoCallScreeningService).
  static Future<bool> blockNumber(String number) async {
    try {
      return await _channel.invokeMethod('blockNumber', {'number': number}) ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Desbloquea un número.
  static Future<bool> unblockNumber(String number) async {
    try {
      return await _channel.invokeMethod('unblockNumber', {'number': number}) ?? false;
    } catch (_) {
      return false;
    }
  }

  /* ---------- ajustes persistentes ---------- */

  /// Introducción: se muestra solo la primera vez.
  static Future<bool> shouldShowIntro() async => !(await getBoolSetting('intro_seen'));

  /// Marca la introducción como vista.
  static Future<void> markIntroSeen() async {
    await setBoolSetting('intro_seen', true);
  }

  static Future<bool> getBoolSetting(String key) async {
    try {
      return await _channel.invokeMethod('getBoolSetting', {'key': key}) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> setBoolSetting(String key, bool value) async {
    try {
      return await _channel
              .invokeMethod('setBoolSetting', {'key': key, 'value': value}) ??
          false;
    } catch (_) {
      return false;
    }
  }
}
