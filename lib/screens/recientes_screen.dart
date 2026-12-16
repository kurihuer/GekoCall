import 'package:flutter/material.dart';

import '../services/device_services.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

/// Historial REAL de llamadas del teléfono.
class RecientesScreen extends StatefulWidget {
  final VoidCallback onGoSearch;
  final bool active;
  const RecientesScreen({
    super.key,
    required this.onGoSearch,
    this.active = false,
  });

  @override
  State<RecientesScreen> createState() => _RecientesScreenState();
}

class _RecientesScreenState extends State<RecientesScreen>
    with WidgetsBindingObserver {
  String filter = 'all';
  bool loading = true;
  bool hasPermission = false;
  bool _asked = false;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant RecientesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && widget.active) _load();
  }

  Future<void> _load({bool ask = false}) async {
    if (!mounted) return;
    setState(() => loading = true);
    var granted = await DeviceServices.hasCallLogPermission();
    if (!granted && (ask || !_asked)) {
      _asked = true;
      granted = await DeviceServices.requestCallLogPermission();
    }
    final entries = granted
        ? await DeviceServices.loadCallHistory()
        : <Map<String, dynamic>>[];
    if (!mounted) return;
    setState(() {
      hasPermission = granted;
      history = entries;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final calls = history.where((e) {
      final t = (e['type'] as num?)?.toInt() ?? 0;
      switch (filter) {
        case 'missed':
          return t == 3 || t == 5;
        case 'incoming':
          return t == 1 || t == 6;
        case 'outgoing':
          return t == 2;
        default:
          return true;
      }
    }).toList();

    final groups = <String, List<Map<String, dynamic>>>{};
    for (final e in calls) {
      final key = _fmtWhen((e['time'] as num?)?.toInt()).split(' ').first;
      groups.putIfAbsent(key, () => []).add(e);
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
                child: Text('G',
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
            Text('Historial real de tu teléfono',
                style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFA9BDE2))),
          ]),
          const Spacer(),
          _headerBtn(
              icon: Icons.dialpad_rounded, onTap: () => showDialer(context)),
          const SizedBox(width: 9),
          _headerBtn(
              icon: Icons.refresh_rounded, onTap: () => _load(ask: true)),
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
                  child: Text('Busca un contacto o número',
                      style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFC6D4EE)))),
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
              ['incoming', 'Entrantes'],
              ['outgoing', 'Salientes'],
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
        child: loading
            ? Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                    child: CircularProgressIndicator(
                        color: GekoColors.blue, strokeWidth: 2.5)),
              )
            : !hasPermission
                ? _permissionCard(context, p)
                : history.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
                        children: [
                          card(
                            context,
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 24, horizontal: 8),
                              child: Column(children: [
                                Icon(Icons.call_rounded,
                                    size: 38, color: p.muted),
                                const SizedBox(height: 10),
                                Text('Todavía no hay llamadas',
                                    style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: p.ink)),
                                const SizedBox(height: 5),
                                Text(
                                    'Cuando hagas o recibas una llamada aparecerá aquí.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                        fontSize: 11.5, color: p.muted)),
                              ]),
                            ),
                          ),
                        ],
                      )
                    : RefreshIndicator(
                        onRefresh: () => _load(),
                        child: ListView(
                    padding: const EdgeInsets.fromLTRB(15, 16, 15, 30),
                    children: [
                      for (final day in groups.keys) ...[
                        sectionTitle(day),
                        card(
                          context,
                          Column(children: [
                            for (var i = 0; i < groups[day]!.length; i++)
                              _row(context, groups[day]![i],
                                  divider: i < groups[day]!.length - 1),
                          ]),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 5),
                        ),
                      ],
                      if (calls.isEmpty)
                        card(
                          context,
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                                child: Text('Sin llamadas en este filtro',
                                    style: TextStyle(
                                        fontSize: 13, color: p.muted))),
                          ),
                        ),
                    ],
                  ),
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
            Icon(Icons.call_rounded, size: 40, color: p.muted),
            const SizedBox(height: 12),
            Text('Sin acceso al historial de llamadas',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 6),
            Text(
                'Concede el permiso para ver tus llamadas reales: quién llamó, cuándo y cuánto duró.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11.5, height: 1.6, color: p.muted)),
            const SizedBox(height: 15),
            GestureDetector(
              onTap: () => _load(ask: true),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                    color: GekoColors.navy, borderRadius: BorderRadius.circular(14)),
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

  Widget _row(BuildContext context, Map<String, dynamic> e, {required bool divider}) {
    final p = Palette.of(context);
    final number = (e['number'] as String?) ?? '';
    final rawName = (e['name'] as String?)?.trim() ?? '';
    final name = rawName.isEmpty
        ? (number.isEmpty ? 'Número desconocido' : number)
        : rawName;
    final t = (e['type'] as num?)?.toInt() ?? 0;
    final missed = t == 3 || t == 5;
    final icon = missed
        ? Icons.phone_missed_rounded
        : t == 2
            ? Icons.phone_forwarded_rounded
            : Icons.phone_callback_rounded;
    final iconColor = missed
        ? GekoColors.red
        : t == 2
            ? GekoColors.blue
            : GekoColors.green;
    final dc = DeviceContact(
        id: number.isEmpty ? name : number,
        name: name,
        phones: [if (number.isNotEmpty) number]);
    final dur = (e['duration'] as num?)?.toInt() ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 3),
      decoration: BoxDecoration(
          border: divider ? Border(bottom: BorderSide(color: p.line)) : null),
      child: Row(children: [
        GestureDetector(
          onTap: () => showDeviceContactSheet(context, dc),
          child: initialsAvatar(name, dc.colorValue, 44),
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
                      '${_typeName(t)}'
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
          Text(_fmtWhen((e['time'] as num?)?.toInt()),
              style: TextStyle(fontSize: 11, color: p.muted)),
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

  String _typeName(int t) {
    switch (t) {
      case 3:
        return 'Perdida';
      case 2:
        return 'Saliente';
      case 1:
        return 'Entrante';
      case 5:
        return 'Rechazada';
      case 4:
        return 'Buzón de voz';
      case 6:
        return 'Contestada';
      default:
        return 'Llamada';
    }
  }
}
