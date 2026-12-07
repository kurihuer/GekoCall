import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

/// Pantalla de modo incógnito (siempre en modo oscuro).
class IncognitoScreen extends StatefulWidget {
  final String? openApp;
  const IncognitoScreen({super.key, this.openApp});

  @override
  State<IncognitoScreen> createState() => _IncognitoScreenState();
}

class _IncognitoScreenState extends State<IncognitoScreen> {
  String? appKey;
  String threadFilter = 'all';
  bool ghost = true;
  final List<bool> privOn = [true, true, true, true, false, true, false, false];
  List<Map<String, dynamic>> captured = [];

  @override
  void initState() {
    super.initState();
    appKey = widget.openApp;
    _loadCaptured();
  }

  Future<void> _loadCaptured() async {
    final list = await DeviceServices.capturedNotifications();
    if (mounted) setState(() => captured = list);
  }

  @override
  Widget build(BuildContext context) {
    // La sección incógnito vive siempre en oscuro.
    return Theme(
      data: AppTheme.dark(),
      child: Builder(builder: (ctx) {
        return Column(children: [
          screenHeader(children: [
            Row(children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(appKey == null ? 'Modo Incógnito' : '${DemoData.apps[appKey]!.label} · multi-cuenta',
                    style: const TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
                const Text('Lee sin abrir · sin visto azul · sin “en línea”',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA9BDE2))),
              ]),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(
                    color: const Color(0x291FA971),
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: const Color(0x597FE3B6))),
                child: const Text('● FANTASMA',
                    style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: .8,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF7FE3B6))),
              ),
            ]),
          ]),
          Expanded(
            child: appKey == null ? _mainView(ctx) : _appSubmenu(ctx, appKey!),
          ),
        ]);
      }),
    );
  }

  /* ---------------- vista principal ---------------- */
  Widget _mainView(BuildContext ctx) {
    final p = Palette.of(ctx);
    final threads = DemoData.threads.where((t) {
      return threadFilter == 'all' || t.app == threadFilter;
    }).toList();

    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      // Hero modo fantasma.
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            gradient: GekoColors.heroGradient,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x550A1F44), blurRadius: 28, offset: Offset(0, 12)),
            ]),
        child: Column(children: [
          Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.12),
                  borderRadius: BorderRadius.circular(18)),
              child: const Icon(Icons.visibility_off_rounded,
                  size: 26, color: Colors.white),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Modo Fantasma',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
                SizedBox(height: 4),
                Text(
                    'Lee mensajes, escucha audios y mira fotos de WhatsApp, Telegram, Messenger e Instagram sin abrirlos. Nadie verá el visto azul.',
                    style: TextStyle(
                        fontSize: 11.3,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA9BDE2))),
              ]),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                setState(() => ghost = !ghost);
                gekoSnack(ctx,
                    ghost ? 'Modo Fantasma activado · nadie verá tu actividad' : 'Modo Fantasma desactivado');
              },
              child: _switch(ghost),
            ),
          ]),
          const SizedBox(height: 15),
          Row(children: [
            _stat('47', 'MENSAJES LEÍDOS EN SILENCIO'),
            _stat('12', 'AUDIOS ESCUCHADOS'),
            _stat('0', 'VISTOS ENVIADOS'),
          ]),
        ]),
      ),
      _realInbox(ctx),
      sectionTitle('PRIVACIDAD INSTANTÁNEA', color: const Color(0xFF8FA0BC)),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < const [
          'Ocultar “en línea”',
          'Ocultar “visto”',
          'Ocultar “escribiendo…”',
          'Anti-borrado: ver eliminados',
          'Audios sin reproducir',
          'Fotos sin abrir',
          'Bloquear capturas',
          'Notas privadas',
        ].length; i++)
          GestureDetector(
            onTap: () => setState(() => privOn[i] = !privOn[i]),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                  color: privOn[i] ? const Color(0xFF17233D) : p.card,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: p.line)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: privOn[i] ? const Color(0xFF7FE3B6) : p.muted),
                ),
                const SizedBox(width: 7),
                Text(
                    const [
                      'Ocultar “en línea”',
                      'Ocultar “visto”',
                      'Ocultar “escribiendo…”',
                      'Anti-borrado: ver eliminados',
                      'Audios sin reproducir',
                      'Fotos sin abrir',
                      'Bloquear capturas',
                      'Notas privadas',
                    ][i],
                    style: TextStyle(
                        fontSize: 11.3,
                        fontWeight: FontWeight.w700,
                        color: privOn[i] ? Colors.white : p.ink)),
              ]),
            ),
          ),
      ]),
      sectionTitle('ENTRAR POR APP · MULTI-CUENTA (MÁX. 4 CUENTAS)',
          color: const Color(0xFF8FA0BC)),
      for (final key in const ['whatsapp', 'telegram', 'messenger', 'instagram'])
        _appEntry(ctx, key),
      sectionTitle('BANDEJA INCÓGNITO UNIFICADA · ${DemoData.threads.length} CONVERSACIONES',
          color: const Color(0xFF8FA0BC)),
      SizedBox(
        height: 34,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in const [
            ['all', 'Todas'],
            ['whatsapp', 'WhatsApp'],
            ['telegram', 'Telegram'],
            ['messenger', 'Messenger'],
            ['instagram', 'Instagram'],
          ])
            GestureDetector(
              onTap: () => setState(() => threadFilter = f[0]),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: threadFilter == f[0] ? GekoColors.blue : p.card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.line)),
                child: Text(f[1],
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: threadFilter == f[0] ? Colors.white : p.muted)),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 11),
      for (final t in threads) _threadCard(ctx, t),
      if (threads.isEmpty)
        card(
          ctx,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
                child: Text('Sin conversaciones en esta app',
                    style: TextStyle(fontSize: 13, color: p.muted))),
          ),
        ),
      _infoNote(ctx, '¿Cómo funciona?',
          'GekoCall capta cada mensaje desde las notificaciones de tu móvil y lo guarda en tu bandeja privada. Textos, fotos, vídeos y audios sin abrir la conversación, incluso los mensajes borrados por el remitente. Requiere permiso de Acceso a notificaciones.'),
    ]);
  }

  /* ---------------- submenú por app con cuentas ---------------- */
  Widget _appSubmenu(BuildContext ctx, String app) {
    final p = Palette.of(ctx);
    final info = DemoData.apps[app]!;
    final accs = DemoData.accounts[app]!;
    final thsAll = DemoData.threadsOf(app);
    final totalUnread = thsAll.fold<int>(0, (s, t) => s + t.unread);

    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      Row(children: [
        GestureDetector(
          onTap: () => setState(() => appKey = null),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: p.line)),
            child: Icon(Icons.arrow_back_rounded, size: 16, color: p.ink),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${info.label} · multi-cuenta',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
            Text('Bandeja incógnito por cuenta · máximo 4 cuentas',
                style: TextStyle(fontSize: 11, color: p.muted)),
          ]),
        ),
      ]),
      const SizedBox(height: 13),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            gradient: GekoColors.heroGradient, borderRadius: BorderRadius.circular(22)),
        child: Column(children: [
          Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.12),
                  borderRadius: BorderRadius.circular(18)),
              child: Icon(glyph(info.icon), size: 24, color: Colors.white),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(info.label,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                const SizedBox(height: 4),
                const Text(
                    'Cada cuenta tiene su propia bandeja incógnito: lee todos los mensajes sin abrir la app ni mostrar el visto, en todas tus cuentas a la vez.',
                    style: TextStyle(
                        fontSize: 11.3,
                        height: 1.55,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA9BDE2))),
              ]),
            ),
            const SizedBox(width: 8),
            GestureDetector(
                onTap: () => setState(() => ghost = !ghost), child: _switch(ghost)),
          ]),
          const SizedBox(height: 15),
          Row(children: [
            _stat('${accs.length}/4', 'CUENTAS CONECTADAS'),
            _stat('${thsAll.length}', 'CONVERSACIONES'),
            _stat('$totalUnread', 'MENSAJES SIN LEER'),
          ]),
        ]),
      ),
      sectionTitle('CUENTAS CONECTADAS · ${accs.length} DE 4',
          color: const Color(0xFF8FA0BC)),
      for (final acc in accs) _accountCard(ctx, app, acc),
      if (accs.length < 4)
        GestureDetector(
          onTap: () => gekoSnack(ctx,
              'Escanea el QR o inicia sesión para añadir otra cuenta (máximo 4 por app)'),
          child: Container(
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                border: Border.all(color: p.line, style: BorderStyle.solid, width: 2),
                borderRadius: BorderRadius.circular(18)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.add_rounded, size: 15, color: p.muted),
              const SizedBox(width: 7),
              Text('Añadir otra cuenta de ${info.label} · ${accs.length}/4 usadas',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w800, color: p.muted)),
            ]),
          ),
        )
      else
        Container(
          height: 56,
          alignment: Alignment.center,
          decoration: BoxDecoration(
              border: Border.all(color: p.line), borderRadius: BorderRadius.circular(18)),
          child: Text('✓ 4 de 4 cuentas conectadas — límite alcanzado',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: p.muted)),
        ),
      const SizedBox(height: 13),
      _infoNote(ctx, 'Multi-cuenta de verdad',
          'Conecta hasta 4 cuentas de ${info.label} (personal, trabajo, negocio, estudios…). Cada cuenta mantiene su propia bandeja incógnito, sus estadísticas y sus ajustes de privacidad. Cambia entre ellas sin salir de GekoCall ni instalar apps duplicadas.'),
    ]);
  }

  Widget _accountCard(BuildContext ctx, String app, Account acc) {
    final p = Palette.of(ctx);
    final info = DemoData.apps[app]!;
    final ths = DemoData.threads.where((t) => t.app == app && t.acc == acc.id).toList();
    final un = ths.fold<int>(0, (s, t) => s + t.unread);
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 8),
      decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line)),
      child: Column(children: [
        Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: info.color.withOpacity(.92), borderRadius: BorderRadius.circular(13)),
            child: Icon(glyph(info.icon), size: 17, color: Colors.white),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Cuenta ${acc.name}',
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
              Text('${acc.num} · $un sin leer',
                  style: TextStyle(fontSize: 11, color: p.muted)),
            ]),
          ),
          GestureDetector(
            onTap: () => gekoSnack(
                ctx, 'Cuenta “${acc.name}”: renombrar, silenciar notificaciones o desconectar'),
            child: pill('Gestionar', const Color(0xFFEDF1F7), p.muted),
          ),
          const SizedBox(width: 8),
          _switch(true, small: true),
        ]),
        if (ths.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.line, style: BorderStyle.solid))),
            child: Column(children: [
              for (final t in ths)
                GestureDetector(
                  onTap: () => showPeekSheet(ctx, t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: p.line))),
                    child: Row(children: [
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                            color: info.color.withOpacity(.14),
                            borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.chat_bubble_rounded,
                            size: 14, color: info.color),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.name,
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                          Text(t.prev,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 10.5, color: p.muted)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                        Text(t.time, style: TextStyle(fontSize: 10.5, color: p.muted)),
                        if (t.unread > 0)
                          Container(
                            margin: const EdgeInsets.only(top: 5),
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                                color: GekoColors.blue, borderRadius: BorderRadius.circular(10)),
                            child: Text('${t.unread}',
                                style: const TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white)),
                          ),
                      ]),
                    ]),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }

  /* ---------------- incógnito real: notificaciones capturadas ---------------- */
  Widget _realInbox(BuildContext ctx) {
    final p = Palette.of(ctx);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      sectionTitle('MENSAJES CAPTURADOS · REAL (${captured.length})',
          color: const Color(0xFF8FA0BC)),
      card(
        ctx,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.notifications_active_rounded,
                size: 15, color: Color(0xFF7FE3B6)),
            const SizedBox(width: 8),
            Expanded(
              child: Text('Tu bandeja incógnito real',
                  style: TextStyle(
                      fontSize: 12.5, fontWeight: FontWeight.w800, color: p.ink)),
            ),
            GestureDetector(
              onTap: _loadCaptured,
              child: Icon(Icons.refresh_rounded, size: 15, color: p.muted),
            ),
          ]),
          const SizedBox(height: 8),
          if (captured.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                  'Todavía no hay mensajes capturados. Activa el acceso a notificaciones y los mensajes de WhatsApp, Telegram, Messenger e Instagram aparecerán aquí sin abrir las apps: nadie verá el “visto”, ni “en línea”, ni “escribiendo”.',
                  style: TextStyle(fontSize: 11.2, height: 1.65, color: p.muted)),
            )
          else
            for (final item in captured.take(8))
              Container(
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: p.line))),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        pill('${item['app']}', const Color(0xFF132B21),
                            const Color(0xFF7FE3B6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('${item['title']}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11.8,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                        ),
                      ]),
                      const SizedBox(height: 4),
                      Text('${item['text']}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              TextStyle(fontSize: 11.2, height: 1.5, color: p.muted)),
                    ]),
              ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              await DeviceServices.openNotificationSettings();
              _loadCaptured();
            },
            child: Container(
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: GekoColors.blue, borderRadius: BorderRadius.circular(13)),
              child: const Text('Activar acceso a notificaciones (incógnito real)',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
            ),
          ),
        ]),
      ),
    ]);
  }

  /* ---------------- piezas comunes ---------------- */
  Widget _threadCard(BuildContext ctx, ChatThread t) {
    final p = Palette.of(ctx);
    final info = DemoData.apps[t.app]!;
    return GestureDetector(
      onTap: () => showPeekSheet(ctx, t),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 38,
              height: 38,
              decoration:
                  BoxDecoration(color: info.color, borderRadius: BorderRadius.circular(13)),
              child: Icon(glyph(info.icon), size: 17, color: Colors.white),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.name,
                    style: TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
                Text('${info.label} · cuenta ${DemoData.accountName(t.acc)} · ${t.time}',
                    style: TextStyle(fontSize: 11, color: p.muted)),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                  color: GekoColors.blue, borderRadius: BorderRadius.circular(11)),
              child: Text('${t.unread}',
                  style: const TextStyle(
                      fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ]),
          const SizedBox(height: 8),
          Text(t.prev,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11.8, height: 1.5, color: p.muted)),
          const SizedBox(height: 9),
          Row(children: [
            pill('LEÍDO EN INCÓGNITO', p.greenSoft, GekoColors.green),
            const SizedBox(width: 8),
            Icon(Icons.check_rounded, size: 11, color: p.muted),
            const SizedBox(width: 4),
            Expanded(
              child: Text('Entregado ✓✓ — no leído en la app',
                  style: TextStyle(fontSize: 9.8, fontWeight: FontWeight.w700, color: p.muted)),
            ),
          ]),
        ]),
      ),
    );
  }

  Widget _infoNote(BuildContext ctx, String title, String text) {
    final isDark = Theme.of(ctx).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: const Color(0xFF182744),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF22304C))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.lock_outline_rounded, size: 14, color: Color(0xFF6FA0FF)),
          const SizedBox(width: 7),
          Text(title,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF6FA0FF))),
        ]),
        const SizedBox(height: 7),
        Text(text,
            style: const TextStyle(
                fontSize: 11.2,
                height: 1.65,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA9BDE2))),
      ]),
    );
  }

  Widget _switch(bool on, {bool small = false}) {
    final size = small ? 44.0 : 52.0;
    final knob = small ? 20.0 : 24.0;
    return Container(
      width: size,
      height: small ? 26 : 30,
      decoration: BoxDecoration(
          color: on ? GekoColors.green : const Color(0xFF3A4C6B),
          borderRadius: BorderRadius.circular(20)),
      child: Align(
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: knob,
          height: knob,
          margin: const EdgeInsets.all(3),
          decoration: const BoxDecoration(
              color: Colors.white, shape: BoxShape.circle),
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(.1),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.white.withOpacity(.12))),
        child: Column(children: [
          Text(value,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 8.6,
                  letterSpacing: .3,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFA9BDE2))),
        ]),
      ),
    );
  }

  Widget _appEntry(BuildContext ctx, String key) {
    final p = Palette.of(ctx);
    final info = DemoData.apps[key]!;
    final accs = DemoData.accounts[key]!;
    final un = DemoData.threadsOf(key).fold<int>(0, (s, t) => s + t.unread);
    return GestureDetector(
      onTap: () => setState(() => appKey = key),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: p.line)),
        child: Row(children: [
          Container(
            width: 38,
            height: 38,
            decoration:
                BoxDecoration(color: info.color, borderRadius: BorderRadius.circular(13)),
            child: Icon(glyph(info.icon), size: 17, color: Colors.white),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(info.label,
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
              Text('${accs.length} de 4 cuentas · $un mensajes sin leer',
                  style: TextStyle(fontSize: 11, color: p.muted)),
            ]),
          ),
          pill('${accs.length}/4',
              accs.length >= 4 ? p.goldSoft : p.blueSoft,
              accs.length >= 4 ? const Color(0xFFD8B26A) : GekoColors.blue),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 18, color: p.muted),
        ]),
      ),
    );
  }
}
