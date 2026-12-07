import 'package:call_log/call_log.dart';
import 'package:flutter/material.dart';

import '../data/demo_data.dart';
import '../models.dart';
import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class RecientesScreen extends StatefulWidget {
  final VoidCallback onGoSearch;
  const RecientesScreen({super.key, required this.onGoSearch});

  @override
  State<RecientesScreen> createState() => _RecientesScreenState();
}

class _RecientesScreenState extends State<RecientesScreen> {
  String filter = 'all';
  int mode = 0; // 0 = historial real del teléfono · 1 = demo
  bool loadingHist = true;
  List<CallLogEntry> history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => loadingHist = true);
    final entries = await DeviceServices.loadCallHistory();
    if (!mounted) return;
    setState(() {
      history = entries;
      loadingHist = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final calls = DemoData.calls.where((r) {
      switch (filter) {
        case 'missed':
          return r.dir == 'miss';
        case 'recorded':
          return r.rec;
        case 'spam':
          return r.spam;
        case 'video':
          return r.video;
        default:
          return true;
      }
    }).toList();
    final groups = <String, List<CallEntry>>{};
    for (final r in calls) {
      groups.putIfAbsent(r.day, () => []).add(r);
    }

    return Column(children: [
      screenHeader(children: [
        Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Color(0xFF2F6BFF), Color(0xFF1B4FD8)]),
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x662F6BFF), blurRadius: 18, offset: Offset(0, 8)),
                ]),
            child: const Center(
                child: Text('N',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.white))),
          ),
          const SizedBox(width: 11),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Recientes',
                style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: Colors.white)),
            Text(
                mode == 0
                    ? 'Historial real de tu teléfono'
                    : 'Historial demo · ID de llamadas',
                style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA9BDE2))),
          ]),
          const Spacer(),
          _headerBtn(
              icon: Icons.add_ic_call_rounded,
              onTap: () => showCallOverlay(context, DemoData.byId('laura'),
                  incoming: true)),
          const SizedBox(width: 9),
          _headerBtn(
              icon: Icons.dialpad_rounded, onTap: () => showDialer(context)),
        ]),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: widget.onGoSearch,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
                color: Colors.white.withOpacity(.13),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white.withOpacity(.18))),
            child: const Row(children: [
              Icon(Icons.search_rounded, size: 17, color: Color(0xFFC6D4EE)),
              SizedBox(width: 10),
              Expanded(
                  child: Text('Busca un número, nombre o @usuario',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC6D4EE)))),
              Icon(Icons.mic_rounded, size: 15, color: Color(0xFFC6D4EE)),
            ]),
          ),
        ),
        const SizedBox(height: 13),
        SizedBox(
          height: 34,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (final f in const [
              ['all', 'Todas'],
              ['missed', 'Perdidas'],
              ['recorded', 'Grabadas'],
              ['spam', 'Spam'],
              ['video', 'Vídeo'],
            ])
              GestureDetector(
                onTap: () => setState(() => filter = f[0]),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                      color: filter == f[0]
                          ? Colors.white
                          : Colors.white.withOpacity(.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white.withOpacity(.16))),
                  child: Text(f[1],
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: filter == f[0]
                              ? GekoColors.navy
                              : const Color(0xFFD5E0F5))),
                ),
              ),
          ]),
        ),
      ]),
      Expanded(
        child: mode == 0
            ? _realHistory(context)
            : ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
          _modeSelector(),
          Row(children: [
            _miniStat('3', 'PERDIDAS', GekoColors.red),
            _miniStat('12', 'BLOQUEADAS HOY', GekoColors.green),
            _miniStat('24', 'ACTUALIZADOS', GekoColors.blue),
          ]),
          const SizedBox(height: 13),
          Row(children: [
            Expanded(
              child: _demoBtn(
                  label: 'Vista de llamada + redes',
                  icon: Icons.phone_rounded,
                  dark: true,
                  onTap: () => showCallOverlay(context, DemoData.byId('laura'),
                      incoming: true)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _demoBtn(
                  label: 'Teclado',
                  icon: Icons.dialpad_rounded,
                  dark: false,
                  onTap: () => showDialer(context)),
            ),
          ]),
          for (final day in groups.keys) ...[
            sectionTitle(day),
            card(
              context,
              Column(children: [
                for (var i = 0; i < groups[day]!.length; i++)
                  _callRow(context, groups[day]![i],
                      divider: i < groups[day]!.length - 1),
              ]),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
            ),
          ],
          if (calls.isEmpty)
            card(
              context,
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                    child: Text('Sin llamadas en este filtro',
                        style: TextStyle(fontSize: 13, color: p.muted))),
              ),
            ),
        ]),
      ),
    ]);
  }

  /* ---------------- historial real del teléfono ---------------- */
  Widget _modeSelector() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(children: [
        _modeChip(0, Icons.history_rounded, 'Mi teléfono (${history.length})'),
        const SizedBox(width: 8),
        _modeChip(1, Icons.auto_awesome_rounded, 'Demo GekoCall'),
      ]),
    );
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
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 11.8,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : p.muted)),
          ]),
        ),
      ),
    );
  }

  String _fmtWhen(int? ts) {
    if (ts == null) return '';
    final d = DateTime.fromMillisecondsSinceEpoch(ts);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    if (day == today) return 'Hoy $hh:$mm';
    if (day == today.subtract(const Duration(days: 1))) return 'Ayer $hh:$mm';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} $hh:$mm';
  }

  String _typeName(CallType? t) {
    switch (t) {
      case CallType.missed:
        return 'Perdida';
      case CallType.outgoing:
        return 'Saliente';
      case CallType.incoming:
        return 'Entrante';
      case CallType.rejected:
        return 'Rechazada';
      case CallType.voicemail:
        return 'Buzón de voz';
      case CallType.answered:
        return 'Contestada';
      default:
        return 'Llamada';
    }
  }

  Widget _realHistory(BuildContext context) {
    final p = Palette.of(context);
    if (loadingHist) {
      return Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Center(
            child: CircularProgressIndicator(color: GekoColors.blue, strokeWidth: 2.5)),
      );
    }
    if (history.isEmpty) {
      return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
        _modeSelector(),
        card(
          context,
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
            child: Column(children: [
              Icon(Icons.call_rounded, size: 40, color: p.muted),
              const SizedBox(height: 12),
              Text('Sin acceso al historial de llamadas',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 6),
              Text(
                  'Concede el permiso para ver tus llamadas reales: nombre, tipo, fecha y duración.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11.5, height: 1.6, color: p.muted)),
              const SizedBox(height: 15),
              GestureDetector(
                onTap: _loadHistory,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                      color: GekoColors.navy,
                      borderRadius: BorderRadius.circular(14)),
                  child: const Text('Permitir historial de llamadas',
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
    final groups = <String, List<CallLogEntry>>{};
    for (final e in history) {
      final key = _fmtWhen(e.timestamp).split(' ').first;
      groups.putIfAbsent(key, () => []).add(e);
    }
    return ListView(padding: const EdgeInsets.fromLTRB(15, 16, 15, 30), children: [
      _modeSelector(),
      for (final day in groups.keys) ...[
        sectionTitle(day),
        card(
          context,
          Column(children: [
            for (var i = 0; i < groups[day]!.length; i++)
              _historyRow(context, groups[day]![i],
                  divider: i < groups[day]!.length - 1),
          ]),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        ),
      ],
    ]);
  }

  Widget _historyRow(BuildContext context, CallLogEntry e, {required bool divider}) {
    final p = Palette.of(context);
    final number = e.number ?? '';
    final name = (e.name == null || e.name!.trim().isEmpty)
        ? (number.isEmpty ? 'Número desconocido' : number)
        : e.name!;
    final missed =
        e.callType == CallType.missed || e.callType == CallType.rejected;
    final icon = missed
        ? Icons.phone_missed_rounded
        : e.callType == CallType.outgoing
            ? Icons.phone_forwarded_rounded
            : Icons.phone_callback_rounded;
    final iconColor = missed
        ? GekoColors.red
        : e.callType == CallType.outgoing
            ? GekoColors.blue
            : GekoColors.green;
    final dc = DeviceContact(
        id: number.isEmpty ? name : number,
        name: name,
        phones: [if (number.isNotEmpty) number]);
    final dur = e.duration ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null),
      child: Row(children: [
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, dc),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: Color(dc.colorValue), shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(dc.initials,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15.8,
                    fontWeight: FontWeight.w800)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => showDeviceContactSheet(context, dc),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13.8, fontWeight: FontWeight.w800, color: p.ink)),
              const SizedBox(height: 2),
              Row(children: [
                Icon(icon, size: 13, color: iconColor),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                      '${_typeName(e.callType)}'
                      '${dur > 0 ? ' · ${dur ~/ 60}:${(dur % 60).toString().padLeft(2, '0')} min' : ''}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.8, color: p.muted)),
                ),
              ]),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(_fmtWhen(e.timestamp), style: TextStyle(fontSize: 11, color: p.muted)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              if (number.isNotEmpty) DeviceServices.callNumber(number);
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
      ]),
    );
  }

  Widget _callRow(BuildContext context, CallEntry r, {required bool divider}) {
    final p = Palette.of(context);
    final c = DemoData.byId(r.contactId);
    final dirIcon = r.dir == 'miss'
        ? Icons.phone_missed_rounded
        : r.dir == 'in'
            ? Icons.phone_callback_rounded
            : Icons.phone_forwarded_rounded;
    final dirColor = r.dir == 'miss'
        ? GekoColors.red
        : r.dir == 'in'
            ? GekoColors.green
            : GekoColors.blue;
    final dirTxt = r.dir == 'miss'
        ? 'Perdida'
        : r.dir == 'in'
            ? 'Entrante'
            : 'Saliente';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration: BoxDecoration(
          border: divider
              ? Border(bottom: BorderSide(color: p.line))
              : null),
      child: Row(children: [
        GestureDetector(
            onTap: () => showProfileSheet(context, c), child: avatar(c, 46)),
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
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: p.ink)),
                ),
                if (c.verified)
                  const Padding(
                      padding: EdgeInsets.only(left: 5),
                      child: Icon(Icons.verified_rounded,
                          size: 13, color: GekoColors.blue)),
                if (r.spam)
                  Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: pill('SPAM', p.redSoft, GekoColors.red)),
                if (r.rec)
                  Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: pill('GRABADA', const Color(0xFFEDF1F7), p.muted)),
                if (r.blocked)
                  Padding(
                      padding: const EdgeInsets.only(left: 6),
                      child: pill('BLOQUEADA', p.greenSoft, GekoColors.green)),
              ]),
              const SizedBox(height: 2),
              Row(children: [
                Icon(dirIcon, size: 13, color: dirColor),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                      '$dirTxt · ${c.typeShort}'
                      '${r.video ? ' · Vídeo' : ''}'
                      '${r.dur != '—' ? ' · ${r.dur}' : ''}',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.8, color: p.muted)),
                ),
              ]),
              const SizedBox(height: 5),
              netsRow(c.socials, 19),
            ]),
          ),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(r.time, style: TextStyle(fontSize: 11.5, color: p.muted)),
          const SizedBox(height: 8),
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
      ]),
    );
  }

  Widget _headerBtn({required IconData icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(.12),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: Colors.white.withOpacity(.16))),
        child: Icon(icon, size: 19, color: Colors.white),
      ),
    );
  }

  Widget _miniStat(String value, String label, Color color) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
            color: Palette.of(context).card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Palette.of(context).line)),
        child: Column(children: [
          Text(value,
              style: TextStyle(
                  fontSize: 17, fontWeight: FontWeight.w800, color: color)),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(
                  fontSize: 9.2,
                  letterSpacing: .3,
                  fontWeight: FontWeight.w700,
                  color: Palette.of(context).muted)),
        ]),
      ),
    );
  }

  Widget _demoBtn(
      {required String label,
      required IconData icon,
      required bool dark,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
            gradient: dark ? GekoColors.heroGradient : null,
            color: dark ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: dark ? null : Border.all(color: Palette.of(context).line)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: dark ? Colors.white : GekoColors.navy),
            const SizedBox(width: 7),
            Flexible(
              child: Text(label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 11.3,
                      fontWeight: FontWeight.w800,
                      color: dark ? Colors.white : GekoColors.navy)),
            ),
          ],
        ),
      ),
    );
  }
}
