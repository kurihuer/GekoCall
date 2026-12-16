import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';

/// Onboarding real: guía y solicita los permisos que hacen funcionar GekoCall.
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with WidgetsBindingObserver {
  final Map<String, bool> status = {
    'contacts': false,
    'calllog': false,
    'screening': false,
    'notifications': false,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final contacts = await DeviceServices.hasContactsPermission();
    final calllog = await DeviceServices.hasCallLogPermission();
    final screening = await DeviceServices.hasCallScreeningRole();
    final notifications = await DeviceServices.hasNotificationAccess();
    if (!mounted) return;
    setState(() {
      status['contacts'] = contacts;
      status['calllog'] = calllog;
      status['screening'] = screening;
      status['notifications'] = notifications;
    });
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = status.values.where((v) => v).length;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: GekoColors.heroGradient),
        padding: const EdgeInsets.fromLTRB(26, 60, 26, 34),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: const Color(0xFF1FA971),
                  borderRadius: BorderRadius.circular(17)),
              child: const Icon(Icons.phone_rounded, size: 26, color: Colors.white),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bienvenido a GekoCall',
                    style: TextStyle(
                        fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('Tu teléfono, con superpoderes 🦎',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFA9BDE2))),
              ]),
            ),
          ]),
          const SizedBox(height: 16),
          Text(
              'Activa estos permisos para desbloquear todas las funciones ($activeCount de 4 activos). Tú controlas cada uno:',
              style: const TextStyle(
                  fontSize: 12.5, height: 1.6, color: Color(0xFFA9BDE2))),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(children: [
              _permCard(
                icon: Icons.contacts_rounded,
                title: 'Contactos',
                desc: 'Ver tu directorio real y llamar con un toque.',
                active: status['contacts']!,
                onTap: () async {
                  await DeviceServices.requestContactsPermission();
                  _check();
                },
              ),
              _permCard(
                icon: Icons.history_rounded,
                title: 'Historial de llamadas',
                desc: 'Tus llamadas reales con nombre, tipo y duración.',
                active: status['calllog']!,
                onTap: () async {
                  await DeviceServices.requestCallLogPermission();
                  _check();
                },
              ),
              _permCard(
                icon: Icons.phone_in_talk_rounded,
                title: 'Identificador de llamadas',
                desc: 'Identifica quién llama y bloquea tus números bloqueados.',
                active: status['screening']!,
                onTap: () async {
                  await DeviceServices.openCallScreeningSettings();
                  await DeviceServices.requestNotificationPermission();
                },
              ),
              _permCard(
                icon: Icons.visibility_off_rounded,
                title: 'Modo incógnito',
                desc: 'Leer mensajes sin abrir las apps ni mostrar el “visto”.',
                active: status['notifications']!,
                onTap: () async {
                  await DeviceServices.openNotificationSettings();
                },
              ),
            ]),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: widget.onDone,
            child: Container(
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: const Color(0xFF1FA971),
                  borderRadius: BorderRadius.circular(17)),
              child: const Text('Empezar a usar GekoCall',
                  style: TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: GestureDetector(
              onTap: widget.onDone,
              child: const Text('Configurar más tarde',
                  style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFFA9BDE2))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _permCard({
    required IconData icon,
    required String title,
    required String desc,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(.1),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: active
                    ? const Color(0x997FE3B6)
                    : Colors.white.withOpacity(.14))),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.12),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, size: 20, color: Colors.white),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 3),
              Text(active ? '$desc · Activo' : desc,
                  style: TextStyle(
                      fontSize: 11,
                      height: 1.5,
                      color: active
                          ? const Color(0xFF7FE3B6)
                          : const Color(0xFFA9BDE2))),
            ]),
          ),
          const SizedBox(width: 8),
          Icon(active ? Icons.check_circle_rounded : Icons.chevron_right_rounded,
              size: 20,
              color: active ? const Color(0xFF7FE3B6) : const Color(0xFFA9BDE2)),
        ]),
      ),
    );
  }
}
