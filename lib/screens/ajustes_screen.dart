import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../services/device_services.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AjustesScreen extends StatefulWidget {
  final ValueChanged<String> onOpenApp;
  const AjustesScreen({super.key, required this.onOpenApp});

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen> {
  final Map<String, bool> toggles = {
    'identificar': true,
    'bloqueo': true,
    'grabacion': false,
    'alerta': true,
    'fb': true, 'x': true, 'ig': true, 'tg': true,
    'tt': false, 'li': true, 'wa': true, 'sc': false,
    'actualizar': true,
    'multicuenta': true,
    'cambio': true,
    'incognito': true,
    'ocultar': false,
    'capturas': false,
  };

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(children: [
      screenHeader(children: const [
        Text('Ajustes',
            style: TextStyle(
                fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
        SizedBox(height: 2),
        Text('GekoCall Premium · última sincronía: hoy 09:12',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA9BDE2))),
      ]),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
          // Perfil.
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
                gradient: GekoColors.heroGradient,
                borderRadius: BorderRadius.circular(22),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x550A1F44), blurRadius: 28, offset: Offset(0, 12)),
                ]),
            child: Row(children: [
              Container(
                width: 54,
                height: 54,
                decoration: const BoxDecoration(
                    color: GekoColors.blue, shape: BoxShape.circle),
                child: const Center(
                    child: Text('AM',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white))),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Álex Martín',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                  const Text('+34 600 123 456 · Madrid, España',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA9BDE2))),
                  const SizedBox(height: 7),
                  Row(children: [
                    pill('GEKOCALL PREMIUM', const Color(0xFFFBF3E2), const Color(0xFF8A6A22)),
                    const SizedBox(width: 6),
                    pill('1.248 CONTACTOS', Colors.white.withOpacity(.14), Colors.white),
                  ]),
                ]),
              ),
            ]),
          ),

          sectionTitle('ID DE LLAMADAS Y PROTECCIÓN'),
          _card(Column(children: [
            _row(context, icon: Icons.shield_rounded, bg: p.greenSoft, fg: GekoColors.green,
                title: 'Identificar llamadas desconocidas',
                sub: 'Nombre, foto, ubicación y redes en pantalla',
                trailing: _sw('identificar')),
            _row(context, icon: Icons.block_rounded, bg: p.redSoft, fg: GekoColors.red,
                title: 'Bloqueo inteligente de spam',
                sub: 'Estafas, publicidad y robocalls bloqueados al instante',
                trailing: _sw('bloqueo')),
            _row(context, icon: Icons.description_rounded, bg: p.blueSoft, fg: GekoColors.blue,
                title: 'Grabación de llamadas',
                sub: 'Guarda llamadas importantes con un toque',
                trailing: _sw('grabacion')),
            _row(context, icon: Icons.warning_amber_rounded, bg: p.goldSoft,
                fg: const Color(0xFF8A6A22),
                title: 'Alerta de riesgo en tiempo real',
                sub: 'Aviso si el número tiene reportes recientes',
                trailing: _sw('alerta'), last: true),
          ])),

          sectionTitle('REDES SOCIALES CONECTADAS'),
          _card(Column(children: [
            _netRow(context, 'facebook', 'Conectado', 'fb'),
            _netRow(context, 'x', 'Conectado', 'x'),
            _netRow(context, 'instagram', 'Conectado', 'ig'),
            _netRow(context, 'telegram', 'Conectado', 'tg'),
            _netRow(context, 'tiktok', 'Conectar', 'tt'),
            _netRow(context, 'linkedin', 'Conectado', 'li'),
            _netRow(context, 'whatsapp', 'Conectado', 'wa'),
            _netRow(context, 'snapchat', 'Conectar', 'sc', last: true),
          ])),

          sectionTitle('CONTACTOS'),
          _card(Column(children: [
            _row(context, icon: Icons.refresh_rounded, bg: p.blueSoft, fg: GekoColors.blue,
                title: 'Actualizar contactos existentes',
                sub: 'Con todo lo que encuentre: fotos, redes, emails y empresas',
                trailing: _sw('actualizar')),
            _row(context, icon: Icons.layers_rounded, bg: p.blueSoft, fg: GekoColors.blue,
                title: 'Fusionar 4 duplicados',
                sub: 'Únelos sin perder ningún dato',
                trailing: _pillBtn(context, 'Fusionar', () =>
                    gekoSnack(context, '4 duplicados fusionados · 0 datos perdidos'))),
            _row(context, icon: Icons.schedule_rounded, bg: const Color(0xFFEDF1F7), fg: p.muted,
                title: 'Última sincronización',
                sub: 'Hoy 09:12 · 24 contactos enriquecidos',
                trailing: _pillBtn(context, 'Ahora', () {
                  gekoSnack(context, '↻ Sincronizando 1.248 contactos…');
                  Future.delayed(const Duration(milliseconds: 1400), () {
                    if (mounted) {
                      gekoSnack(context, '✓ 24 contactos actualizados con fotos y redes');
                    }
                  });
                }), last: true),
          ])),

          sectionTitle('FUNCIONES REALES DEL SISTEMA'),
          _card(Column(children: [
            _row(context, icon: Icons.phone_in_talk_rounded, bg: p.greenSoft, fg: GekoColors.green,
                title: 'Identificador de llamadas',
                sub: 'Activa GekoCall como app de identificación y bloqueo de Android',
                trailing: _pillBtn(context, 'Activar', () async {
                  final ok = await DeviceServices.openCallScreeningSettings();
                  if (!ok && mounted) gekoSnack(context, 'No se pudo abrir la configuración');
                })),
            _row(context, icon: Icons.visibility_off_rounded, bg: p.blueSoft, fg: GekoColors.blue,
                title: 'Incógnito real (notificaciones)',
                sub: 'Lee mensajes de WhatsApp y Telegram sin abrir las apps',
                trailing: _pillBtn(context, 'Activar', () async {
                  final ok = await DeviceServices.openNotificationSettings();
                  if (!ok && mounted) gekoSnack(context, 'No se pudo abrir la configuración');
                }), last: true),
          ])),
          sectionTitle('MULTI-CUENTA · MODO INCÓGNITO'),
          _card(Column(children: [
            _accRow(context, 'whatsapp'),
            _accRow(context, 'telegram'),
            _accRow(context, 'messenger'),
            _accRow(context, 'instagram'),
            _row(context, icon: Icons.visibility_off_rounded, bg: p.greenSoft, fg: GekoColors.green,
                title: 'Hasta 4 cuentas por app',
                sub: 'Cada cuenta con su bandeja privada, sus estadísticas y sus ajustes',
                trailing: _sw('multicuenta')),
            _row(context, icon: Icons.people_alt_rounded, bg: p.blueSoft, fg: GekoColors.blue,
                title: 'Cambiar de cuenta rápido',
                sub: 'Conmuta entre cuentas sin salir de GekoCall ni abrir las apps',
                trailing: _sw('cambio'), last: true),
          ])),

          sectionTitle('PRIVACIDAD'),
          _card(Column(children: [
            _row(context, icon: Icons.visibility_off_rounded, bg: p.greenSoft, fg: GekoColors.green,
                title: 'Modo incógnito por defecto',
                sub: 'Los mensajes se leen sin abrir las apps',
                trailing: _sw('incognito')),
            _row(context, icon: Icons.remove_red_eye_rounded, bg: const Color(0xFFEDF1F7),
                fg: p.muted,
                title: 'Ocultar mi número en búsquedas',
                sub: 'Que nadie encuentre tu ficha pública',
                trailing: _sw('ocultar')),
            _row(context, icon: Icons.lock_outline_rounded, bg: const Color(0xFFEDF1F7),
                fg: p.muted,
                title: 'Bloquear capturas de pantalla',
                sub: 'Protege conversaciones y fichas',
                trailing: _sw('capturas'), last: true),
          ])),

          sectionTitle('APARIENCIA'),
          ValueListenableBuilder<bool>(
            valueListenable: darkMode,
            builder: (context, isDark, _) => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final th in const [
                ['Azul Marino', false],
                ['Negro Ónix', true],
                ['Blanco Nieve', false],
                ['Verde Bosque', false],
              ])
                GestureDetector(
                  onTap: () {
                    final name = th[0] as String;
                    final isDarkTheme = th[1] as bool;
                    if (name != 'Azul Marino' && name != 'Negro Ónix') {
                      gekoSnack(context, 'El tema “$name” llega en la próxima versión');
                      return;
                    }
                    darkMode.value = isDarkTheme;
                    gekoSnack(context, 'Tema “$name” aplicado');
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                    decoration: BoxDecoration(
                        color: isDark == (th[1] as bool) &&
                                (th[0] == 'Azul Marino' || th[0] == 'Negro Ónix')
                            ? GekoColors.blue
                            : p.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.line)),
                    child: Text(th[0] as String,
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark == (th[1] as bool) &&
                                    (th[0] == 'Azul Marino' || th[0] == 'Negro Ónix')
                                ? Colors.white
                                : p.muted)),
                  ),
                ),
            ]),
          ),

          sectionTitle('ACERCA DE GEKOCALL'),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.goldSoft, p.card]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFEBD9AE))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.auto_awesome_rounded, size: 15, color: Color(0xFF8A6A22)),
                const SizedBox(width: 8),
                Text('Lo mejor de cada app, en una sola',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
              ]),
              const SizedBox(height: 12),
              for (final f in const [
                ['remove_red_eye_rounded', 'Eyecon', 'Vista de llamada visual: fotos y perfiles de redes en cada llamada.'],
                ['shield_rounded', 'Truecaller', 'Base antispam mundial, bloqueo inteligente y verificación.'],
                ['phone_rounded', 'CallApp', 'Grabación de llamadas, fichas sociales y estilo azul marino.'],
                ['refresh_rounded', 'Sync.ME', 'Contactos siempre al día: fotos, números y datos fusionados.'],
                ['visibility_off_rounded', 'Peachy Calls', 'Modo incógnito: lee WhatsApp y Telegram sin abrirlos ni mostrar visto.'],
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(_iconByName(f[0]), size: 18, color: GekoColors.blue),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(f[1],
                            style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                                color: p.ink)),
                        Text(f[2],
                            style: TextStyle(
                                fontSize: 10.8, height: 1.5, color: p.muted)),
                      ]),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text('GekoCall v1.0 · App Flutter · Edición Azul Marino',
                style: TextStyle(fontSize: 11, color: p.muted)),
          ),
        ]),
      ),
    ]);
  }

  IconData _iconByName(String name) {
    switch (name) {
      case 'remove_red_eye_rounded':
        return Icons.remove_red_eye_rounded;
      case 'shield_rounded':
        return Icons.shield_rounded;
      case 'phone_rounded':
        return Icons.phone_rounded;
      case 'refresh_rounded':
        return Icons.refresh_rounded;
      default:
        return Icons.visibility_off_rounded;
    }
  }

  Widget _card(Widget child) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
      decoration: BoxDecoration(
          color: p.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: p.line)),
      child: child,
    );
  }

  Widget _row(BuildContext ctx,
      {required IconData icon,
      required Color bg,
      required Color fg,
      required String title,
      required String sub,
      required Widget trailing,
      bool last = false}) {
    final p = Palette.of(ctx);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13.5),
      decoration:
          BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 17, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
            Text(sub, style: TextStyle(fontSize: 11, height: 1.45, color: p.muted)),
          ]),
        ),
        trailing,
      ]),
    );
  }

  Widget _netRow(BuildContext ctx, String net, String status, String key,
      {bool last = false}) {
    final p = Palette.of(ctx);
    final connected = status == 'Conectado';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13.5),
      decoration:
          BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        netIcon(net, 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(netLabels[net] ?? net,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
            Text('Sincroniza fotos, perfiles y actividad',
                style: TextStyle(fontSize: 11, color: p.muted)),
          ]),
        ),
        pill(status.toUpperCase(), connected ? p.greenSoft : const Color(0xFFEDF1F7),
            connected ? GekoColors.green : p.muted),
        const SizedBox(width: 8),
        _sw(key),
      ]),
    );
  }

  Widget _accRow(BuildContext ctx, String app) {
    final p = Palette.of(ctx);
    final info = DemoData.apps[app]!;
    final accs = DemoData.accounts[app]!;
    final un = DemoData.threadsOf(app).fold<int>(0, (s, t) => s + t.unread);
    return GestureDetector(
      onTap: () => widget.onOpenApp(app),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 13.5),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
        child: Row(children: [
          Container(
            width: 36,
            height: 36,
            decoration:
                BoxDecoration(color: info.color, borderRadius: BorderRadius.circular(12)),
            child: Icon(glyph(info.icon), size: 16, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(info.label,
                  style: TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
              Text('${accs.length} de 4 cuentas · $un mensajes sin leer en modo incógnito',
                  style: TextStyle(fontSize: 11, color: p.muted)),
            ]),
          ),
          pill('${accs.length}/4', accs.length >= 4 ? p.goldSoft : p.blueSoft,
              accs.length >= 4 ? const Color(0xFFD8B26A) : GekoColors.blue),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, size: 16, color: p.muted),
        ]),
      ),
    );
  }

  Widget _sw(String key) {
    return SizedBox(
      width: 44,
      child: Switch(
        value: toggles[key] ?? true,
        activeColor: GekoColors.green,
        onChanged: (v) => setState(() => toggles[key] = v),
      ),
    );
  }

  Widget _pillBtn(BuildContext ctx, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: GekoColors.navy, borderRadius: BorderRadius.circular(11)),
        child: Text(label,
            style: const TextStyle(
                fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white)),
      ),
    );
  }
}
