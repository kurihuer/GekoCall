import 'package:flutter/material.dart';

import '../models.dart';
import '../theme.dart';

/// Colores de marca de cada red social.
const Map<String, Color> netColors = {
  'google': Color(0xFF4285F4),
  'facebook': Color(0xFF1877F2),
  'x': Color(0xFF0F1419),
  'instagram': Color(0xFFDD2A7B),
  'telegram': Color(0xFF229ED9),
  'whatsapp': Color(0xFF25D366),
  'tiktok': Color(0xFF010101),
  'linkedin': Color(0xFF0A66C2),
  'snapchat': Color(0xFFF5C400),
};

const Map<String, String> netLabels = {
  'google': 'Google',
  'facebook': 'Facebook',
  'x': 'X',
  'instagram': 'Instagram',
  'telegram': 'Telegram',
  'whatsapp': 'WhatsApp',
  'tiktok': 'TikTok',
  'linkedin': 'LinkedIn',
  'snapchat': 'Snapchat',
};

/// Icono genérico a partir del nombre usado en los datos.
IconData glyph(String name) {
  switch (name) {
    case 'phone':
      return Icons.phone_rounded;
    case 'phoneMiss':
      return Icons.phone_missed_rounded;
    case 'video':
      return Icons.videocam_rounded;
    case 'chat':
      return Icons.chat_bubble_rounded;
    case 'send':
      return Icons.send_rounded;
    case 'cam':
      return Icons.camera_alt_rounded;
    case 'pin':
      return Icons.place_rounded;
    case 'sim':
      return Icons.sim_card_rounded;
    case 'mail':
      return Icons.mail_outline_rounded;
    case 'case':
      return Icons.work_outline_rounded;
    case 'shield':
      return Icons.shield_rounded;
    case 'warn':
      return Icons.warning_amber_rounded;
    case 'star':
      return Icons.star_rounded;
    case 'block':
      return Icons.block_rounded;
    case 'ghost':
      return Icons.visibility_off_rounded;
    case 'check':
      return Icons.check_rounded;
    case 'refresh':
      return Icons.refresh_rounded;
    case 'eye':
      return Icons.remove_red_eye_rounded;
    case 'lock':
      return Icons.lock_outline_rounded;
    case 'clock':
      return Icons.schedule_rounded;
    case 'mic':
      return Icons.mic_rounded;
    case 'globe':
      return Icons.public_rounded;
    case 'bell':
      return Icons.notifications_rounded;
    case 'users':
      return Icons.people_alt_rounded;
    case 'plus':
      return Icons.add_rounded;
    case 'sparkle':
      return Icons.auto_awesome_rounded;
    case 'layers':
      return Icons.layers_rounded;
    case 'doc':
      return Icons.description_rounded;
    case 'music':
      return Icons.music_note_rounded;
    case 'insta':
      return Icons.camera_alt_rounded;
    case 'work':
      return Icons.work_rounded;
    case 'ghostApp':
      return Icons.pest_control_rodent;
    default:
      return Icons.circle;
  }
}

/// Glifo de red social dentro de un círculo de color de marca.
Widget netIcon(String net, double size) {
  final color = netColors[net] ?? Colors.grey;
  Widget child;
  switch (net) {
    case 'facebook':
      child = Text('f',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.62,
              fontWeight: FontWeight.w800,
              height: 1));
    case 'x':
      child = Text('X',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.46,
              fontWeight: FontWeight.w800,
              height: 1));
    case 'linkedin':
      child = Text('in',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.42,
              fontWeight: FontWeight.w800,
              height: 1));
    case 'instagram':
      child = Icon(Icons.camera_alt_rounded, color: Colors.white, size: size * 0.52);
    case 'telegram':
      child = Icon(Icons.send_rounded, color: Colors.white, size: size * 0.52);
    case 'whatsapp':
      child = Icon(Icons.chat_bubble_rounded, color: Colors.white, size: size * 0.52);
    case 'tiktok':
      child = Icon(Icons.music_note_rounded, color: Colors.white, size: size * 0.55);
    case 'snapchat':
      child = Text('S',
          style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.52,
              fontWeight: FontWeight.w800,
              height: 1));
    default:
      child = Icon(Icons.public, color: Colors.white, size: size * 0.52);
  }
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: FittedBox(child: child),
  );
}

/// Fila compacta de redes sociales del contacto.
Widget netsRow(List<Social> socials, double size) {
  final shown = socials.take(5).toList();
  final extra = socials.length - shown.length;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final s in shown) ...[
        netIcon(s.net, size),
        const SizedBox(width: 4),
      ],
      if (extra > 0)
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
              color: Color(0xFFE7ECF5), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text('+$extra',
              style: TextStyle(
                  fontSize: size * 0.38,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF4A5B78))),
        ),
    ],
  );
}

/// Avatar con foto (si existe) y fallback con iniciales.
Widget avatar(Contact c, double size) {
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: c.color,
    ),
    clipBehavior: Clip.antiAlias,
    child: c.img == null
        ? Center(
            child: Text(c.initials,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.36,
                    fontWeight: FontWeight.w800)),
          )
        : Image.asset(
            c.img!,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Center(
              child: Text(c.initials,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: size * 0.36,
                      fontWeight: FontWeight.w800)),
            ),
          ),
  );
}

/// Etiqueta pill.
Widget pill(String text, Color bg, Color fg,
    {double fontSize = 9.5, bool bordered = false}) {
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(8),
      border: bordered ? Border.all(color: fg.withOpacity(.25)) : null,
    ),
    child: Text(text,
        style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: .5,
            color: fg)),
  );
}

/// Encabezado de sección en contenido.
Widget sectionTitle(String text, {Color? color}) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(6, 18, 6, 8),
    child: Text(text,
        style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.3,
            color: color ?? const Color(0xFF6C7C95))),
  );
}

/// Encabezado azul marino de cada pantalla.
Widget screenHeader({required List<Widget> children}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
    decoration: const BoxDecoration(
      gradient: GekoColors.headerGradient,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(26)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    ),
  );
}

/// Tarjeta estándar.
Widget card(BuildContext context, Widget child,
    {EdgeInsetsGeometry padding = const EdgeInsets.all(15)}) {
  final p = Palette.of(context);
  return Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 13),
    padding: padding,
    decoration: BoxDecoration(
      color: p.card,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: p.line),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(.07),
            blurRadius: 22,
            offset: const Offset(0, 8)),
      ],
    ),
    child: child,
  );
}

/// Botón de acción relleno.
Widget actionButton(BuildContext context,
    {required String label,
    required IconData icon,
    required Color bg,
    required Color fg,
    VoidCallback? onTap,
    Widget? leading}) {
  return Expanded(
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        height: 46,
        margin: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: bg == Colors.transparent || bg == Colors.white
              ? Border.all(color: Palette.of(context).line)
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 6)],
            Icon(icon, size: 15, color: fg),
            const SizedBox(width: 6),
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 12.2, fontWeight: FontWeight.w800, color: fg)),
            ),
          ],
        ),
      ),
    ),
  );
}

void gekoSnack(BuildContext context, String msg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: GekoColors.navy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content:
          Text(msg, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
    ));
}
