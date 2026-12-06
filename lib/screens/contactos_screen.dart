import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class ContactosScreen extends StatefulWidget {
  const ContactosScreen({super.key});

  @override
  State<ContactosScreen> createState() => _ContactosScreenState();
}

class _ContactosScreenState extends State<ContactosScreen> {
  String query = '';
  String filter = 'all';
  int mode = 0; // 0 = teléfono real · 1 = demo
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
    return Column(children: [
      screenHeader(children: [
        Row(children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Contactos',
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Text(
                mode == 0
                    ? '${real.length} contactos de tu teléfono'
                    : 'Datos demo · 11 contactos de ejemplo',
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
                    fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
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
        child: ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
          // Selector de origen: teléfono real o demo.
          Row(children: [
            _modeChip(0, Icons.phone_android_rounded, 'Mi teléfono (${real.length})'),
            const SizedBox(width: 8),
            _modeChip(1, Icons.auto_awesome_rounded, 'Demo GekoCall'),
          ]),
          const SizedBox(height: 13),
          if (mode == 0) _phoneList(context) else _demoList(context),
        ]),
      ),
    ]);
  }

  Widget _modeChip(int value, IconData icon, String label) {
    final p = Palette.of(context);
    final active = mode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => mode = value),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
              color: active ? GekoColors.navy : p.card,
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: active ? GekoColors.navy : p.line)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 15, color: active ? Colors.white : p.muted),
            const SizedBox(width: 7),
            Text(label,
                style: TextStyle(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : p.muted)),
          ]),
        ),
      ),
    );
  }

  /* ---------------- directorio real del teléfono ---------------- */
  Widget _phoneList(BuildContext context) {
    final p = Palette.of(context);
    if (loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
            child: CircularProgressIndicator(color: GekoColors.blue, strokeWidth: 2.5)),
      );
    }
    if (real.isEmpty) {
      return card(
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
                'Concede el permiso de contactos para ver tu directorio real, llamar con un toque y buscar en redes.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, height: 1.6, color: p.muted)),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () => _load(force: true),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: GekoColors.navy,
                    borderRadius: BorderRadius.circular(14)),
                child: const Text('Permitir acceso a contactos',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white)),
              ),
            ),
          ]),
        ),
      );
    }
    final q = query.toLowerCase().trim();
    final list = real
        .where((c) =>
            q.isEmpty ||
            c.name.toLowerCase().contains(q) ||
            c.phones.any((ph) => ph.replaceAll(RegExp(r'\D'), '')
                .contains(q.replaceAll(RegExp(r'\D'), ''))))
        .toList();
    final groups = <String, List<DeviceContact>>{};
    for (final c in list) {
      final letter = c.name[0].toUpperCase();
      groups.putIfAbsent(letter, () => []).add(c);
    }
    if (list.isEmpty) {
      return card(
        context,
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Center(
              child: Text('Sin coincidencias en tu directorio',
                  style: TextStyle(fontSize: 13, color: p.muted))),
        ),
      );
    }
    return Column(children: [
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
              _deviceRow(context, groups[letter]![i],
                  divider: i < groups[letter]!.length - 1),
          ]),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        ),
      ],
    ]);
  }

  Widget _deviceRow(BuildContext context, DeviceContact c, {required bool divider}) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration:
          BoxDecoration(border: divider ? Border(bottom: BorderSide(color: p.line)) : null),
      child: Row(children: [
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, c),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Color(c.colorValue), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(c.initials,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.8,
                    fontWeight: FontWeight.w800)),
          ),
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
            child: const Icon(Icons.phone_rounded, size: 15, color: GekoColors.green),
          ),
        ),
      ]),
    );
  }

  /* ---------------- datos demo ---------------- */
  Widget _demoList(BuildContext context) {
    final p = Palette.of(context);
    final list = DemoData.contacts.where((c) {
      if (filter == 'fav' && !c.fav) return false;
      if (filter == 'social' && c.socials.isEmpty) return false;
      if (filter == 'biz' && !c.biz) return false;
      final q = query.toLowerCase().trim();
      if (q.isNotEmpty &&
          !c.name.toLowerCase().contains(q) &&
          !c.num
              .replaceAll(RegExp(r'\D'), '')
              .contains(q.replaceAll(RegExp(r'\D'), ''))) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final groups = <String, List<Contact>>{};
    for (final c in list) {
      groups.putIfAbsent(c.name[0].toUpperCase(), () => []).add(c);
    }

    return Column(children: [
      GestureDetector(
        onTap: () => showMergeSheet(context, DemoData.byId('laura')),
        child: Container(
          margin: const EdgeInsets.only(bottom: 13),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
              gradient: GekoColors.heroGradient,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x440A1F44), blurRadius: 24, offset: Offset(0, 10)),
              ]),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: const Color(0x33D8B26A), borderRadius: BorderRadius.circular(14)),
              child: const Icon(Icons.auto_awesome_rounded,
                  size: 22, color: Color(0xFFD8B26A)),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Así se vería tu agenda enriquecida',
                    style: TextStyle(
                        fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white)),
                SizedBox(height: 2),
                Text('Fotos, redes sociales, emails y empresas (demo)',
                    style: TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFFA9BDE2))),
              ]),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(.14),
                  borderRadius: BorderRadius.circular(11),
                  border: Border.all(color: Colors.white.withOpacity(.2))),
              child: const Text('Ver cambios',
                  style: TextStyle(
                      fontSize: 10.5, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ]),
        ),
      ),
      SizedBox(
        height: 34,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final f in const [
            ['all', 'Todos'],
            ['fav', 'Favoritos'],
            ['social', 'Con redes'],
            ['biz', 'Empresas'],
          ])
            GestureDetector(
              onTap: () => setState(() => filter = f[0]),
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 15),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: filter == f[0] ? GekoColors.navy : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: p.line)),
                child: Text(f[1],
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: filter == f[0] ? Colors.white : p.muted)),
              ),
            ),
        ]),
      ),
      for (final letter in groups.keys) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 14, 8, 5),
          child: Text(letter,
              style: const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w800, color: GekoColors.blue)),
        ),
        card(
          context,
          Column(children: [
            for (var i = 0; i < groups[letter]!.length; i++)
              _contactRow(context, groups[letter]![i],
                  divider: i < groups[letter]!.length - 1),
          ]),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        ),
      ],
      if (list.isEmpty)
        card(
          context,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
                child: Text('Sin coincidencias',
                    style: TextStyle(fontSize: 13, color: p.muted))),
          ),
        ),
    ]);
  }

  Widget _contactRow(BuildContext context, Contact c, {required bool divider}) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration:
          BoxDecoration(border: divider ? Border(bottom: BorderSide(color: p.line)) : null),
      child: Row(children: [
        GestureDetector(onTap: () => showProfileSheet(context, c), child: avatar(c, 44)),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => showProfileSheet(context, c),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Flexible(
                  child: Text(c.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13.8, fontWeight: FontWeight.w800, color: p.ink)),
                ),
                if (c.verified)
                  const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.verified_rounded,
                          size: 12, color: GekoColors.blue)),
                if (c.fav)
                  const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.star_rounded, size: 12, color: Color(0xFFD8B26A))),
              ]),
              const SizedBox(height: 2),
              Text('${c.job.isEmpty ? c.num : c.job} · ${c.city}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.8, color: p.muted)),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        netsRow(c.socials, 19),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: () => showCallOverlay(context, c, incoming: false),
          child: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
                color: p.greenSoft, borderRadius: BorderRadius.circular(13)),
            child: const Icon(Icons.phone_rounded, size: 15, color: GekoColors.green),
          ),
        ),
      ]),
    );
  }
}
