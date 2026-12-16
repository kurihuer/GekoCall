import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Ajustes reales: permisos del sistema, funciones nativas y apariencia.
class AjustesScreen extends StatefulWidget {
  final ValueChanged<String> onOpenApp;
  final bool active;
  const AjustesScreen({
    super.key,
    required this.onOpenApp,
    this.active = false,
  });

  @override
  State<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends State<AjustesScreen>
    with WidgetsBindingObserver {
  List<String> blocked = [];
  bool _reloading = false;

  final Map<String, bool> status = {
    'contacts': false,
    'calllog': false,
    'screening': false,
    'notifications': false,
  };

  final Map<String, bool> toggles = {
    'bloqueo': true,
    'alerta': true,
    'incognito': true,
    'capturas': false,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reload();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AjustesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _reload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active) _reload();
  }

  Future<void> _reload() async {
    if (_reloading) return;
    _reloading = true;
    try {
      final blockedList = await DeviceServices.blockedNumbers();
      final contactsOk = await DeviceServices.hasContactsPermission();
      final callLogOk = await DeviceServices.hasCallLogPermission();
      final screeningOk = await DeviceServices.hasCallScreeningRole();
      final notificationsOk = await DeviceServices.hasNotificationAccess();
      final bloqueo =
          await DeviceServices.getBoolSetting('bloqueo', defaultValue: true);
      final alerta =
          await DeviceServices.getBoolSetting('alerta', defaultValue: true);
      final incognito = await DeviceServices.getBoolSetting('incognito',
          defaultValue: true);
      final capturas = await DeviceServices.getBoolSetting('capturas');
      if (!mounted) return;
      setState(() {
        blocked = blockedList;
        status['contacts'] = contactsOk;
        status['calllog'] = callLogOk;
        status['screening'] = screeningOk;
        status['notifications'] = notificationsOk;
        toggles['bloqueo'] = bloqueo;
        toggles['alerta'] = alerta;
        toggles['incognito'] = incognito;
        toggles['capturas'] = capturas;
      });
    } finally {
      _reloading = false;
    }
  }

  Future<void> _askBlockNumber(BuildContext context) async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Bloquear número',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.phone,
          autofocus: true,
          decoration: const InputDecoration(hintText: '+52 55 0000 0000'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              final n = controller.text.trim();
              Navigator.pop(ctx);
              if (n.isEmpty) return;
              final ok = await DeviceServices.blockNumber(n);
              await _reload();
              if (!mounted) return;
              if (!ok) {
                gekoSnack(context, 'Escribe un número válido');
              } else if (!status['screening']!) {
                gekoSnack(context,
                    'Número bloqueado. Activa el Identificador de llamadas para rechazar sus llamadas.');
              } else {
                gekoSnack(context, 'Número bloqueado');
              }
            },
            child: const Text('Bloquear'),
          ),
        ],
      ),
    );
  }

  Future<void> _unblock(String number) async {
    await DeviceServices.unblockNumber(number);
    await _reload();
    if (mounted) gekoSnack(context, 'Número desbloqueado');
  }

  Future<void> _setToggle(String key, bool value) async {
    setState(() => toggles[key] = value);
    await DeviceServices.setBoolSetting(key, value);
    if (key == 'capturas') {
      await DeviceServices.setSecureScreen(value);
      if (mounted) {
        gekoSnack(
            context,
            value
                ? 'Capturas de pantalla bloqueadas en GekoCall'
                : 'Capturas de pantalla permitidas');
      }
    }
    if (key == 'alerta' && value) {
      await DeviceServices.requestNotificationPermission();
    }
  }

  Future<void> _activate(String key) async {
    switch (key) {
      case 'contacts':
        final ok = await DeviceServices.requestContactsPermission();
        await _reload();
        if (!ok && mounted) gekoSnack(context, 'Permiso de contactos no concedido');
        break;
      case 'calllog':
        final ok = await DeviceServices.requestCallLogPermission();
        await _reload();
        if (mounted) {
          gekoSnack(
              context, ok ? '✓ Permiso concedido' : 'Permiso no concedido');
        }
        break;
      case 'screening':
        await DeviceServices.openCallScreeningSettings();
        if (toggles['alerta'] == true) {
          await DeviceServices.requestNotificationPermission();
        }
        break;
      case 'notifications':
        await DeviceServices.openNotificationSettings();
        break;
    }
  }

  Widget _blockedSection(BuildContext context) {
    final p = Palette.of(context);
    return Column(children: [
      sectionTitle('NÚMEROS BLOQUEADOS (${blocked.length})'),
      _card(Column(children: [
        if (blocked.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
                'Todavía no has bloqueado ningún número. Los números bloqueados se rechazan automáticamente.',
                style: TextStyle(fontSize: 11.2, height: 1.55, color: p.muted)),
          )
        else
          for (var i = 0; i < blocked.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                  border: i < blocked.length - 1
                      ? Border(bottom: BorderSide(color: p.line))
                      : null),
              child: Row(children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                      color: p.redSoft, borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.block_rounded,
                      size: 15, color: GekoColors.red),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(blocked[i],
                      style: TextStyle(
                          fontSize: 12.8,
                          fontWeight: FontWeight.w700,
                          color: p.ink)),
                ),
                GestureDetector(
                  onTap: () => _unblock(blocked[i]),
                  child: pill('DESBLOQUEAR', p.greenSoft, GekoColors.green),
                ),
              ]),
            ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _askBlockNumber(context),
          child: Container(
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
                color: GekoColors.navy, borderRadius: BorderRadius.circular(13)),
            child: const Text('+ Bloquear un número',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
        ),
      ])),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(children: [
      screenHeader(children: const [
        Text('Ajustes',
            style: TextStyle(
                fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
        SizedBox(height: 2),
        Text('GekoCall · funciones reales del teléfono',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA9BDE2))),
      ]),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
          // Identidad.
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
            child: const Row(children: [
              CircleAvatar(
                  radius: 27,
                  backgroundColor: Color(0xFF1FA971),
                  child: Icon(Icons.phone_rounded, color: Colors.white, size: 24)),
              SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('GekoCall',
                      style: TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white)),
                  SizedBox(height: 2),
                  Text('Tu app de teléfono: llamadas, contactos y privacidad',
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFA9BDE2))),
                  SizedBox(height: 7),
                  Row(children: [
                    _GoldBadge(),
                    SizedBox(width: 6),
                    _GrayBadge(),
                  ]),
                ]),
              ),
            ]),
          ),

          sectionTitle('ACTIVAR FUNCIONES DEL SISTEMA'),
          _card(Column(children: [
            _row(context,
                icon: Icons.contacts_rounded,
                bg: p.blueSoft,
                fg: GekoColors.blue,
                title: 'Contactos',
                sub: 'Ver tu directorio real y llamar con un toque',
                trailing: _statusBtn(status['contacts']!, 'Permitir',
                    () => _activate('contacts'))),
            _row(context,
                icon: Icons.phone_in_talk_rounded,
                bg: p.greenSoft,
                fg: GekoColors.green,
                title: 'Identificador de llamadas',
                sub: 'Quién llama y bloqueo de números — actívalo como app de identificación de Android',
                trailing: _statusBtn(status['screening']!, 'Activar',
                    () => _activate('screening'))),
            _row(context,
                icon: Icons.visibility_off_rounded,
                bg: p.blueSoft,
                fg: GekoColors.blue,
                title: 'Modo incógnito real',
                sub: 'Lee mensajes sin abrir las apps — activa el acceso a notificaciones',
                trailing: _statusBtn(status['notifications']!, 'Activar',
                    () => _activate('notifications'))),
            _row(context,
                icon: Icons.history_rounded,
                bg: p.goldSoft,
                fg: const Color(0xFF8A6A22),
                title: 'Historial de llamadas',
                sub: 'Permiso para ver tus llamadas reales en Recientes',
                trailing: _statusBtn(
                    status['calllog']!, 'Permitir', () => _activate('calllog')),
                last: true),
          ])),

          _blockedSection(context),

          sectionTitle('PROTECCIÓN'),
          _card(Column(children: [
            _row(context,
                icon: Icons.block_rounded,
                bg: p.redSoft,
                fg: GekoColors.red,
                title: 'Bloqueo de números bloqueados',
                sub: 'Rechaza automáticamente las llamadas de tu lista',
                trailing: _sw('bloqueo')),
            _row(context,
                icon: Icons.warning_amber_rounded,
                bg: p.goldSoft,
                fg: const Color(0xFF8A6A22),
                title: 'Aviso de llamadas entrantes',
                sub: 'Muestra una notificación con el nombre de quien llama',
                trailing: _sw('alerta'),
                last: true),
          ])),

          sectionTitle('PRIVACIDAD'),
          _card(Column(children: [
            _row(context,
                icon: Icons.visibility_off_rounded,
                bg: p.greenSoft,
                fg: GekoColors.green,
                title: 'Captura de mensajes incógnito',
                sub: 'Guarda los mensajes entrantes sin abrir las apps',
                trailing: _sw('incognito')),
            _row(context,
                icon: Icons.lock_outline_rounded,
                bg: p.card,
                fg: p.muted,
                title: 'Bloquear capturas de pantalla',
                sub: 'Impide capturas dentro de GekoCall',
                trailing: _sw('capturas'),
                last: true),
          ])),

          sectionTitle('APARIENCIA'),
          ValueListenableBuilder<bool>(
            valueListenable: darkMode,
            builder: (context, isDark, _) => Wrap(spacing: 8, runSpacing: 8, children: [
              for (final th in const [
                ['Azul Marino', false],
                ['Negro Ónix', true],
              ])
                GestureDetector(
                  onTap: () async {
                    final value = th[1] as bool;
                    darkMode.value = value;
                    await DeviceServices.setBoolSetting('dark_mode', value);
                    if (context.mounted) {
                      gekoSnack(context, 'Tema “${th[0]}” aplicado');
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
                    decoration: BoxDecoration(
                        color: isDark == (th[1] as bool) ? GekoColors.blue : p.card,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: p.line)),
                    child: Text(th[0] as String,
                        style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: isDark == (th[1] as bool) ? Colors.white : p.muted)),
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
                const Icon(Icons.auto_awesome_rounded,
                    size: 15, color: Color(0xFF8A6A22)),
                const SizedBox(width: 8),
                Text('Funciones y próximos pasos',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
              ]),
              const SizedBox(height: 10),
              for (final f in const [
                ['check', 'Llamadas, SMS, WhatsApp y contactos reales'],
                ['check', 'Historial real de llamadas'],
                ['check', 'Identificador de llamadas y bloqueo de números'],
                ['check', 'Modo incógnito: leer sin abrir las apps'],
                ['clock', 'Multi-cuenta (hasta 4 por app)'],
                ['clock', 'Grabación de llamadas'],
                ['clock', 'Base de reputación de números en la nube'],
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Icon(glyph(f[0]),
                        size: 13,
                        color: f[0] == 'check' ? GekoColors.green : p.muted),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(f[1],
                          style:
                              TextStyle(fontSize: 11.2, height: 1.5, color: p.muted)),
                    ),
                  ]),
                ),
            ]),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text('GekoCall v2.3 · funciones reales',
                style: TextStyle(fontSize: 11, color: p.muted)),
          ),
        ]),
      ),
    ]);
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

  Widget _row(BuildContext context,
      {required IconData icon,
      required Color bg,
      required Color fg,
      required String title,
      required String sub,
      required Widget trailing,
      bool last = false}) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 13.5),
      decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        Container(
          width: 36,
          height: 36,
          decoration:
              BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, size: 17, color: fg),
        ),
        const SizedBox(width: 12),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
            Text(sub,
                style: TextStyle(fontSize: 11, height: 1.45, color: p.muted)),
          ]),
        ),
        trailing,
      ]),
    );
  }

  Widget _sw(String key) {
    return SizedBox(
      width: 44,
      child: Switch(
        value: toggles[key] ?? true,
        activeColor: GekoColors.green,
        onChanged: (v) => _setToggle(key, v),
      ),
    );
  }

  Widget _statusBtn(bool active, String label, VoidCallback onTap) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
        decoration: BoxDecoration(
            color: active ? p.greenSoft : GekoColors.navy,
            borderRadius: BorderRadius.circular(11),
            border: active ? Border.all(color: const Color(0xFFB8E6D1)) : null),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (active) ...[
            const Icon(Icons.check_rounded, size: 12, color: GekoColors.green),
            const SizedBox(width: 3),
          ],
          Text(active ? 'Activo' : label,
              style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: active ? GekoColors.green : Colors.white)),
        ]),
      ),
    );
  }
}

class _GoldBadge extends StatelessWidget {
  const _GoldBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: const Color(0xFFFBF3E2), borderRadius: BorderRadius.circular(8)),
      child: const Text('GEKOCALL',
          style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
              color: Color(0xFF8A6A22))),
    );
  }
}

class _GrayBadge extends StatelessWidget {
  const _GrayBadge();
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(.14),
          borderRadius: BorderRadius.circular(8)),
      child: const Text('v2.3',
          style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: .5,
              color: Colors.white)),
    );
  }
}
