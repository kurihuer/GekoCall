import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';
import 'common.dart';

/// Contenedor base de las hojas inferiores.
Widget _sheet(BuildContext context, Widget content) {
  final p = Palette.of(context);
  return Container(
    constraints:
        BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.92),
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
}

/// Ficha de un contacto del teléfono: llamadas, SMS, WhatsApp, email y
/// búsqueda en redes — todo con acciones reales del dispositivo.
Future<void> showDeviceContactSheet(BuildContext context, DeviceContact c) {
  final nets = ['google', 'facebook', 'x', 'instagram', 'telegram', 'tiktok', 'linkedin'];
  final p = Palette.of(context);
  final phonesTxt =
      c.phones.length == 1 ? '1 teléfono' : '${c.phones.length} teléfonos';
  final emailsTxt = c.emails.isEmpty
      ? ''
      : (c.emails.length == 1 ? ' · 1 email' : ' · ${c.emails.length} emails');
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _sheet(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          initialsAvatar(c.name, c.colorValue, 72),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name,
                  style: TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 3),
              Text('$phonesTxt$emailsTxt',
                  style: TextStyle(fontSize: 11.5, color: p.muted)),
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
            final ok = await DeviceServices.sendSms(c.firstPhone);
            if (!ok && context.mounted) {
              gekoSnack(context, 'No se pudo abrir los mensajes');
            }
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
          actionButton(context,
              label: 'Bloquear',
              icon: Icons.block_rounded,
              bg: const Color(0xFFE5484D),
              fg: Colors.white,
              onTap: () async {
            Navigator.pop(context);
            final ok = await DeviceServices.blockNumber(c.firstPhone);
            if (!context.mounted) return;
            if (!ok) {
              gekoSnack(context, 'No se pudo bloquear el número');
              return;
            }
            final screening = await DeviceServices.hasCallScreeningRole();
            if (!context.mounted) return;
            gekoSnack(
                context,
                screening
                    ? '⛔ ${c.name} bloqueado — sus llamadas serán rechazadas'
                    : '⛔ ${c.name} bloqueado. Activa el Identificador de llamadas en Ajustes para rechazar sus llamadas.');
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
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: p.greenSoft, borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.phone_rounded,
                      size: 15, color: Color(0xFF1FA971)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(ph,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: p.ink)),
                ),
                Icon(Icons.phone_forwarded_rounded, size: 15, color: p.muted),
              ]),
            ),
          ),
        for (final em in c.emails.take(2))
          GestureDetector(
            onTap: () => DeviceServices.sendEmail(em),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: p.line))),
              child: Row(children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: p.blueSoft, borderRadius: BorderRadius.circular(11)),
                  child: const Icon(Icons.mail_outline_rounded,
                      size: 15, color: Color(0xFF2F6BFF)),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(em,
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink)),
                ),
              ]),
            ),
          ),
        const SizedBox(height: 14),
        Text('BUSCAR A ESTA PERSONA EN REDES',
            style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w800,
                letterSpacing: .7,
                color: p.muted)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final net in nets)
            GestureDetector(
              onTap: () => DeviceServices.searchNetwork(net, c.name),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                    color: p.blueSoft,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(color: p.line)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  netIcon(net, 22),
                  const SizedBox(width: 7),
                  Text(netLabels[net] ?? net,
                      style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: p.ink)),
                ]),
              ),
            ),
        ]),
      ]),
    ),
  );
}

/// Teclado numérico: marca llamadas reales.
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

  @override
  void initState() {
    super.initState();
    DeviceServices.hasContactsPermission().then((granted) {
      if (!granted) return;
      DeviceServices.loadContacts().then((_) {
        if (mounted) setState(() {});
      });
    });
  }

  DeviceContact? get match {
    final digits = dial.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 2) return null;
    for (final c in DeviceServices.contactsCache) {
      for (final ph in c.phones) {
        if (ph.replaceAll(RegExp(r'\D'), '').contains(digits)) return c;
      }
    }
    return null;
  }

  Future<void> _call() async {
    if (dial.replaceAll(RegExp(r'\D'), '').isEmpty) {
      gekoSnack(context, 'Escribe un número primero');
      return;
    }
    final ok = await DeviceServices.callNumber(dial);
    if (!ok && mounted) {
      gekoSnack(context, 'No se pudo abrir el teléfono');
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
                  onTap: () => setState(() => dial = ''),
                  child: const Text('Borrar',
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
                ? 'Escribe un número para llamar'
                : m != null
                    ? '${m.name} · de tu directorio'
                    : 'Número manual — se abrirá el teléfono para llamar',
            style: TextStyle(
                fontSize: 11.8,
                fontWeight: FontWeight.w700,
                color: m != null
                    ? const Color(0xFF7FE3B6)
                    : dial.isEmpty
                        ? const Color(0xFF7FE3B6)
                        : const Color(0xFFA9BDE2)),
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
                    onLongPress: k[0] == '0'
                        ? () => setState(() => dial += '+')
                        : null,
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
                      color: const Color(0xFF1FA971),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: const Color(0xFF1FA971).withOpacity(.4),
                            blurRadius: 28,
                            spreadRadius: 2),
                      ]),
                  child:
                      const Icon(Icons.call_rounded, size: 27, color: Colors.white),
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
