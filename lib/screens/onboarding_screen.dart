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

class _OnboardingScreenState extends State<OnboardingScreen> {
  final Map<String, bool> status = {
    'contacts': false,
    'calllog': false,
    'screening': false,
    'notifications': false,
  };

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    // Refresca los indicadores después de volver de la configuración de Android.
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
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
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Bienvenido a GekoCall',
                  style: TextStyle(
                      fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
              Text('Tu teléfono, con superpoderes 🦎',
                  style: TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFA9BDE2))),
            ]),
          ]),
          const SizedBox(height: 16),
          const Text(
              'Activa estos 4 permisos para desbloquear todas las funciones. Tú controlas cada uno:',
              style: TextStyle(
                  fontSize: 12.5, height: 1.6, color: Color(0xFFA9BDE2))),
          const SizedBox(height: 18),
          Expanded(
            child: ListView(children: [
              _permCard(
                icon: Icons.contacts_rounded,
                title: 'Contactos',
                desc: 'Ver tu directorio real y llamar con un toque.',
                onTap: () async {
                  await DeviceContactsRequest.request();
                  _refresh();
                },
              ),
              _permCard(
                icon: Icons.history_rounded,
                title: 'Historial de llamadas',
                desc: 'Tus llamadas reales con nombre, tipo y duración.',
                onTap: () async {
                  await DeviceServices.requestCallLogPermission();
                  _refresh();
                },
              ),
              _permCard(
                icon: Icons.phone_in_talk_rounded,
                title: 'Identificador de llamadas',
                desc: 'Identifica quién llama y bloquea spam automáticamente.',
                onTap: () async {
                  await DeviceServices.openCallScreeningSettings();
                  _refresh();
                },
              ),
              _permCard(
                icon: Icons.visibility_off_rounded,
                title: 'Modo incógnito',
                desc: 'Leer mensajes sin abrir las apps ni mostrar el “visto”.',
                onTap: () async {
                  await DeviceServices.openNotificationSettings();
                  _refresh();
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
            border: Border.all(color: Colors.white.withOpacity(.14))),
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
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 3),
              Text(desc,
                  style: const TextStyle(
                      fontSize: 11, height: 1.5, color: Color(0xFFA9BDE2))),
            ]),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFFA9BDE2)),
        ]),
      ),
    );
  }
}

/// Solicitud del permiso de contactos (flutter_contacts).
class DeviceContactsRequest {
  static Future<void> request() => DeviceServices.loadContacts(force: true);
}
