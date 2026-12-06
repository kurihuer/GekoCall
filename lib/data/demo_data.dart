import '../models.dart';

/// Datos demo para el prototipo. En producción se sustituyen por la API de GekoCall.
class DemoData {
  static final List<Contact> contacts = [
    Contact(
      id: 'laura',
      name: 'Laura Gómez',
      num: '+34 612 884 210',
      type: 'Móvil',
      city: 'Madrid, España',
      carrier: 'Movistar',
      email: 'laura.gomez@gmail.com',
      job: 'Directora de Diseño @ Nubelo',
      img: 'assets/images/av-laura.png',
      colorValue: 0xFF5B7CFA,
      verified: true,
      fav: true,
      mutual: 'Marcos Rivera, Sofía Fernández y 3 más',
      socials: const [
        Social('instagram', '@lauragomez', '12,4 K seguidores'),
        Social('tiktok', '@laura.g', '8,4 K seguidores'),
        Social('telegram', '@laura_g', 'Activo hace 2 h'),
        Social('whatsapp', 'Móvil', 'En línea'),
        Social('linkedin', 'Laura Gómez', 'Nubelo · 500+'),
        Social('facebook', 'laura.gomez', '480 amigos'),
        Social('x', '@lgomez', '312 seguidores'),
      ],
      act: const [
        Activity('phone', 'Llamada saliente · 12 min', 'Hoy 09:41'),
        Activity('instagram', 'Nueva foto publicada', 'Ayer 19:20'),
        Activity('chat', 'Mensaje de WhatsApp respondido', 'Ayer 12:04'),
      ],
    ),
    Contact(
      id: 'marcos',
      name: 'Marcos Rivera',
      num: '+34 699 210 774',
      type: 'Móvil',
      city: 'Barcelona, España',
      carrier: 'Orange',
      email: 'marcos.rivera@outlook.es',
      job: 'CEO @ Rivera Logística',
      img: 'assets/images/av-marcos.png',
      colorValue: 0xFF1FA971,
      verified: true,
      fav: true,
      mutual: 'Laura Gómez y 2 más',
      socials: const [
        Social('linkedin', 'Marcos Rivera', 'RivLog · 2.100+'),
        Social('x', '@marcosrivera', '1,8 K seguidores'),
        Social('facebook', 'marcos.rivera.es', '912 amigos'),
        Social('instagram', '@marcosrivera_es', '3,2 K'),
        Social('whatsapp', 'Móvil', 'Hace 25 min'),
      ],
      act: const [
        Activity('phone', 'Llamada entrante · 4 min', 'Ayer 18:32'),
        Activity('linkedin', 'Cambio de puesto: CEO', 'Hace 3 días'),
      ],
    ),
    Contact(
      id: 'sofia',
      name: 'Sofía Fernández',
      num: '+34 645 902 331',
      type: 'Móvil',
      city: 'Valencia, España',
      carrier: 'Vodafone',
      email: 'sofia.fdez@gmail.com',
      job: 'Fotógrafa freelance',
      img: 'assets/images/av-sofia.png',
      colorValue: 0xFFE5484D,
      fav: true,
      mutual: 'Laura Gómez y 1 más',
      socials: const [
        Social('instagram', '@sofia.fotografia', '24,1 K seguidores'),
        Social('tiktok', '@sofiafotografia', '112 K seguidores'),
        Social('snapchat', '@sofiafdez', 'Activa'),
        Social('telegram', '@sofiaf', 'Hace 1 h'),
        Social('whatsapp', 'Móvil', 'En línea'),
        Social('facebook', 'sofia.fernandez.photo', '1.200 seguidores'),
      ],
      act: const [
        Activity('tiktok', 'Nuevo vídeo: “Luz de Valencia”', 'Hoy 08:15'),
        Activity('phone', 'Llamada perdida', 'Ayer 21:47'),
      ],
    ),
    Contact(
      id: 'daniel',
      name: 'Daniel Ortega',
      num: '+34 611 457 209',
      type: 'Móvil',
      city: 'Sevilla, España',
      carrier: 'Movistar',
      email: 'daniel.ortega@gmail.com',
      job: 'Ingeniero de Software @ CloudWare',
      img: 'assets/images/av-daniel.png',
      colorValue: 0xFF7C5CFF,
      mutual: 'Marcos Rivera',
      socials: const [
        Social('telegram', '@dortega', 'Activo ayer'),
        Social('x', '@danielort_dev', '890 seguidores'),
        Social('linkedin', 'Daniel Ortega', 'CloudWare · 500+'),
        Social('whatsapp', 'Móvil', 'Hace 3 h'),
        Social('instagram', '@daniel.ort', '512'),
      ],
      act: const [
        Activity('chat', 'Mensaje de Telegram', 'Ayer 20:11'),
        Activity('phone', 'Llamada entrante · 21 min', 'Hace 2 días'),
      ],
    ),
    Contact(
      id: 'mama',
      name: 'Mamá',
      num: '+34 622 145 890',
      type: 'Móvil',
      city: 'Bilbao, España',
      carrier: 'Yoigo',
      colorValue: 0xFFF5A623,
      fav: true,
      socials: const [
        Social('whatsapp', 'Móvil', 'En línea'),
        Social('telegram', '@mama_tere', 'Hace 20 min'),
      ],
      act: const [
        Activity('chat', 'WhatsApp: “¿Vienes a cenar?”', 'Hoy 10:12'),
        Activity('phone', 'Llamada entrante · 8 min', 'Hoy 08:02'),
      ],
    ),
    Contact(
      id: 'carmen',
      name: 'Carmen López',
      num: '+34 677 331 220',
      type: 'Móvil',
      city: 'Zaragoza, España',
      carrier: 'Telefónica',
      email: 'carmen.lopez@gmail.com',
      job: 'Fisioterapeuta @ Clínica Vital',
      colorValue: 0xFF0FA3B1,
      reports: 1,
      socials: const [
        Social('instagram', '@carmenlopez.fisio', '2,8 K'),
        Social('facebook', 'carmen.lopez.fisio', '640 amigos'),
        Social('whatsapp', 'Móvil', 'Hace 5 h'),
      ],
      act: const [Activity('phone', 'Llamada saliente · 3 min', 'Hace 3 días')],
    ),
    Contact(
      id: 'ivan',
      name: 'Iván Martín',
      num: '+34 688 442 117',
      type: 'Móvil',
      city: 'Málaga, España',
      carrier: 'Digi',
      email: 'ivanmartin@gmail.com',
      job: 'Creador de contenido',
      colorValue: 0xFF111827,
      verified: true,
      mutual: 'Sofía Fernández',
      socials: const [
        Social('tiktok', '@ivanmartin', '340 K seguidores'),
        Social('instagram', '@ivan.martin', '88 K'),
        Social('x', '@ivanmartin_', '12 K'),
        Social('snapchat', '@ivanm', 'Activo'),
        Social('whatsapp', 'Móvil', 'En línea'),
      ],
      act: const [Activity('tiktok', 'Live programada: hoy 21:00', 'Hace 1 h')],
    ),
    Contact(
      id: 'dental',
      name: 'Clínica Dental Sonrisa',
      num: '+34 911 234 567',
      type: 'Empresa',
      city: 'Madrid, España',
      carrier: 'Fijo · Madrid',
      email: 'citas@dentalsonrisa.es',
      job: 'Odontología · Cita previa',
      colorValue: 0xFF2F6BFF,
      verified: true,
      biz: true,
      socials: const [
        Social('facebook', 'DentalSonrisaMadrid', '4,1 K seguidores'),
        Social('instagram', '@clinicadentalsonrisa', '6,7 K'),
        Social('whatsapp', 'Atención', 'Responde en min'),
        Social('linkedin', 'Clínica Dental Sonrisa', '32 empleados'),
      ],
      act: const [Activity('phone', 'Recordatorio de cita', 'Hace 1 día')],
    ),
    Contact(
      id: 'banco',
      name: 'Banco Atlántico',
      num: '+34 900 123 456',
      type: 'Empresa · Verificado',
      city: 'España · Línea gratuita',
      carrier: 'Fijo nacional',
      email: 'ayuda@bancoatlantico.es',
      job: 'Atención al cliente oficial',
      colorValue: 0xFF123763,
      verified: true,
      biz: true,
      socials: const [
        Social('x', '@bancoatlantico', 'Soporte 24/7'),
        Social('facebook', 'BancoAtlantico', '12 K'),
        Social('linkedin', 'Banco Atlántico', '8.400 empleados'),
      ],
      act: const [Activity('phone', 'Llamada entrante · 2 min', 'Hace 4 días')],
    ),
    Contact(
      id: 'spam1',
      name: 'Publicidad y Encuestas',
      num: '+34 655 120 004',
      type: 'Móvil · Reportado',
      city: 'Ubicación no disponible',
      carrier: 'Operador virtual',
      colorValue: 0xFF8A99B3,
      spam: 96,
      reports: 214,
      act: const [Activity('warn', 'Bloqueado automáticamente', 'Hoy 08:57')],
    ),
    Contact(
      id: 'spam2',
      name: 'Supuesto Soporte Bancario',
      num: '+34 910 555 901',
      type: 'Fijo · Estafa conocida',
      city: 'Madrid (supuesto)',
      carrier: 'VoIP',
      colorValue: 0xFF8A99B3,
      spam: 99,
      reports: 1893,
      act: const [
        Activity('warn', 'Intento de phishing detectado', 'Ayer 17:40'),
      ],
    ),
  ];

  static Contact byId(String id) => contacts.firstWhere((c) => c.id == id);

  static final List<CallEntry> calls = [
    const CallEntry(
        contactId: 'laura', dir: 'in', time: '09:41', day: 'HOY', dur: '12 min', rec: true),
    const CallEntry(contactId: 'mama', dir: 'miss', time: '08:02', day: 'HOY'),
    const CallEntry(
        contactId: 'spam1', dir: 'miss', time: '08:57', day: 'HOY', spam: true, blocked: true),
    const CallEntry(
        contactId: 'sofia', dir: 'out', time: '08:20', day: 'HOY', dur: '4 min', video: true),
    const CallEntry(
        contactId: 'dental', dir: 'out', time: '19:12', day: 'AYER', dur: '2 min', rec: true),
    const CallEntry(contactId: 'marcos', dir: 'in', time: '18:32', day: 'AYER', dur: '4 min'),
    const CallEntry(contactId: 'sofia', dir: 'miss', time: '21:47', day: 'AYER', video: true),
    const CallEntry(
        contactId: 'daniel', dir: 'in', time: '16:05', day: 'AYER', dur: '21 min', rec: true),
    const CallEntry(
        contactId: 'spam2', dir: 'miss', time: '17:40', day: 'AYER', spam: true, blocked: true),
    const CallEntry(contactId: 'ivan', dir: 'out', time: '12:30', day: 'ESTA SEMANA', dur: '7 min'),
    const CallEntry(contactId: 'carmen', dir: 'in', time: '11:15', day: 'ESTA SEMANA', dur: '3 min'),
    const CallEntry(contactId: 'banco', dir: 'in', time: '10:02', day: 'ESTA SEMANA', dur: '2 min'),
    const CallEntry(
        contactId: 'marcos', dir: 'out', time: '09:47', day: 'ESTA SEMANA', dur: '15 min', rec: true),
  ];

  static final List<ChatThread> threads = [
    ChatThread(
      app: 'whatsapp', acc: 'wa1', name: 'Mamá', time: '10:12', unread: 3,
      prev: '¿Vienes a cenar el domingo? He hecho tu tortilla, la de siempre 😊',
      msgs: const [
        ChatMsg(true, '¿Vienes a cenar el domingo?', '10:10'),
        ChatMsg(true, 'He hecho tu tortilla, la de siempre 😊', '10:11'),
        ChatMsg(true, 'Avísame cuando puedas', '10:12'),
      ],
    ),
    ChatThread(
      app: 'whatsapp', acc: 'wa1', name: 'Laura Gómez', time: '09:30', unread: 1,
      prev: 'Te paso las fotos del evento por aquí, las buenas están en el drive 🔗',
      msgs: const [
        ChatMsg(true, '¡Buenos días! ¿Viste el mail?', '09:28'),
        ChatMsg(true, 'Te paso las fotos del evento por aquí', '09:30'),
      ],
    ),
    ChatThread(
      app: 'whatsapp', acc: 'wa1', name: 'Grupo · Piso compartido', time: 'Ayer 18:44', unread: 8,
      prev: 'Nacho: ¿Alguien paga la luz hoy? Es que toca y no quiero liarla con el recibo',
      msgs: const [
        ChatMsg(true, 'Nacho: ¿Alguien paga la luz hoy?', '18:42'),
        ChatMsg(true, 'Nacho: Es que toca y no quiero liarla con el recibo', '18:44'),
      ],
    ),
    ChatThread(
      app: 'whatsapp', acc: 'wa2', name: 'Clientes · Rivera Logística', time: '09:47', unread: 2,
      prev: 'Marcos: Confirmado para el jueves a las 10:00. Traed la documentación del envío.',
      msgs: const [
        ChatMsg(true, 'Marcos: Confirmado para el jueves a las 10:00', '09:45'),
        ChatMsg(true, 'Traed la documentación del envío', '09:47'),
      ],
    ),
    ChatThread(
      app: 'whatsapp', acc: 'wa2', name: 'Proveedor Nubelo', time: 'Ayer 17:20', unread: 1,
      prev: 'Presupuesto actualizado adjunto (PDF) — válido hasta el viernes.',
      msgs: const [
        ChatMsg(true, 'Presupuesto actualizado adjunto (PDF)', '17:18'),
        ChatMsg(true, 'Válido hasta el viernes', '17:20'),
      ],
    ),
    ChatThread(
      app: 'whatsapp', acc: 'wa3', name: 'Grupo Familia ❤️', time: '08:55', unread: 5,
      prev: 'Papá: ¿Alguien trae el pan el domingo? Que se me olvida siempre…',
      msgs: const [
        ChatMsg(true, 'Papá: ¿Alguien trae el pan el domingo?', '08:53'),
        ChatMsg(true, 'Papá: Que se me olvida siempre…', '08:55'),
      ],
    ),
    ChatThread(
      app: 'telegram', acc: 'tg1', name: 'Daniel Ortega', time: 'Ayer 20:11', unread: 1,
      prev: '🎧 Nota de voz 0:42 — escuchada en modo incógnito, sin marcar como reproducida',
      msgs: const [ChatMsg(true, '[Nota de voz 0:42] · escuchada sin marcar', '20:11')],
    ),
    ChatThread(
      app: 'telegram', acc: 'tg2', name: 'Equipo CloudWare · Canal', time: '09:58', unread: 12,
      prev: 'Deploy 2.4 completado ✅ La ventana de mantenimiento termina a las 12:00.',
      msgs: const [
        ChatMsg(true, 'Deploy 2.4 completado ✅', '09:55'),
        ChatMsg(true, 'Ventana de mantenimiento hasta las 12:00', '09:56'),
        ChatMsg(true, 'Revisad el changelog antes de continuar', '09:58'),
      ],
    ),
    ChatThread(
      app: 'telegram', acc: 'tg2', name: 'Alertas del servidor', time: '07:31', unread: 4,
      prev: '⚠️ Latencia elevada en eu-west-1 durante 4 min. Recuperado automáticamente.',
      msgs: const [
        ChatMsg(true, '⚠️ Latencia elevada en eu-west-1', '07:29'),
        ChatMsg(true, 'Duración 4 min · recuperado automáticamente', '07:31'),
      ],
    ),
    ChatThread(
      app: 'telegram', acc: 'tg3', name: 'Curso Flutter ES', time: 'Ayer 21:40', unread: 2,
      prev: 'Nuevo módulo: animaciones implícitas y hero widgets. Ejercicio para mañana.',
      msgs: const [
        ChatMsg(true, 'Nuevo módulo: animaciones implícitas', '21:38'),
        ChatMsg(true, 'Ejercicio para mañana', '21:40'),
      ],
    ),
    ChatThread(
      app: 'messenger', acc: 'ms1', name: 'Marcos Rivera', time: 'Ayer 19:02', unread: 1,
      prev: 'Borraron el mensaje… 👀 (recuperado por modo incógnito): “Al final no puedo mañana”',
      msgs: const [
        ChatMsg(true, 'Oye, mañana…', '19:01'),
        ChatMsg(true, '[mensaje eliminado por el remitente · recuperado]', '19:02'),
      ],
    ),
    ChatThread(
      app: 'instagram', acc: 'ig1', name: '@sofia.fotografia', time: 'Ayer 22:14', unread: 2,
      prev: '¿Hacemos sesión el jueves? Tengo la luz perfecta a las 18:30 en el puerto.',
      msgs: const [
        ChatMsg(true, '¿Hacemos sesión el jueves?', '22:13'),
        ChatMsg(true, 'Tengo la luz perfecta a las 18:30 en el puerto', '22:14'),
      ],
    ),
    ChatThread(
      app: 'instagram', acc: 'ig1', name: '@ivan.martin', time: 'Ayer 21:03', unread: 1,
      prev: '🎬 Te etiqueté en el vídeo nuevo, míralo cuando puedas (sin abrir la app 😎)',
      msgs: const [ChatMsg(true, '🎬 Te etiqueté en el vídeo nuevo', '21:03')],
    ),
  ];

  static const Map<String, List<Account>> accounts = {
    'whatsapp': [
      Account(id: 'wa1', name: 'Personal', num: '+34 612 884 210'),
      Account(id: 'wa2', name: 'Trabajo', num: '+34 699 210 774'),
      Account(id: 'wa3', name: 'Familiar', num: '+34 622 145 890'),
    ],
    'telegram': [
      Account(id: 'tg1', name: 'Personal', num: '+34 611 457 209'),
      Account(id: 'tg2', name: 'Trabajo', num: '+34 600 111 222'),
      Account(id: 'tg3', name: 'Estudios', num: '+34 633 444 555'),
    ],
    'messenger': [Account(id: 'ms1', name: 'Personal', num: '+34 699 210 774')],
    'instagram': [Account(id: 'ig1', name: 'Personal', num: '+34 645 902 331')],
  };

  static const Map<String, MessagingApp> apps = {
    'whatsapp': MessagingApp(
        key: 'whatsapp', label: 'WhatsApp', icon: 'chat', colorValue: 0xFF25D366),
    'telegram': MessagingApp(
        key: 'telegram', label: 'Telegram', icon: 'send', colorValue: 0xFF229ED9),
    'messenger': MessagingApp(
        key: 'messenger', label: 'Messenger', icon: 'chat', colorValue: 0xFFA033FF),
    'instagram': MessagingApp(
        key: 'instagram', label: 'Instagram DM', icon: 'cam', colorValue: 0xFFDD2A7B),
  };

  static String accountName(String accId) {
    for (final list in accounts.values) {
      for (final a in list) {
        if (a.id == accId) return a.name;
      }
    }
    return 'Cuenta';
  }

  static List<ChatThread> threadsOf(String app) =>
      threads.where((t) => t.app == app).toList();
}
