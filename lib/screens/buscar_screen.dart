import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

/// Buscador REAL: tu directorio + búsqueda en redes sociales.
class BuscarScreen extends StatefulWidget {
  final bool active;
  const BuscarScreen({super.key, this.active = false});

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen>
    with WidgetsBindingObserver {
  final controller = TextEditingController();
  String query = '';
  List<DeviceContact> dir = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    controller.addListener(() => setState(() => query = controller.text));
    _loadDir(ask: widget.active);
  }

  Future<void> _loadDir({bool force = false, bool ask = false}) async {
    final l = await DeviceServices.loadContacts(
        force: force, requestPermission: ask);
    if (mounted) setState(() => dir = l);
  }

  @override
  void didUpdateWidget(covariant BuscarScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _loadDir(force: true, ask: DeviceServices.contactsCache.isEmpty);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active) {
      _loadDir(force: true, ask: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(children: [
      screenHeader(children: [
        const Text('Buscar',
            style: TextStyle(
                fontSize: 21, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 2),
        const Text('Tu directorio + búsqueda real en redes sociales',
            style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFFA9BDE2))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: p.line)),
              child: Row(children: [
                const Icon(Icons.search_rounded,
                    size: 17, color: Color(0xFF8A99B3)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    autofocus: false,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black),
                    decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Nombre, número o @usuario',
                        hintStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8A99B3)),
                        isDense: true),
                  ),
                ),
                if (query.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      controller.clear();
                      setState(() {});
                    },
                    child: const Icon(Icons.close_rounded,
                        size: 17, color: Color(0xFF8A99B3)),
                  ),
              ]),
            ),
          ),
        ]),
      ]),
      Expanded(
        child: query.trim().isEmpty ? _idle(context) : _results(context),
      ),
    ]);
  }

  Widget _idle(BuildContext context) {
    final p = Palette.of(context);
    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      card(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.search_rounded, size: 15, color: p.muted),
            const SizedBox(width: 8),
            Text('¿Qué puedes hacer aquí?',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          ]),
          const SizedBox(height: 10),
          Text(
              'Escribe un nombre o número para encontrarlo en tu directorio real, o busca a cualquier persona en Google, Facebook, X, Instagram, Telegram, TikTok y LinkedIn con un solo toque.',
              style: TextStyle(fontSize: 11.5, height: 1.7, color: p.muted)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final net in const [
              'google', 'facebook', 'x', 'instagram', 'telegram', 'tiktok', 'linkedin'
            ])
              _netButton(context, net),
          ]),
        ]),
      ),
      card(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(Icons.phone_rounded, size: 15, color: GekoColors.green),
            const SizedBox(width: 8),
            Text('¿Tienes un número suelto?',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          ]),
          const SizedBox(height: 8),
          Text(
              'Escríbelo arriba y llámalo, envíale SMS o WhatsApp directamente desde el resultado.',
              style: TextStyle(fontSize: 11.5, height: 1.7, color: p.muted)),
        ]),
      ),
    ]);
  }

  Widget _results(BuildContext context) {
    final p = Palette.of(context);
    final q = query.toLowerCase().trim();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final isNumber =
        digits.length >= 3 && !RegExp(r'[a-záéíóúüñ]').hasMatch(q);
    final matches = dir
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            (isNumber &&
                c.phones.any((ph) =>
                    ph.replaceAll(RegExp(r'\D'), '').contains(digits))))
        .toList();

    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      if (isNumber) ...[
        sectionTitle('ACCIONES RÁPIDAS CON EL NÚMERO'),
        card(
          context,
          Row(children: [
            Expanded(
                child: _quickAction(context, Icons.phone_rounded, 'Llamar',
                    GekoColors.green, () async {
                  final ok = await DeviceServices.callNumber(query.trim());
                  if (!ok && context.mounted) {
                    gekoSnack(context, 'No se pudo abrir el teléfono');
                  }
                })),
            Expanded(
                child: _quickAction(context, Icons.sms_rounded, 'SMS',
                    GekoColors.blue, () async {
                  final ok = await DeviceServices.sendSms(query.trim());
                  if (!ok && context.mounted) {
                    gekoSnack(context, 'No se pudo abrir los mensajes');
                  }
                })),
            Expanded(
                child: _quickAction(context, Icons.chat_bubble_rounded, 'WhatsApp',
                    const Color(0xFF25D366), () async {
                  final ok = await DeviceServices.openWhatsApp(query.trim());
                  if (!ok && context.mounted) {
                    gekoSnack(context, 'WhatsApp no está instalado');
                  }
                })),
          ]),
        ),
      ],
      sectionTitle('EN TU DIRECTORIO · ${matches.length}'),
      if (matches.isEmpty)
        card(
          context,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
            child: Center(
                child: Text('Sin coincidencias en tus contactos',
                    style: TextStyle(fontSize: 11.8, color: p.muted))),
          ),
        )
      else
        for (final c in matches.take(10)) _dirRow(context, c),
      sectionTitle('BUSCAR EN REDES CON UN TOQUE'),
      card(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Abre la búsqueda real de “$query” en cada red:',
              style: TextStyle(fontSize: 11.8, color: p.muted)),
          const SizedBox(height: 11),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final net in const [
              'google', 'facebook', 'x', 'instagram', 'telegram', 'tiktok', 'linkedin'
            ])
              _netButton(context, net),
          ]),
        ]),
      ),
    ]);
  }

  Widget _netButton(BuildContext context, String net) {
    final p = Palette.of(context);
    return GestureDetector(
      onTap: () async {
        final ok = await DeviceServices.searchNetwork(net, query);
        if (!ok && context.mounted) {
          gekoSnack(context, 'No se pudo abrir la búsqueda');
        }
      },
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
                  fontSize: 11.5, fontWeight: FontWeight.w800, color: p.ink)),
        ]),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label,
      Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
            color: color.withOpacity(.12), borderRadius: BorderRadius.circular(14)),
        child: Column(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
        ]),
      ),
    );
  }

  Widget _dirRow(BuildContext context, DeviceContact c) {
    final p = Palette.of(context);
    return card(
      context,
      Row(children: [
        initialsAvatar(c.name, c.colorValue, 42),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => showDeviceContactSheet(context, c),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 2),
              Text(c.phones.join(' · '),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: p.muted)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, c),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: p.blueSoft, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.person_search_rounded,
                size: 16, color: GekoColors.blue),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () async {
            final ok = await DeviceServices.callNumber(c.firstPhone);
            if (!ok && context.mounted) {
              gekoSnack(context, 'No se pudo abrir el teléfono');
            }
          },
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: p.greenSoft, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.phone_rounded,
                size: 15, color: GekoColors.green),
          ),
        ),
      ]),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
