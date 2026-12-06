import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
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

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final list = DemoData.contacts.where((c) {
      if (filter == 'fav' && !c.fav) return false;
      if (filter == 'social' && c.socials.isEmpty) return false;
      if (filter == 'biz' && !c.biz) return false;
      final q = query.toLowerCase().trim();
      if (q.isNotEmpty &&
          !c.name.toLowerCase().contains(q) &&
          !c.num.replaceAll(RegExp(r'\D'), '').contains(q.replaceAll(RegExp(r'\D'), ''))) {
        return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    // Agrupar por letra inicial.
    final groups = <String, List<Contact>>{};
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
            Text('1.248 · 24 enriquecidos hoy',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFA9BDE2))),
          ]),
          const Spacer(),
          GestureDetector(
            onTap: () {
              gekoSnack(context, '↻ Sincronizando 1.248 contactos…');
              Future.delayed(const Duration(milliseconds: 1400), () {
                if (context.mounted) {
                  gekoSnack(context, '✓ 24 contactos actualizados con fotos y redes');
                }
              });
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
                Text('Sincronizar',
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
          // Banner de contactos enriquecidos.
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
                        color: Color(0x440A1F44),
                        blurRadius: 24,
                        offset: Offset(0, 10)),
                  ]),
              child: Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      color: const Color(0x33D8B26A),
                      borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.auto_awesome_rounded,
                      size: 22, color: Color(0xFFD8B26A)),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child:
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('24 contactos actualizados',
                        style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                    SizedBox(height: 2),
                    Text('Fotos, redes sociales, emails y empresas añadidas',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFA9BDE2))),
                  ]),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(.14),
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: Colors.white.withOpacity(.2))),
                  child: const Text('Ver cambios',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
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
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: GekoColors.blue)),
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
        ]),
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
                          fontSize: 13.8,
                          fontWeight: FontWeight.w800,
                          color: p.ink)),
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
