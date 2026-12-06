import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class BuscarScreen extends StatefulWidget {
  const BuscarScreen({super.key});

  @override
  State<BuscarScreen> createState() => _BuscarScreenState();
}

class _BuscarScreenState extends State<BuscarScreen> {
  final controller = TextEditingController();
  String query = '';
  String net = 'all';
  List<DeviceContact> dir = [];

  @override
  void initState() {
    super.initState();
    controller.addListener(() => setState(() => query = controller.text));
    DeviceServices.loadContacts().then((l) {
      if (mounted) setState(() => dir = l);
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  List<Contact> get results {
    final q = query.toLowerCase().trim();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    return DemoData.contacts.where((c) {
      if (net != 'all') {
        if (net == 'phone') {
          return c.name.toLowerCase().contains(q) ||
              (digits.length > 1 &&
                  c.num.replaceAll(RegExp(r'\D'), '').contains(digits));
        }
        if (!c.socials.any((s) => s.net == net)) return false;
      }
      if (q.isEmpty) return true;
      final inName = c.name.toLowerCase().contains(q);
      final inNum =
          digits.length > 1 && c.num.replaceAll(RegExp(r'\D'), '').contains(digits);
      final inSocial = c.socials.any((s) => s.handle.toLowerCase().contains(q));
      final inJob = c.job.toLowerCase().contains(q);
      return inName || inNum || inSocial || inJob;
    }).toList();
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
        const Text('Facebook · X · Telegram · Instagram · TikTok · LinkedIn',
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
                const Icon(Icons.search_rounded, size: 17, color: Color(0xFF8A99B3)),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: controller,
                    onSubmitted: (_) => setState(() {}),
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black),
                    decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Número, nombre o @usuario',
                        hintStyle: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8A99B3)),
                        isDense: true),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 9),
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(15)),
              child: const Text('Buscar',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: GekoColors.navy)),
            ),
          ),
        ]),
        const SizedBox(height: 13),
        SizedBox(
          height: 34,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final n in const [
              ['all', 'Todo'],
              ['phone', 'Teléfono'],
              ['facebook', 'Facebook'],
              ['x', 'X'],
              ['telegram', 'Telegram'],
              ['instagram', 'Instagram'],
              ['tiktok', 'TikTok'],
              ['linkedin', 'LinkedIn'],
              ['whatsapp', 'WhatsApp'],
            ])
              GestureDetector(
                onTap: () => setState(() => net = n[0]),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: net == n[0] ? Colors.white : Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(.16))),
                  child: Text(n[1],
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: net == n[0]
                              ? GekoColors.navy
                              : const Color(0xFFD5E0F5))),
                ),
              ),
          ]),
        ),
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
            Icon(Icons.schedule_rounded, size: 15, color: p.muted),
            const SizedBox(width: 8),
            Text('Búsquedas recientes',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          ]),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in const [
              'Laura Gómez',
              '699210774',
              '@sofia.fotografia',
              '655120004',
              'CloudWare',
              'Iván Martín',
            ])
              GestureDetector(
                onTap: () {
                  controller.text = t;
                  setState(() {});
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: p.line)),
                  child: Text(t,
                      style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: GekoColors.navy)),
                ),
              ),
          ]),
        ]),
      ),
      card(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.warning_amber_rounded, size: 15, color: Color(0xFFB3272B)),
            const SizedBox(width: 8),
            const Text('Alerta de spam en tu zona',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFB3272B))),
          ]),
          const SizedBox(height: 8),
          Text(
              '· +34 910 555 901 — 1.893 reportes (supuesto soporte bancario)\n'
              '· +34 655 120 004 — 214 reportes (publicidad agresiva)\n'
              '· Hoy se han bloqueado 12 llamadas de riesgo automáticamente.',
              style: TextStyle(
                  fontSize: 11.2,
                  height: 1.9,
                  fontWeight: FontWeight.w600,
                  color: p.redSoft == const Color(0xFF2E1721)
                      ? const Color(0xFFFF9EA1)
                      : const Color(0xFF8A3A3D))),
        ]),
      ),
      card(
        context,
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Icon(Icons.auto_awesome_rounded, size: 15, color: GekoColors.blue),
            const SizedBox(width: 8),
            Text('Cómo funciona el buscador',
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w800, color: p.ink)),
          ]),
          const SizedBox(height: 8),
          for (final step in const [
            ['1 · Busca en 8 redes a la vez',
                'Teléfono, Facebook, X, Telegram, Instagram, TikTok, LinkedIn y WhatsApp.'],
            ['2 · Ficha completa al instante',
                'Foto, ubicación, operadora, email, empresa, redes y reputación antispam.'],
            ['3 · Guarda o actualiza con todo',
                'Guarda el contacto completo o actualiza el que ya tienes con toda la información.'],
          ])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(step[0],
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(step[1],
                    style: TextStyle(fontSize: 11, color: p.muted, height: 1.5)),
              ]),
            ),
        ]),
      ),
    ]);
  }

  Widget _results(BuildContext context) {
    final p = Palette.of(context);
    final res = results;
    final q = query.toLowerCase().trim();
    final digits = q.replaceAll(RegExp(r'\D'), '');
    final dirMatches = dir
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            (digits.length > 1 &&
                c.phones.any((ph) => ph
                    .replaceAll(RegExp(r'\D'), '')
                    .contains(digits))))
        .toList();
    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      sectionTitle('EN TU DIRECTORIO · ${dirMatches.length} coincidencia${dirMatches.length == 1 ? '' : 's'}'),
      if (dirMatches.isEmpty)
        card(
          context,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
            child: Center(
                child: Text('Sin coincidencias en tus contactos del teléfono',
                    style: TextStyle(fontSize: 11.8, color: p.muted))),
          ),
        )
      else
        for (final dc in dirMatches.take(8)) _dirRow(context, dc),
      sectionTitle('BUSCAR EN REDES CON UN TOQUE'),
      _webSearchCard(context),
      sectionTitle(
          'FICHAS GekoCall · ${res.length} coincidencia${res.length == 1 ? '' : 's'}'
          '${net != 'all' ? ' · filtro: ${netLabels[net] ?? 'Teléfono'}' : ''}'),
      if (res.isEmpty)
        card(
          context,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 26),
            child: Center(
                child: Text('Sin fichas demo para “$query”',
                    style: TextStyle(fontSize: 13, color: p.muted))),
          ),
        )
      else
        for (final c in res) _resultCard(context, c),
    ]);
  }

  Widget _dirRow(BuildContext context, DeviceContact c) {
    final p = Palette.of(context);
    return card(
      context,
      Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: Color(c.colorValue), shape: BoxShape.circle),
          alignment: Alignment.center,
          child: Text(c.initials,
              style: const TextStyle(
                  color: Colors.white, fontSize: 15, fontWeight: FontWeight.w800)),
        ),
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
            child: Icon(Icons.person_search_rounded, size: 16, color: GekoColors.blue),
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
            child: const Icon(Icons.phone_rounded, size: 15, color: GekoColors.green),
          ),
        ),
      ]),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _webSearchCard(BuildContext context) {
    final p = Palette.of(context);
    return card(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Abre la búsqueda real de “$query” en cada red:',
            style: TextStyle(fontSize: 11.8, color: p.muted)),
        const SizedBox(height: 11),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final net in const [
            'google', 'facebook', 'x', 'instagram', 'telegram', 'tiktok', 'linkedin'
          ])
            GestureDetector(
              onTap: () async {
                final ok = await DeviceServices.searchNetwork(net, query);
                if (!ok && context.mounted) {
                  gekoSnack(context, 'No se pudo abrir la búsqueda');
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                    color: const Color(0xFFF6F8FC),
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
    );
  }

  Widget _resultCard(BuildContext context, Contact c) {
    final p = Palette.of(context);
    return card(
      context,
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          avatar(c, 62),
          const SizedBox(width: 13),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              pill('FICHA COMPLETA', GekoColors.navy, Colors.white),
              const SizedBox(height: 6),
              Row(children: [
                Flexible(
                  child: Text(c.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: p.ink)),
                ),
                if (c.verified)
                  const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.verified_rounded,
                          size: 13, color: GekoColors.blue)),
              ]),
              Text('${c.num} · ${c.type}',
                  style: TextStyle(fontSize: 12, color: p.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        _infoRow(context, Icons.place_rounded, 'UBICACIÓN', c.city),
        _infoRow(context, Icons.sim_card_rounded, 'OPERADORA', c.carrier),
        _infoRow(context, Icons.mail_outline_rounded, 'EMAIL',
            c.email.isEmpty ? 'No disponible' : c.email),
        _infoRow(context, Icons.work_outline_rounded, 'TRABAJO / EMPRESA',
            c.job.isEmpty ? 'No disponible' : c.job),
        const SizedBox(height: 4),
        _spamBar(context, c),
        Text('REDES SOCIALES ENCONTRADAS (${c.socials.length})',
            style: TextStyle(
                fontSize: 9.8,
                fontWeight: FontWeight.w800,
                letterSpacing: .7,
                color: p.muted)),
        const SizedBox(height: 10),
        if (c.socials.isEmpty)
          Text('Sin perfiles públicos vinculados',
              style: TextStyle(fontSize: 11.5, color: p.muted))
        else
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.9,
            children: [
              for (final s in c.socials)
                GestureDetector(
                  onTap: () => gekoSnack(
                      context, '${netLabels[s.net]}: ${s.handle} — abría el perfil'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark
                            ? p.blueSoft
                            : const Color(0xFFF6F8FC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: p.line)),
                    child: Row(children: [
                      netIcon(s.net, 30),
                      const SizedBox(width: 9),
                      Expanded(
                        child:
                            Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(netLabels[s.net] ?? s.net,
                              style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.ink)),
                          Text('${s.handle} · ${s.meta}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 9.6,
                                  fontWeight: FontWeight.w600,
                                  color: p.muted)),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ],
          ),
        if (c.mutual.isNotEmpty && c.mutual != '—')
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(children: [
              Icon(Icons.people_alt_rounded, size: 14, color: p.muted),
              const SizedBox(width: 7),
              Expanded(
                  child: Text('Contactos en común: ${c.mutual}',
                      style: TextStyle(fontSize: 11.5, color: p.muted))),
            ]),
          ),
        const SizedBox(height: 13),
        Row(children: [
          actionButton(context,
              label: 'Guardar contacto',
              icon: Icons.add_rounded,
              bg: GekoColors.navy,
              fg: Colors.white, onTap: () {
            gekoSnack(
                context, '✓ ${c.name} guardado con ${c.socials.length} redes vinculadas');
          }),
          actionButton(context,
              label: 'Actualizar existente',
              icon: Icons.refresh_rounded,
              bg: Colors.white,
              fg: p.ink,
              onTap: () => showMergeSheet(context, c)),
        ]),
        const SizedBox(height: 8),
        Row(children: [
          actionButton(context,
              label: 'Llamar',
              icon: Icons.phone_rounded,
              bg: GekoColors.blue,
              fg: Colors.white,
              onTap: () => showCallOverlay(context, c, incoming: false)),
          actionButton(context,
              label: 'WhatsApp',
              icon: Icons.chat_bubble_rounded,
              bg: Colors.white,
              fg: p.ink,
              leading: netIcon('whatsapp', 17),
              onTap: () => gekoSnack(context, 'Abriendo WhatsApp de ${c.name}…')),
          actionButton(context,
              label: 'Bloquear',
              icon: Icons.block_rounded,
              bg: p.redSoft,
              fg: Colors.red.shade400,
              onTap: () => gekoSnack(context, '⛔ ${c.name} bloqueado')),
        ]),
      ]),
    );
  }

  Widget _infoRow(BuildContext context, IconData icon, String label, String value) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration:
          BoxDecoration(border: Border(bottom: BorderSide(color: p.line))),
      child: Row(children: [
        Container(
          width: 32,
          height: 32,
          decoration:
              BoxDecoration(color: p.blueSoft, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 15, color: GekoColors.blue),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label,
                style: TextStyle(
                    fontSize: 9.8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .7,
                    color: p.muted)),
            Text(value,
                style: TextStyle(
                    fontSize: 12.8, fontWeight: FontWeight.w700, color: p.ink)),
          ]),
        ),
      ]),
    );
  }

  Widget _spamBar(BuildContext context, Contact c) {
    final p = Palette.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bad = c.spam > 50 || c.reports > 0;
    final bg = bad ? p.redSoft : p.greenSoft;
    final fg = bad
        ? (isDark ? const Color(0xFFFF9EA1) : const Color(0xFFB3272B))
        : (isDark ? const Color(0xFF7FE3B6) : const Color(0xFF12784F));
    final text = c.spam > 50
        ? '${c.reports} reportes de spam · riesgo ${c.spam}% — posible estafa'
        : bad
            ? 'Con advertencias · ${c.reports} reporte de molestias'
            : 'Seguro · 0 reportes de spam en nuestra comunidad';
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [
        Icon(bad ? Icons.warning_amber_rounded : Icons.shield_rounded,
            size: 17, color: fg),
        const SizedBox(width: 9),
        Expanded(
            child: Text(text,
                style: TextStyle(
                    fontSize: 11.5, fontWeight: FontWeight.w700, color: fg))),
      ]),
    );
  }
}
