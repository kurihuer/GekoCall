import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Modo incógnito REAL (siempre en modo oscuro):
/// bandeja de mensajes capturados por notificación, sin abrir las apps.
class IncognitoScreen extends StatefulWidget {
  final String? openApp;
  final bool active;
  const IncognitoScreen({super.key, this.openApp, this.active = false});

  @override
  State<IncognitoScreen> createState() => _IncognitoScreenState();
}

class _IncognitoScreenState extends State<IncognitoScreen>
    with WidgetsBindingObserver {
  bool ghost = true;
  bool hasAccess = false;
  List<Map<String, dynamic>> captured = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant IncognitoScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _refresh();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active) _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;
    final access = await DeviceServices.hasNotificationAccess();
    final enabled =
        await DeviceServices.getBoolSetting('incognito', defaultValue: true);
    final list = await DeviceServices.capturedNotifications();
    if (!mounted) return;
    setState(() {
      hasAccess = access;
      ghost = enabled;
      captured = list;
      loading = false;
    });
  }

  Future<void> _toggleGhost() async {
    final next = !ghost;
    setState(() => ghost = next);
    await DeviceServices.setBoolSetting('incognito', next);
    if (!mounted) return;
    gekoSnack(
        context,
        next
            ? 'Modo Fantasma activado: se guardarán los mensajes nuevos'
            : 'Modo Fantasma en pausa: no se guardarán mensajes nuevos');
  }

  Future<void> _clearAll() async {
    await DeviceServices.clearCapturedNotifications();
    if (!mounted) return;
    setState(() => captured = []);
    gekoSnack(context, 'Bandeja incógnito vaciada');
  }

  Future<void> _removeOne(String id) async {
    await DeviceServices.removeCapturedNotification(id);
    if (!mounted) return;
    setState(() {
      captured = captured.where((e) => '${e['id']}' != id).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    // La sección incógnito vive siempre en oscuro.
    return Theme(
      data: AppTheme.dark(),
      child: Builder(builder: (ctx) {
        final p = Palette.of(ctx);
        return Column(children: [
          screenHeader(children: [
            Row(children: [
              const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Modo Incógnito',
                        style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    Text('Lee sin abrir las apps · sin “visto” · sin “en línea”',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFA9BDE2))),
                  ]),
              const Spacer(),
              _statusPill(),
            ]),
          ]),
          Expanded(
            child: ListView(
                padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
                children: [
                  // Hero modo fantasma.
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        gradient: GekoColors.heroGradient,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x550A1F44),
                              blurRadius: 28,
                              offset: Offset(0, 12)),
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
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Modo Fantasma',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white)),
                                SizedBox(height: 4),
                                Text(
                                    'GekoCall captura los mensajes de WhatsApp, Telegram, Messenger, Instagram y Signal desde las notificaciones y los guarda aquí. Tú los lees sin abrir las apps: nadie verá el visto azul.',
                                    style: TextStyle(
                                        fontSize: 11.3,
                                        height: 1.55,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFA9BDE2))),
                              ]),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: _toggleGhost,
                          child: _switch(ghost),
                        ),
                      ]),
                      const SizedBox(height: 15),
                      Row(children: [
                        _stat('${captured.length}', 'MENSAJES CAPTURADOS'),
                        _stat('${_appsSeen()}', 'APPS CON MENSAJES'),
                        _stat('0', 'VISTOS ENVIADOS'),
                      ]),
                    ]),
                  ),

                  // Bandeja REAL.
                  sectionTitle('TU BANDEJA INCÓGNITO · REAL',
                      color: const Color(0xFF8FA0BC)),
                  card(
                    ctx,
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        const Icon(Icons.notifications_active_rounded,
                            size: 15, color: Color(0xFF7FE3B6)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Mensajes capturados sin abrir las apps',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                        ),
                        if (captured.isNotEmpty)
                          GestureDetector(
                            onTap: _clearAll,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: Text('Vaciar',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: p.muted)),
                            ),
                          ),
                        GestureDetector(
                          onTap: _refresh,
                          child:
                              Icon(Icons.refresh_rounded, size: 16, color: p.muted),
                        ),
                      ]),
                      const SizedBox(height: 8),
                      if (loading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFF7FE3B6),
                                  strokeWidth: 2)),
                        )
                      else if (!hasAccess)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Text(
                              'Falta activar el acceso a notificaciones. Pulsa el botón de abajo, activa “GekoCall Incógnito” en la lista y vuelve aquí.',
                              style: TextStyle(
                                  fontSize: 11.2, height: 1.65, color: p.muted)),
                        )
                      else if (captured.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Text(
                              'Todavía no hay mensajes capturados. A partir de ahora, cada mensaje que te llegue aparecerá aquí — leído por ti, sin que nadie lo sepa.',
                              style: TextStyle(
                                  fontSize: 11.2, height: 1.65, color: p.muted)),
                        )
                      else
                        for (final item in captured)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 9),
                            decoration: BoxDecoration(
                                border: Border(
                                    bottom: BorderSide(color: p.line))),
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(children: [
                                            pill('${item['app']}',
                                                const Color(0xFF132B21),
                                                const Color(0xFF7FE3B6)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text('${item['title']}',
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                      fontSize: 11.8,
                                                      fontWeight: FontWeight.w800,
                                                      color: p.ink)),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                                _fmtWhen(
                                                    (item['time'] as num?)
                                                        ?.toInt()),
                                                style: TextStyle(
                                                    fontSize: 9.8,
                                                    color: p.muted)),
                                          ]),
                                          const SizedBox(height: 4),
                                          Text('${item['text']}',
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                  fontSize: 11.2,
                                                  height: 1.5,
                                                  color: p.muted)),
                                        ]),
                                  ),
                                  GestureDetector(
                                    onTap: () => _removeOne('${item['id']}'),
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          left: 8, top: 2),
                                      child: Icon(Icons.close_rounded,
                                          size: 15, color: p.muted),
                                    ),
                                  ),
                                ]),
                          ),
                      if (!ghost)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                              'Modo Fantasma en pausa: los mensajes nuevos no se guardarán hasta que lo actives.',
                              style: TextStyle(
                                  fontSize: 10.8, color: p.muted)),
                        ),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: () async {
                          await DeviceServices.openNotificationSettings();
                        },
                        child: Container(
                          height: 42,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: hasAccess
                                  ? const Color(0xFF132B21)
                                  : GekoColors.blue,
                              borderRadius: BorderRadius.circular(13),
                              border: hasAccess
                                  ? Border.all(color: const Color(0xFF2B5A45))
                                  : null),
                          child: Text(
                              hasAccess
                                  ? '✓ Acceso a notificaciones activo (gestionar)'
                                  : 'Activar acceso a notificaciones',
                              style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: hasAccess
                                      ? const Color(0xFF7FE3B6)
                                      : Colors.white)),
                        ),
                      ),
                    ]),
                  ),

                  // Cómo funciona.
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        color: const Color(0xFF182744),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF22304C))),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(children: [
                            Icon(Icons.lock_outline_rounded,
                                size: 14, color: Color(0xFF6FA0FF)),
                            SizedBox(width: 7),
                            Text('¿Cómo funciona?',
                                style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF6FA0FF))),
                          ]),
                          const SizedBox(height: 7),
                          Text(
                              '• Cada mensaje llega primero como notificación del sistema.\n'
                              '• GekoCall lo captura y lo guarda en tu bandeja privada.\n'
                              '• Tú lo lees aquí: la app original sigue intacta.\n'
                              '• Ni “visto”, ni “en línea”, ni “escribiendo”.\n'
                              '• Incluso puedes leer mensajes que luego borren.',
                              style: TextStyle(
                                  fontSize: 11.2,
                                  height: 1.75,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFA9BDE2))),
                        ]),
                  ),
                ]),
          ),
        ]);
      }),
    );
  }

  Widget _statusPill() {
    final active = hasAccess && ghost;
    final label = !hasAccess
        ? '● SIN ACCESO'
        : (ghost ? '● FANTASMA' : '● EN PAUSA');
    final bg = active ? const Color(0x291FA971) : const Color(0x29D8B26A);
    final border = active ? const Color(0x597FE3B6) : const Color(0x59D8B26A);
    final fg = active ? const Color(0xFF7FE3B6) : const Color(0xFFE7C988);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: border)),
      child: Text(label,
          style: TextStyle(
              fontSize: 10.5,
              letterSpacing: .8,
              fontWeight: FontWeight.w800,
              color: fg)),
    );
  }

  int _appsSeen() {
    final apps = captured
        .map((e) => '${e['app']}')
        .where((a) => a.isNotEmpty)
        .toSet();
    return apps.length;
  }

  String _fmtWhen(int? ms) {
    if (ms == null || ms <= 0) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    if (day == today) return 'Hoy $hh:$mm';
    if (day == today.subtract(const Duration(days: 1))) return 'Ayer $hh:$mm';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} $hh:$mm';
  }

  Widget _switch(bool on) {
    return Container(
      width: 52,
      height: 30,
      decoration: BoxDecoration(
          color: on ? GekoColors.green : const Color(0xFF3A4C6B),
          borderRadius: BorderRadius.circular(20)),
      child: Align(
        alignment: on ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.all(3),
          decoration:
              const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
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
}
