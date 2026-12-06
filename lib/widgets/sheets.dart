import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
import '../services/device_services.dart';
import '../theme.dart';
import 'common.dart';

/// Contenedor base de las hojas inferiores.
Widget _sheet(BuildContext context, Widget content, {bool dark = false}) {
  final theme = dark ? AppTheme.dark() : Theme.of(context);
  return Theme(
    data: theme,
    child: Builder(builder: (ctx) {
      final p = Palette.of(ctx);
      return Container(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(ctx).size.height * 0.92),
        decoration: BoxDecoration(
          color: p.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 5,
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(
                  color: p.line, borderRadius: BorderRadius.circular(3)),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(17, 14, 17, 32),
                child: content,
              ),
            ),
          ],
        ),
      );
    }),
  );
}

Widget _infoRow(BuildContext context, IconData icon, String label, String value,
    {Widget? trailing}) {
  final p = Palette.of(context);
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 9),
    decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.line, style: BorderStyle.solid))),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
              color: p.blueSoft, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 15, color: GekoColors.blue),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(),
                  style: TextStyle(
                      fontSize: 9.8,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .7,
                      color: p.muted)),
              const SizedBox(height: 1),
              Text(value,
                  style: TextStyle(
                      fontSize: 12.8,
                      fontWeight: FontWeight.w700,
                      color: p.ink)),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    ),
  );
}

Widget _spamBar(BuildContext context, Contact c) {
  final p = Palette.of(context);
  final bad = c.spam > 50;
  final warn = !bad && c.reports > 0;
  final bg = bad || warn ? p.redSoft : p.greenSoft;
  final fg = bad || warn
      ? (Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFFFF9EA1)
          : const Color(0xFFB3272B))
      : (Theme.of(context).brightness == Brightness.dark
          ? const Color(0xFF7FE3B6)
          : const Color(0xFF12784F));
  final text = bad
      ? '${c.reports} reportes de spam · riesgo ${c.spam}% — publicidad agresiva o posible estafa'
      : warn
          ? '${c.reports} reporte de molestias puntuales'
          : 'Seguro · 0 reportes de spam en nuestra comunidad';
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 12),
    padding: const EdgeInsets.all(11),
    decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        Icon(bad || warn ? Icons.warning_amber_rounded : Icons.shield_rounded,
            size: 17, color: fg),
        const SizedBox(width: 9),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  fontSize: 11.5, fontWeight: FontWeight.w700, color: fg)),
        ),
      ],
    ),
  );
}

Widget _socialGrid(BuildContext context, Contact c) {
  final p = Palette.of(context);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('REDES SOCIALES VINCULADAS (${c.socials.length})',
          style: TextStyle(
              fontSize: 9.8,
              fontWeight: FontWeight.w800,
              letterSpacing: .7,
              color: p.muted)),
      const SizedBox(height: 10),
      if (c.socials.isEmpty)
        Text('Sin perfiles públicos vinculados',
            style: TextStyle(fontSize: 11.5, color: p.muted)),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 2.9,
        children: [
          for (final s in c.socials)
            GestureDetector(
              onTap: () => gekoSnack(
                  context, '${netLabels[s.net]}: ${s.handle} — abría el perfil real'),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? p.blueSoft
                        : const Color(0xFFF6F8FC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.line)),
                child: Row(
                  children: [
                    netIcon(s.net, 30),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(netLabels[s.net] ?? s.net,
                              style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                          Text('${s.handle} · ${s.meta}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 9.6,
                                  fontWeight: FontWeight.w600,
                                  color: p.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ],
  );
}

/// Ficha completa del contacto (abierta desde llamadas, contactos o búsqueda).
Future<void> showProfileSheet(BuildContext context, Contact c) {
  final p = Palette.of(context);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _sheet(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 88,
            decoration: BoxDecoration(
                gradient: GekoColors.heroGradient,
                borderRadius: BorderRadius.circular(18)),
          ),
          Transform.translate(
            offset: const Offset(0, -42),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                avatar(c, 82),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Flexible(
                            child: Text(c.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: p.ink)),
                          ),
                          if (c.verified)
                            const Padding(
                              padding: EdgeInsets.only(left: 5),
                              child: Icon(Icons.verified_rounded,
                                  size: 16, color: GekoColors.blue),
                            ),
                        ]),
                        const SizedBox(height: 2),
                        Text('${c.num} · ${c.type}',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: p.muted)),
                        const SizedBox(height: 7),
                        netsRow(c.socials, 21),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (final qa in [
                ['Llamar', Icons.phone_rounded, const Color(0xFF1FA971)],
                ['Vídeo', Icons.videocam_rounded, GekoColors.blue],
                ['Mensaje', Icons.chat_bubble_rounded, const Color(0xFF7C5CFF)],
                ['Incógnito', Icons.visibility_off_rounded, const Color(0xFF0FA3B1)],
              ])
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (qa[0] == 'Llamar') {
                        Navigator.pop(context);
                        showCallOverlay(context, c, incoming: false);
                      } else {
                        gekoSnack(context, '${qa[0]} con ${c.name}');
                      }
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 12),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? p.blueSoft
                              : const Color(0xFFF4F7FC),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: p.line)),
                      child: Column(children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                              color: qa[2] as Color,
                              borderRadius: BorderRadius.circular(12)),
                          child: Icon(qa[1] as IconData,
                              size: 17, color: Colors.white),
                        ),
                        const SizedBox(height: 5),
                        Text(qa[0] as String,
                            style: TextStyle(
                                fontSize: 9.6,
                                fontWeight: FontWeight.w800,
                                color: p.muted)),
                      ]),
                    ),
                  ),
                ),
            ],
          ),
          _infoRow(context, Icons.place_rounded, 'Ubicación', c.city),
          _infoRow(context, Icons.sim_card_rounded, 'Operadora', c.carrier,
              trailing: netsRow(c.socials, 20)),
          _infoRow(context, Icons.mail_outline_rounded, 'Email',
              c.email.isEmpty ? 'No disponible' : c.email),
          _infoRow(context, Icons.work_outline_rounded, 'Trabajo / Empresa',
              c.job.isEmpty ? 'No disponible' : c.job),
          _spamBar(context, c),
          const SizedBox(height: 4),
          _socialGrid(context, c),
          if (c.mutual.isNotEmpty && c.mutual != '—')
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(children: [
                Icon(Icons.people_alt_rounded, size: 14, color: p.muted),
                const SizedBox(width: 7),
                Expanded(
                  child: Text('Contactos en común: ${c.mutual}',
                      style: TextStyle(fontSize: 11.5, color: p.muted)),
                ),
              ]),
            ),
          const SizedBox(height: 13),
          if (c.act.isNotEmpty) ...[
            Text('Actividad reciente',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: p.ink)),
            for (final a in c.act)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                        color: p.blueSoft, borderRadius: BorderRadius.circular(10)),
                    child: Icon(glyph(a.icon), size: 15, color: GekoColors.blue),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.title,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                          Text(a.time, style: TextStyle(fontSize: 11, color: p.muted)),
                        ]),
                  ),
                ]),
              ),
          ],
          const SizedBox(height: 14),
          Row(children: [
            actionButton(context,
                label: 'Guardar',
                icon: Icons.add_rounded,
                bg: GekoColors.navy,
                fg: Colors.white, onTap: () {
              Navigator.pop(context);
              gekoSnack(context,
                  '✓ ${c.name} guardado con ${c.socials.length} redes vinculadas');
            }),
            actionButton(context,
                label: 'Actualizar',
                icon: Icons.refresh_rounded,
                bg: Colors.white,
                fg: p.ink, onTap: () {
              Navigator.pop(context);
              showMergeSheet(context, c);
            }),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            actionButton(context,
                label: 'Llamar',
                icon: Icons.phone_rounded,
                bg: GekoColors.blue,
                fg: Colors.white, onTap: () {
              Navigator.pop(context);
              showCallOverlay(context, c, incoming: false);
            }),
            actionButton(context,
                label: 'WhatsApp',
                icon: Icons.chat_bubble_rounded,
                bg: Colors.white,
                fg: p.ink,
                leading: netIcon('whatsapp', 17), onTap: () {
              gekoSnack(context, 'Abriendo WhatsApp de ${c.name}…');
            }),
            actionButton(context,
                label: 'Bloquear',
                icon: Icons.block_rounded,
                bg: p.redSoft,
                fg: Colors.red.shade400, onTap: () {
              Navigator.pop(context);
              gekoSnack(context, '⛔ ${c.name} bloqueado');
            }),
          ]),
        ],
      ),
    ),
  );
}

/// Hoja "Actualizar contacto": fusión de campos encontrados en las redes.
Future<void> showMergeSheet(BuildContext context, Contact c) {
  final fields = <List<dynamic>>[
    ['cam', 'Foto de perfil', 'Nueva foto encontrada en Instagram', 'NUEVA', true],
    ['phone', 'Teléfonos', '2 números: móvil + trabajo', 'AÑADIR', true],
    ['mail', 'Email', c.email.isEmpty ? 'Email encontrado en la red' : c.email, 'AÑADIR', true],
    ['globe', 'Redes sociales', '${c.socials.length} perfiles vinculados', 'VINCULAR', true],
    ['pin', 'Dirección', 'Calle Serrano 21, Madrid', 'AÑADIR', true],
    ['case', 'Empresa y puesto', c.job.isEmpty ? 'Información profesional' : c.job, 'AÑADIR', true],
    ['chat', 'Alias y notas', '“Lau · equipo diseño”', 'OPCIONAL', false],
  ];
  final checked = fields.map((f) => f[4] as bool).toList();
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => StatefulBuilder(
      builder: (ctx, setLocal) {
        final p = Palette.of(ctx);
        return _sheet(
          ctx,
          Column(children: [
            Center(
              child: pill('ACTUALIZAR CONTACTO', GekoColors.navy, Colors.white,
                  fontSize: 9.5),
            ),
            const SizedBox(height: 15),
            Center(child: avatar(c, 74)),
            const SizedBox(height: 9),
            Center(
              child: Text(c.name,
                  style: TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800, color: p.ink)),
            ),
            Center(
              child: Text(
                  'Información nueva encontrada en ${c.socials.length} redes',
                  style: TextStyle(fontSize: 11.5, color: p.muted)),
            ),
            const SizedBox(height: 15),
            card(
              ctx,
              Column(children: [
                for (var i = 0; i < fields.length; i++)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                        border: Border(
                            bottom: i == fields.length - 1
                                ? BorderSide.none
                                : BorderSide(color: p.line))),
                    child: Row(children: [
                      GestureDetector(
                        onTap: () => setLocal(() => checked[i] = !checked[i]),
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                              color: checked[i]
                                  ? GekoColors.blue
                                  : const Color(0xFFE3E9F2),
                              borderRadius: BorderRadius.circular(8)),
                          child: checked[i]
                              ? const Icon(Icons.check_rounded,
                                  size: 13, color: Colors.white)
                              : null,
                        ),
                      ),
                      const SizedBox(width: 11),
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                            color: p.blueSoft, borderRadius: BorderRadius.circular(12)),
                        child: Icon(glyph(fields[i][0] as String),
                            size: 15, color: GekoColors.blue),
                      ),
                      const SizedBox(width: 11),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(fields[i][1] as String,
                                  style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: p.ink)),
                              Text(fields[i][2] as String,
                                  style: TextStyle(fontSize: 11, color: p.muted)),
                            ]),
                      ),
                      pill(
                          fields[i][3] as String,
                          fields[i][3] == 'NUEVA' ? p.greenSoft : p.blueSoft,
                          fields[i][3] == 'NUEVA'
                              ? const Color(0xFF1FA971)
                              : GekoColors.blue),
                    ]),
                  ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 13),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  color: p.blueSoft,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: p.line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(Icons.auto_awesome_rounded, size: 14, color: GekoColors.blue),
                  const SizedBox(width: 7),
                  Text('Actualización inteligente',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: GekoColors.blue)),
                ]),
                const SizedBox(height: 7),
                Text(
                    'Lo que ya tienes no se pierde: GekoCall fusiona la información de cada red con tu contacto actual y la mantiene sincronizada automáticamente.',
                    style: TextStyle(
                        fontSize: 11.2,
                        height: 1.6,
                        fontWeight: FontWeight.w600,
                        color: p.muted)),
              ]),
            ),
            GestureDetector(
              onTap: () {
                Navigator.pop(ctx);
                final n = checked.where((x) => x).length;
                gekoSnack(context,
                    '✓ Contacto actualizado: $n campos con toda la información');
              },
              child: Container(
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: GekoColors.navy, borderRadius: BorderRadius.circular(14)),
                child: const Text('Actualizar con toda la información',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
          ]),
        );
      },
    ),
  );
}

/// Vista previa de conversación en modo incógnito (siempre en oscuro).
Future<void> showPeekSheet(BuildContext context, ChatThread t) {
  final app = DemoData.apps[t.app]!;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _sheet(
      context,
      dark: true,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: app.color, borderRadius: BorderRadius.circular(15)),
            child: Icon(glyph(app.icon), size: 19, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.name,
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFFE9EEF8))),
              Text(
                  '${app.label} · cuenta ${DemoData.accountName(t.acc)} · ${t.time} · ${t.unread} sin leer',
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF8FA0BC))),
            ]),
          ),
          const Icon(Icons.visibility_off_rounded,
              size: 18, color: Color(0xFF7FE3B6)),
        ]),
        Container(
          margin: const EdgeInsets.symmetric(vertical: 13),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: const Color(0xFF182744),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF22304C))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [
              Icon(Icons.visibility_off_rounded, size: 14, color: Color(0xFF6FA0FF)),
              SizedBox(width: 7),
              Text('Vista previa en modo incógnito',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF6FA0FF))),
            ]),
            const SizedBox(height: 7),
            Text(
                'Estás leyendo sin abrir la conversación: nadie ve “visto”, “en línea” ni “escribiendo”. Responde cuando quieras, con total naturalidad.',
                style: TextStyle(
                    fontSize: 11.2,
                    height: 1.6,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFA9BDE2))),
          ]),
        ),
        for (final m in t.msgs)
          Align(
            alignment:
                m.incoming ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 5),
              padding: const EdgeInsets.fromLTRB(14, 11, 14, 8),
              constraints: const BoxConstraints(maxWidth: 300),
              decoration: BoxDecoration(
                color: m.incoming ? const Color(0xFF1B2740) : GekoColors.navy,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(m.incoming ? 5 : 16),
                  bottomRight: Radius.circular(m.incoming ? 16 : 5),
                ),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(m.text,
                    style: const TextStyle(
                        fontSize: 12.3,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFE9EEF8))),
                const SizedBox(height: 5),
                Text('${m.time} · Entregado ✓✓',
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(.55))),
              ]),
            ),
          ),
        const SizedBox(height: 10),
        Row(children: [
          actionButton(context,
              label: 'Responder en silencio',
              icon: Icons.chat_bubble_rounded,
              bg: GekoColors.blue,
              fg: Colors.white,
              onTap: () {
            Navigator.pop(context);
            gekoSnack(context,
                'Respuesta enviada sin marcar la conversación como leída');
          }),
          actionButton(context,
              label: 'Marcar leído',
              icon: Icons.check_rounded,
              bg: Colors.transparent,
              fg: const Color(0xFFE9EEF8), onTap: () {
            Navigator.pop(context);
            gekoSnack(context, 'Conversación marcada como leída');
          }),
        ]),
      ]),
    ),
  );
}

/// Ficha de un contacto REAL del teléfono: llamadas, SMS, WhatsApp y
/// búsqueda en redes — todo con acciones reales del dispositivo.
Future<void> showDeviceContactSheet(BuildContext context, DeviceContact c) {
  final nets = ['google', 'facebook', 'x', 'instagram', 'telegram', 'tiktok', 'linkedin'];
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _sheet(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 72,
            height: 72,
            decoration:
                BoxDecoration(color: Color(c.colorValue), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(c.initials,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.w800)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text('${c.phones.length} teléfono${c.phones.length == 1 ? '' : 's'}'
                  '${c.emails.isNotEmpty ? ' · ${c.emails.length} email${c.emails.length == 1 ? '' : 's'}' : ''}',
                  style: const TextStyle(fontSize: 11.5, color: Color(0xFF6C7C95))),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          actionButton(context,
              label: 'Llamar',
              icon: Icons.phone_rounded,
              bg: const Color(0xFF1FA971),
              fg: Colors.white,
              onTap: () async {
            Navigator.pop(context);
            final ok = await DeviceServices.callNumber(c.firstPhone);
            if (!ok && context.mounted) {
              gekoSnack(context, 'No se pudo abrir el teléfono');
            }
          }),
          actionButton(context,
              label: 'SMS',
              icon: Icons.sms_rounded,
              bg: const Color(0xFF2F6BFF),
              fg: Colors.white,
              onTap: () async {
            Navigator.pop(context);
            await DeviceServices.sendSms(c.firstPhone);
          }),
          actionButton(context,
              label: 'WhatsApp',
              icon: Icons.chat_bubble_rounded,
              bg: const Color(0xFF25D366),
              fg: Colors.white,
              onTap: () async {
            Navigator.pop(context);
            final ok = await DeviceServices.openWhatsApp(c.firstPhone);
            if (!ok && context.mounted) {
              gekoSnack(context, 'WhatsApp no está instalado');
            }
          }),
        ]),
        const SizedBox(height: 8),
        for (final ph in c.phones.take(4))
          GestureDetector(
            onTap: () async {
              Navigator.pop(context);
              await DeviceServices.callNumber(ph);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFE4EAF3)))),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: const Color(0xFFE6F7F0),
                      borderRadius: BorderRadius.circular(11)),
                  child:
                      const Icon(Icons.phone_rounded, size: 15, color: Color(0xFF1FA971)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(ph,
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700)),
                ),
                const Icon(Icons.phone_forwarded_rounded,
                    size: 15, color: Color(0xFF6C7C95)),
              ]),
            ),
          ),
        for (final em in c.emails.take(2))
          GestureDetector(
            onTap: () => DeviceServices.sendEmail(em),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFE4EAF3)))),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: const Color(0xFFEAF1FF),
                      borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.mail_outline_rounded,
                      size: 15, color: Color(0xFF2F6BFF)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(em,
                      style: const TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700)),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 14),
        const Text('BUSCAR A ESTA PERSONA EN REDES',
            style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w800,
                letterSpacing: .7,
                color: Color(0xFF6C7C95))),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final net in nets)
            GestureDetector(
              onTap: () => DeviceServices.searchNetwork(net, c.name),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                    color: const Color(0xFFF6F8FC),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: const Color(0xFFE4EAF3))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  netIcon(net, 22),
                  const SizedBox(width: 7),
                  Text(netLabels[net] ?? net,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0E1B33))),
                ]),
              ),
            ),
        ]),
      ]),
    ),
  );
}

/// Pantalla de llamada a pantalla completa con redes sociales integradas.
void showCallOverlay(BuildContext context, Contact c, {required bool incoming}) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => CallScreen(contact: c, incoming: incoming),
  ));
}

class CallScreen extends StatefulWidget {
  final Contact contact;
  final bool incoming;
  const CallScreen({super.key, required this.contact, required this.incoming});

  @override
  State<CallScreen> createState() => _CallScreenState();
}

class _CallScreenState extends State<CallScreen> {
  bool muted = false, recording = false;

  @override
  Widget build(BuildContext context) {
    final c = widget.contact;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: GekoColors.heroGradient),
        padding: const EdgeInsets.fromLTRB(26, 66, 26, 42),
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(11),
                border: Border.all(color: Colors.white.withOpacity(.18))),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.shield_rounded, size: 12, color: Color(0xFFC6D4EE)),
              SizedBox(width: 6),
              Text('IDENTIFICADO POR GEKOCALL',
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .9,
                      color: Color(0xFFC6D4EE))),
            ]),
          ),
          const SizedBox(height: 24),
          avatar(c, 116),
          const SizedBox(height: 18),
          Text(c.name,
              style: const TextStyle(
                  fontSize: 27, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 7),
          Text('${c.num} · ${c.type}',
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFA9BDE2))),
          const SizedBox(height: 3),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.place_rounded, size: 11, color: Color(0xFFA9BDE2)),
            const SizedBox(width: 4),
            Text('${c.city} · ${c.carrier}',
                style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA9BDE2))),
          ]),
          const SizedBox(height: 13),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(c.spam > 50 ? Icons.warning_amber_rounded : Icons.shield_rounded,
                size: 12,
                color: c.spam > 50
                    ? const Color(0xFFFFB4B4)
                    : const Color(0xFF7FE3B6)),
            const SizedBox(width: 6),
            Text(
                c.spam > 50
                    ? '${c.reports} reportes de spam · riesgo ${c.spam}%'
                    : 'Seguro · 0 reportes de spam',
                style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: c.spam > 50
                        ? const Color(0xFFFFB4B4)
                        : const Color(0xFF7FE3B6))),
          ]),
          if (c.socials.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final s in c.socials.take(5)) ...[
                  GestureDetector(
                    onTap: () => gekoSnack(
                        context, '${netLabels[s.net]}: ${s.handle}'),
                    child: Container(
                      width: 42,
                      height: 42,
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                          color: netColors[s.net],
                          borderRadius: BorderRadius.circular(15)),
                      child: netIcon(s.net, 42),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Text('${c.socials.length} redes vinculadas · toca un icono',
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8FA5C9))),
          ],
          const SizedBox(height: 34),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _roundAction(
                icon: Icons.mic_rounded,
                active: muted,
                onTap: () => setState(() {
                      muted = !muted;
                      gekoSnack(context, muted ? 'Silenciado' : 'Micrófono activo');
                    })),
            _roundAction(
                icon: Icons.dialpad_rounded,
                onTap: () => gekoSnack(context, 'Teclado')),
            _roundAction(
                icon: Icons.fiber_manual_record_rounded,
                active: recording,
                onTap: () => setState(() {
                      recording = !recording;
                      gekoSnack(context,
                          recording ? 'Grabación iniciada' : 'Grabación guardada');
                    })),
            _roundAction(
                icon: Icons.videocam_rounded,
                onTap: () => gekoSnack(context, 'Vídeo activado')),
          ]),
          const Spacer(),
          if (widget.incoming)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bigButton(
                    icon: Icons.call_end_rounded,
                    color: GekoColors.red,
                    onTap: () => Navigator.pop(context)),
                _bigButton(
                    icon: Icons.call_rounded,
                    color: GekoColors.green,
                    onTap: () => Navigator.pop(context)),
              ],
            )
          else
            Center(
              child: _bigButton(
                  icon: Icons.call_end_rounded,
                  color: GekoColors.red,
                  onTap: () => Navigator.pop(context)),
            ),
          const SizedBox(height: 14),
          Center(
            child: Text(
                widget.incoming
                    ? 'Llamada entrante · identificada y evaluada en tiempo real'
                    : 'Llamando… grabación disponible con un toque',
                style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF8FA5C9))),
          ),
        ]),
      ),
    );
  }

  Widget _roundAction(
      {required IconData icon, required VoidCallback onTap, bool active = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 58,
        height: 58,
        margin: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
            color: active ? Colors.white : Colors.white.withOpacity(.12),
            shape: BoxShape.circle),
        child: Icon(icon, size: 20, color: active ? GekoColors.navy : Colors.white),
      ),
    );
  }

  Widget _bigButton(
      {required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: color.withOpacity(.4), blurRadius: 28, spreadRadius: 2),
            ]),
        child: Icon(icon, size: 26, color: Colors.white),
      ),
    );
  }
}

/// Teclado numérico con identificación en tiempo real.
void showDialer(BuildContext context) {
  Navigator.of(context, rootNavigator: true).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const DialerScreen(),
  ));
}

class DialerScreen extends StatefulWidget {
  const DialerScreen({super.key});
  @override
  State<DialerScreen> createState() => _DialerScreenState();
}

class _DialerScreenState extends State<DialerScreen> {
  String dial = '';

  Contact? get match {
    final digits = dial.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 2) return null;
    for (final c in DemoData.contacts) {
      if (c.num.replaceAll(RegExp(r'\D'), '').contains(digits)) return c;
    }
    return null;
  }

  Future<void> _call() async {
    final digits = dial.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) {
      gekoSnack(context, 'Escribe un número primero');
      return;
    }
    final c = match;
    Navigator.pop(context);
    if (c != null) {
      showCallOverlay(context, c, incoming: false);
    } else {
      final ok = await DeviceServices.callNumber(dial);
      if (!ok && context.mounted) {
        gekoSnack(context, 'No se pudo abrir el teléfono');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = match;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0A1F44), Color(0xFF0E2B57)])),
        padding: const EdgeInsets.fromLTRB(28, 52, 28, 32),
        child: Column(children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text('✕ Cerrar',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFA9BDE2)))),
              const Text('TECLADO',
                  style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              GestureDetector(
                  onTap: () => setState(() => dial = '+34612884210'),
                  child: const Text('Pegar',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFFA9BDE2)))),
            ],
          ),
          const SizedBox(height: 30),
          Text(dial.isEmpty ? '‎' : dial,
              style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Colors.white)),
          const SizedBox(height: 8),
          Text(
            dial.isEmpty
                ? 'Escribe un número para identificarlo'
                : m != null
                    ? '${m.name} · ${m.type} · ${m.city}'
                    : 'Número desconocido — GekoCall buscará su ficha antes de llamar',
            style: TextStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
                color: m != null
                    ? const Color(0xFF7FE3B6)
                    : dial.isEmpty
                        ? const Color(0xFF7FE3B6)
                        : const Color(0xFFFFB4B4)),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                for (final k in const [
                  ['1', ''], ['2', 'ABC'], ['3', 'DEF'],
                  ['4', 'GHI'], ['5', 'JKL'], ['6', 'MNO'],
                  ['7', 'PQRS'], ['8', 'TUV'], ['9', 'WXYZ'],
                  ['*', ''], ['0', '+'], ['#', ''],
                ])
                  GestureDetector(
                    onTap: () => setState(() => dial += k[0]),
                    child: Container(
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(.1),
                          borderRadius: BorderRadius.circular(20)),
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(k[0],
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white)),
                            if (k[1].isNotEmpty)
                              Text(k[1],
                                  style: TextStyle(
                                      fontSize: 8,
                                      letterSpacing: 2,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withOpacity(.6))),
                          ]),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _call,
                child: Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                      color: GekoColors.green,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: GekoColors.green.withOpacity(.4),
                            blurRadius: 28,
                            spreadRadius: 2),
                      ]),
                  child: const Icon(Icons.call_rounded, size: 27, color: Colors.white),
                ),
              ),
              const SizedBox(width: 22),
              GestureDetector(
                onTap: () => setState(
                    () => dial = dial.isEmpty ? '' : dial.substring(0, dial.length - 1)),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.1), shape: BoxShape.circle),
                  child: const Icon(Icons.backspace_outlined,
                      size: 19, color: Colors.white),
                ),
              ),
            ],
          ),
        ]),
      ),
    );
  }
}
