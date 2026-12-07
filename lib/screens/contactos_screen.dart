import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

/// Directorio REAL del teléfono.
class ContactosScreen extends StatefulWidget {
  const ContactosScreen({super.key});

  @override
  State<ContactosScreen> createState() => _ContactosScreenState();
}

class _ContactosScreenState extends State<ContactosScreen> {
  String query = '';
  bool loading = true;
  List<DeviceContact> real = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool force = false}) async {
    setState(() => loading = true);
    final contacts = await DeviceServices.loadContacts(force: force);
    if (!mounted) return;
    setState(() {
      real = contacts;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final q = query.toLowerCase().trim();
    final list = real
        .where((c) =>
            q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.phones.any((ph) => ph
                .replaceAll(RegExp(r'\D'), '')
                .contains(q.replaceAll(RegExp(r'\D'), ''))))
        .toList();
    final groups = <String, List<DeviceContact>>{};
    for (final c in list) {
      groups.putIfAbsent(c.name[0].toUpperCase(), () => []).add(c);
    }

    return Column(children: [
      screenHeader(children: [
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Contactos',
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Text('${real.length} contactos de tu teléfono',
                style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA9BDE2))),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: () {
              gekoSnack(context, 'Actualizando tu directorio…');
              _load(force: true);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFFFBF3E2),
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(color: const Color(0xFFEBD9AE))),
              child: const Row(children: [
                Icon(Icons.refresh_rounded, size: 13, color: Color(0xFF8A6A22)),
                SizedBox(width: 5),
                Text('Actualizar',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF8A6A22))),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: p.line)),
          child: Row(children: [
            const Icon(Icons.search_rounded, size: 17, color: Color(0xFF8A99B3)),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
                decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Filtrar contactos…',
                    hintStyle: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF8A99B3)),
                    isDense: true),
              ),
            ),
          ]),
        ),
      ]),
      Expanded(
        child: loading
            ? Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                    child: CircularProgressIndicator(
                        color: GekoColors.blue, strokeWidth: 2.5)),
              )
            : real.isEmpty
                ? _permissionCard(context, p)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
                    children: [
                      for (final letter in groups.keys) ...[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 12, 8, 5),
                          child: Text(letter,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: GekoColors.blue)),
                        ),
                        card(
                          context,
                          Column(children: [
                            for (var i = 0; i < groups[letter]!.length; i++)
                              _row(context, groups[letter]![i],
                                  divider: i < groups[letter]!.length - 1),
                          ]),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 5),
                        ),
                      ],
                      if (list.isEmpty)
                        card(
                          context,
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                                child: Text('Sin coincidencias en tu directorio',
                                    style: TextStyle(
                                        fontSize: 13, color: p.muted))),
                          ),
                        ),
                    ],
                  ),
      ),
    ]);
  }

  Widget _permissionCard(BuildContext context, Palette p) {
    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      card(
        context,
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
          child: Column(children: [
            Icon(Icons.contacts_rounded, size: 40, color: p.muted),
            const SizedBox(height: 12),
            Text('Sin acceso a tus contactos',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 6),
            Text(
                'Concede el permiso de contactos para ver tu directorio real y llamar con un toque.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, height: 1.6, color: p.muted)),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () => _load(force: true),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: GekoColors.navy, borderRadius: BorderRadius.circular(14)),
                child: const Text('Permitir acceso a contactos',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _row(BuildContext context, DeviceContact c, {required bool divider}) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null),
      child: Row(children: [
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, c),
          child: initialsAvatar(c.name, c.colorValue, 44),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => showDeviceContactSheet(context, c),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(c.name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13.8, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 2),
              Text(c.phones.join(' · '),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.8, color: p.muted)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, c),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: p.blueSoft, borderRadius: BorderRadius.circular(13)),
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
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: p.greenSoft, borderRadius: BorderRadius.circular(13)),
            child: const Icon(Icons.phone_rounded,
                size: 15, color: GekoColors.green),
          ),
        ),
      ]),
    );
  }
}
