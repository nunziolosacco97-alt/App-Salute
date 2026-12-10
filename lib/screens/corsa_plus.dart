import 'package:flutter/material.dart';

import '../data/records.dart';
import '../data/store.dart';
import '../platform/gps_here.dart';
import '../theme.dart';
import 'corsa.dart';
import 'home.dart';

// ------------------------------------------------------------ piccoli pezzi
Widget _btn(
  String t,
  VoidCallback? onTap, {
  bool dark = true,
  IconData? icon,
}) => GestureDetector(
  onTap: onTap,
  child: Opacity(
    opacity: onTap == null ? .4 : 1,
    child: Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      decoration: BoxDecoration(
        color: dark ? C.dark : C.chip,
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(t, style: outfit(15, color: dark ? Colors.white : C.ink)),
          if (icon != null) ...[
            const SizedBox(width: 10),
            Icon(icon, size: 18, color: dark ? Colors.white : C.ink),
          ],
        ],
      ),
    ),
  ),
);

class _Chips extends StatelessWidget {
  final List<String> items;
  final int active;
  final ValueChanged<int> onTap;
  const _Chips(this.items, this.active, this.onTap);
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < items.length; i++)
        GestureDetector(
          onTap: () => onTap(i),
          child: Tag(items[i], dark: i == active),
        ),
    ],
  );
}

class _Stepper extends StatelessWidget {
  final String name, value;
  final VoidCallback minus, plus;
  const _Stepper(this.name, this.value, this.minus, this.plus);
  Widget _b(IconData i, VoidCallback f) => GestureDetector(
    onTap: f,
    child: Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
      child: Icon(i, size: 18),
    ),
  );
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(name, style: outfit(15))),
        _b(Icons.remove, minus),
        SizedBox(
          width: 92,
          child: Center(child: Text(value, style: ndot(22))),
        ),
        _b(Icons.add, plus),
      ],
    ),
  );
}

InputDecoration _dec(String hint) => InputDecoration(
  hintText: hint,
  filled: true,
  fillColor: C.glass,
  contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: const BorderSide(color: C.line),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(20),
    borderSide: const BorderSide(color: C.line),
  ),
);

String _pace(double minKm) => '${fmtPace(minKm)}/km';

String _delta(int sec) => '${sec < 0 ? '−' : '+'}${fmtDur(sec.abs())}';

// ================================================================== RECORD
class RecordPage extends StatefulWidget {
  const RecordPage({super.key});
  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  int range = 0;

  DateTime? get _since {
    final n = DateTime.now();
    return switch (range) {
      1 => DateTime(n.year),
      2 => n.subtract(const Duration(days: 90)),
      _ => null,
    };
  }

  void _show(RecDist d, List<Effort> top) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: C.top,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label('I TUOI 3 MIGLIORI · ${d.name.toUpperCase()}', ls: 1.4),
            const SizedBox(height: 12),
            for (var i = 0; i < top.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0 ? C.accent : C.chip,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: outfit(
                          12,
                          color: i == 0 ? Colors.white : C.ink,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${fmtShort(top[i].run.at)} · ${_pace(top[i].paceMinKm(d.meters))}',
                        style: outfit(14, color: C.mute),
                      ),
                    ),
                    Text(fmtDur(top[i].seconds), style: ndot(24)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'RECORD',
      right: 'CORSA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(
        alignment: Alignment.centerLeft,
        child: startRunButton(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final since = _since;
          final tops = [
            for (final d in recordDistances)
              topEfforts(store.runs, d.meters, since: since),
          ];
          final heroIdx = () {
            if (tops[2].isNotEmpty) return 2;
            return tops.indexWhere((t) => t.isNotEmpty);
          }();
          final week = DateTime.now().subtract(const Duration(days: 7));
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              pageTitle('Record\npersonali', size: 40),
              const SizedBox(height: 14),
              _Chips(
                const ['Sempre', 'Quest’anno', 'Ultimi 90 giorni'],
                range,
                (i) => setState(() => range = i),
              ),
              const SizedBox(height: 16),
              if (heroIdx >= 0)
                Container(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  decoration: BoxDecoration(
                    color: C.dark,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Miglior ${recordDistances[heroIdx].name} · ${fmtShort(tops[heroIdx].first.run.at)}',
                            style: outfit(12, color: Colors.white70),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            fmtDur(tops[heroIdx].first.seconds),
                            style: ndot(46, color: Colors.white),
                          ),
                        ],
                      ),
                      if (tops[heroIdx].length > 1)
                        Text(
                          '${_delta(tops[heroIdx].first.seconds - tops[heroIdx][1].seconds)} sul precedente',
                          style: outfit(12, color: Colors.white70),
                        ),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
              Glass(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    for (var i = 0; i < recordDistances.length; i++)
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: tops[i].isEmpty
                            ? null
                            : () => _show(recordDistances[i], tops[i]),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          decoration: BoxDecoration(
                            border: i == 0
                                ? null
                                : const Border(top: BorderSide(color: C.line)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          recordDistances[i].name,
                                          style: outfit(15),
                                        ),
                                        if (tops[i].isNotEmpty &&
                                            tops[i].first.run.at.isAfter(
                                              week,
                                            )) ...[
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: C.accent,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Text(
                                              'Nuovo',
                                              style: outfit(
                                                10,
                                                color: Colors.white,
                                                w: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tops[i].isEmpty
                                          ? 'nessuna corsa'
                                          : '${_pace(tops[i].first.paceMinKm(recordDistances[i].meters))} · ${fmtShort(tops[i].first.run.at)}',
                                      style: outfit(12, color: C.mute),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                tops[i].isEmpty
                                    ? '—'
                                    : fmtDur(tops[i].first.seconds),
                                style: ndot(22),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tocca una distanza per vedere i tuoi 3 migliori tempi. Il '
                'miglior tempo su un tratto (es. 5 km dentro una corsa più '
                'lunga) conta solo per le corse registrate con l’app.',
                style: outfit(11, color: C.mute, h: 1.4),
              ),
              const SizedBox(height: 14),
              runTabs(context, 'Record'),
            ],
          );
        },
      ),
    ),
  );
}

// =================================================================== ZONE
class ZonePage extends StatelessWidget {
  const ZonePage({super.key});

  String _distName(int m) => recordDistances
      .firstWhere(
        (d) => d.meters.round() == m,
        orElse: () => RecDist('${(m / 1000).toStringAsFixed(1)} km', m * 1.0),
      )
      .name;

  Widget _zone(BuildContext context, Zone z) {
    final tops = topEfforts(store.runs, z.distM.toDouble(), zone: z);
    final n = runsInZone(store.runs, z);
    final last = store.runs
        .where(
          (r) =>
              r.track != null &&
              r.track!.isNotEmpty &&
              inZone(z, r.track!.first.lat, r.track!.first.lon),
        )
        .map((r) => r.at)
        .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
    return GestureDetector(
      onTap: () => goTo(context, NuovaZonaPage(edit: z)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
        decoration: BoxDecoration(
          color: C.glass,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        z.name,
                        style: outfit(17, w: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        n == 0
                            ? 'nessuna corsa ancora'
                            : '$n corse · ultima ${fmtShort(last!)}',
                        style: outfit(12, color: C.mute),
                      ),
                    ],
                  ),
                ),
                label(_distName(z.distM).toUpperCase(), ls: 1.2),
              ],
            ),
            const SizedBox(height: 8),
            if (tops.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  'Nessun tempo su ${_distName(z.distM)} partendo da qui. '
                  'Registra una corsa con l’app.',
                  style: outfit(12, color: C.mute, h: 1.4),
                ),
              ),
            for (var i = 0; i < tops.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == 0 ? C.accent : C.chip,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${i + 1}',
                        style: outfit(
                          11,
                          color: i == 0 ? Colors.white : C.ink,
                          w: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        fmtShort(tops[i].run.at),
                        style: outfit(13, color: C.mute),
                      ),
                    ),
                    Text(fmtDur(tops[i].seconds), style: ndot(20)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'ZONE',
      right: 'CORSA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(
        alignment: Alignment.centerLeft,
        child: _btn(
          'Nuova zona',
          () => goTo(context, const NuovaZonaPage()),
          icon: Icons.add,
        ),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) => ListView(
          padding: EdgeInsets.zero,
          children: [
            pageTitle('Le tue\nzone', size: 40),
            const SizedBox(height: 16),
            if (store.zones.isEmpty)
              Text(
                'Una zona è un posto che chiami tu, per esempio “Piazza '
                'd’Armi”. Quando ci sei, premi “Nuova zona” e “Salva qui”: '
                'l’app terrà i tuoi migliori tempi partendo da lì.',
                style: outfit(13, color: C.mute, h: 1.45),
              ),
            for (final z in store.zones) _zone(context, z),
            const SizedBox(height: 6),
            runTabs(context, 'Zone'),
          ],
        ),
      ),
    ),
  );
}

class NuovaZonaPage extends StatefulWidget {
  final Zone? edit;
  const NuovaZonaPage({super.key, this.edit});
  @override
  State<NuovaZonaPage> createState() => _NuovaZonaState();
}

class _NuovaZonaState extends State<NuovaZonaPage> {
  late final name = TextEditingController(text: widget.edit?.name ?? '');
  late double? lat = widget.edit?.lat, lon = widget.edit?.lon;
  late int radius = (widget.edit?.radius ?? 300).round();
  late int distM = widget.edit?.distM ?? 5000;
  double? acc;
  String? error;
  bool busy = false;

  static const _dists = [1000, 5000, 10000, 21098];

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> _here() async {
    setState(() {
      busy = true;
      error = null;
    });
    final p = await positionHere();
    if (!mounted) return;
    setState(() {
      busy = false;
      if (p.error != null) {
        error = p.error;
      } else {
        lat = p.lat;
        lon = p.lon;
        acc = p.accuracy;
      }
    });
  }

  void _save() {
    final n = name.text.trim();
    if (n.isEmpty || lat == null) return;
    store.saveZone(
      Zone(
        widget.edit?.id ?? 'z${DateTime.now().millisecondsSinceEpoch}',
        n,
        lat!,
        lon!,
        radius.toDouble(),
        distM: distM,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: widget.edit == null ? 'NUOVA ZONA' : 'MODIFICA ZONA',
      right: 'ZONE',
      action: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _btn(
            'Salva zona',
            name.text.trim().isEmpty || lat == null ? null : _save,
            icon: Icons.check,
          ),
          if (widget.edit != null) ...[
            const SizedBox(width: 10),
            _btn('Elimina', () {
              store.deleteZone(widget.edit!.id);
              Navigator.of(context).pop();
            }, dark: false),
          ],
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          pageTitle('Nuova\nzona', size: 40),
          const SizedBox(height: 18),
          label('NOME'),
          const SizedBox(height: 6),
          TextField(
            controller: name,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            style: outfit(17),
            decoration: _dec('Piazza d’Armi, Torino'),
          ),
          const SizedBox(height: 16),
          Glass(
            child: Row(
              children: [
                DotRing(
                  size: 96,
                  fraction: 1,
                  count: 32,
                  dot: 2,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: lat == null ? C.track : C.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label('POSIZIONE'),
                      const SizedBox(height: 4),
                      Text(
                        lat == null
                            ? 'Non ancora salvata'
                            : '${lat!.toStringAsFixed(4)} · ${lon!.toStringAsFixed(4)}',
                        style: outfit(15),
                      ),
                      if (acc != null)
                        Text(
                          'precisione ${acc!.round()} m',
                          style: outfit(12, color: C.mute),
                        ),
                      if (error != null)
                        Text(error!, style: outfit(12, color: C.bad)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: _btn(
              busy ? 'Cerco il GPS…' : 'Salva qui (GPS)',
              busy ? null : _here,
              dark: false,
              icon: Icons.my_location,
            ),
          ),
          const SizedBox(height: 10),
          _Stepper(
            'Raggio',
            '$radius m',
            () => setState(() => radius = (radius - 50).clamp(50, 2000)),
            () => setState(() => radius = (radius + 50).clamp(50, 2000)),
          ),
          const SizedBox(height: 8),
          label('DISTANZA DEI RECORD'),
          const SizedBox(height: 8),
          _Chips(
            const ['1 km', '5 km', '10 km', '21,1 km'],
            _dists.indexOf(distM).clamp(0, 3),
            (i) => setState(() => distM = _dists[i]),
          ),
          const SizedBox(height: 12),
          Text(
            'Contano le corse registrate con l’app che partono da questa '
            'zona. I record della zona sono i tuoi migliori tempi su questa '
            'distanza.',
            style: outfit(12, color: C.mute, h: 1.4),
          ),
        ],
      ),
    ),
  );
}

// ==================================================================== GARE
class GarePage extends StatelessWidget {
  const GarePage({super.key});

  Widget _row(BuildContext context, Race r, {bool past = false}) {
    final d = r.daysLeft(DateTime.now());
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => goTo(
        context,
        past && !r.hasResult ? RisultatoGaraPage(r) : NuovaGaraPage(edit: r),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: C.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.name, style: outfit(15)),
                  const SizedBox(height: 2),
                  Text(
                    '${fmtShort(r.date)} · ${r.km.toStringAsFixed(r.km == r.km.roundToDouble() ? 0 : 1)} km'
                    '${r.hasResult ? '' : (past ? ' · inserisci il risultato' : ' · tra $d giorni')}',
                    style: outfit(12, color: C.mute),
                  ),
                ],
              ),
            ),
            if (r.hasResult) Text(fmtDur(r.resultSec!), style: ndot(20)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'GARE',
      right: 'CORSA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Row(
        children: [
          _btn(
            'Nuova gara',
            () => goTo(context, const NuovaGaraPage()),
            icon: Icons.add,
          ),
          const SizedBox(width: 10),
          startRunButton(context),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final now = DateTime.now();
          final next = store.nextRace;
          final upcoming = [
            for (final r in store.races)
              if (!r.hasResult && r.daysLeft(now) >= 0 && r != next) r,
          ];
          final past = [
            for (final r in store.races.reversed)
              if (r.hasResult || r.daysLeft(now) < 0) r,
          ];
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              pageTitle('Le tue\ngare', size: 40),
              const SizedBox(height: 16),
              if (next != null)
                GestureDetector(
                  onTap: () => goTo(context, NuovaGaraPage(edit: next)),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: C.dark,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${next.name} · ${next.km.toStringAsFixed(next.km == next.km.roundToDouble() ? 0 : 1)} km',
                              style: outfit(12, color: Colors.white70),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${next.daysLeft(now)}',
                              style: ndot(64, color: Colors.white),
                            ),
                            Text(
                              next.daysLeft(now) == 1
                                  ? 'giorno · ${fmtShort(next.date)}'
                                  : 'giorni · ${fmtShort(next.date)}',
                              style: outfit(12, color: Colors.white70),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            if (next.goalSec != null) ...[
                              Text(
                                'Obiettivo',
                                style: outfit(12, color: Colors.white70),
                              ),
                              Text(
                                fmtDur(next.goalSec!),
                                style: outfit(
                                  18,
                                  color: Colors.white,
                                  w: FontWeight.w600,
                                ),
                              ),
                            ],
                            if (next.bib.isNotEmpty)
                              Text(
                                'Pettorale ${next.bib}',
                                style: outfit(12, color: Colors.white70),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  store.races.isEmpty
                      ? 'Nessuna gara in programma. Aggiungine una con “Nuova gara”: avrai il conto alla rovescia e un promemoria.'
                      : 'Nessuna gara in programma.',
                  style: outfit(13, color: C.mute, h: 1.45),
                ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: 18),
                label('PROSSIME', ls: 1.4),
                const SizedBox(height: 4),
                for (final r in upcoming) _row(context, r),
              ],
              if (past.isNotEmpty) ...[
                const SizedBox(height: 18),
                label('PASSATE', ls: 1.4),
                const SizedBox(height: 4),
                for (final r in past) _row(context, r, past: true),
              ],
              const SizedBox(height: 16),
              runTabs(context, 'Gare'),
            ],
          );
        },
      ),
    ),
  );
}

/// "1:45:00", "52:10" o "45" (minuti) → secondi; null se non valido.
int? parseTime(String t) {
  final p = t.trim().split(':');
  if (p.isEmpty || p.length > 3 || p.any((e) => int.tryParse(e) == null)) {
    return null;
  }
  final n = p.map(int.parse).toList();
  if (n.any((e) => e < 0)) return null;
  if (n.length == 1) return n[0] * 60;
  if (n.length == 2) return n[0] * 60 + n[1];
  return n[0] * 3600 + n[1] * 60 + n[2];
}

class NuovaGaraPage extends StatefulWidget {
  final Race? edit;
  const NuovaGaraPage({super.key, this.edit});
  @override
  State<NuovaGaraPage> createState() => _NuovaGaraState();
}

class _NuovaGaraState extends State<NuovaGaraPage> {
  late final name = TextEditingController(text: widget.edit?.name ?? '');
  late final place = TextEditingController(text: widget.edit?.place ?? '');
  late final bib = TextEditingController(text: widget.edit?.bib ?? '');
  late final cost = TextEditingController(
    text: (widget.edit?.cost ?? 0) == 0
        ? ''
        : widget.edit!.cost.toStringAsFixed(0),
  );
  late DateTime date =
      widget.edit?.date ?? DateTime.now().add(const Duration(days: 30));
  late double km = widget.edit?.km ?? 10;
  late int goalMin = ((widget.edit?.goalSec ?? 0) / 60).round();
  late bool remind = widget.edit?.remind ?? true;

  static const _kms = [5.0, 10.0, 21.1, 42.2];

  @override
  void dispose() {
    name.dispose();
    place.dispose();
    bib.dispose();
    cost.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => date = d);
  }

  void _save() {
    final n = name.text.trim();
    if (n.isEmpty) return;
    final old = widget.edit;
    store.saveRace(
      Race(
        old?.id ?? 'g${DateTime.now().millisecondsSinceEpoch}',
        n,
        date,
        km,
        place: place.text.trim(),
        bib: bib.text.trim(),
        cost: double.tryParse(cost.text.replaceAll(',', '.')) ?? 0,
        goalSec: goalMin > 0 ? goalMin * 60 : null,
        remind: remind,
        resultSec: old?.resultSec,
        resultPos: old?.resultPos,
        resultTotal: old?.resultTotal,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: widget.edit == null ? 'NUOVA GARA' : 'MODIFICA GARA',
      right: 'GARE',
      action: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _btn(
            'Salva gara',
            name.text.trim().isEmpty ? null : _save,
            icon: Icons.check,
          ),
          if (widget.edit != null) ...[
            const SizedBox(width: 10),
            _btn('Elimina', () {
              store.deleteRace(widget.edit!.id);
              Navigator.of(context).pop();
            }, dark: false),
          ],
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          pageTitle(
            widget.edit == null ? 'Nuova\ngara' : 'Modifica\ngara',
            size: 40,
          ),
          const SizedBox(height: 18),
          label('NOME'),
          const SizedBox(height: 6),
          TextField(
            controller: name,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            style: outfit(17),
            decoration: _dec('Mezza di Torino'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: _pick,
                  child: Glass(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        label('DATA'),
                        const SizedBox(height: 4),
                        Text(
                          '${date.day} ${fmtShort(date).split(' ')[1]} ${date.year}',
                          style: outfit(16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: place,
                  textCapitalization: TextCapitalization.sentences,
                  style: outfit(16),
                  decoration: _dec('Luogo'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          label('DISTANZA'),
          const SizedBox(height: 8),
          _Chips(
            const ['5 km', '10 km', '21,1 km', '42,2 km', 'Altra'],
            _kms.indexOf(km) >= 0 ? _kms.indexOf(km) : 4,
            (i) =>
                setState(() => km = i < 4 ? _kms[i] : (km == 21.1 ? 15 : km)),
          ),
          if (_kms.indexOf(km) < 0)
            _Stepper(
              'Distanza',
              '${km.toStringAsFixed(1)} km',
              () => setState(() => km = (km - .5).clamp(.5, 200)),
              () => setState(() => km = (km + .5).clamp(.5, 200)),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: bib,
                  style: outfit(16),
                  decoration: _dec('Pettorale'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: cost,
                  keyboardType: TextInputType.number,
                  style: outfit(16),
                  decoration: _dec('Costo €'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _Stepper(
            'Tempo obiettivo',
            goalMin == 0 ? 'nessuno' : fmtDur(goalMin * 60),
            () => setState(() => goalMin = (goalMin - 1).clamp(0, 600)),
            () => setState(
              () => goalMin = goalMin == 0 ? (km * 5.5).round() : goalMin + 1,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: remind,
            onChanged: (v) => setState(() => remind = v),
            title: Text('Promemoria', style: outfit(15)),
            subtitle: Text(
              'Una settimana prima, il giorno prima e la mattina della gara',
              style: outfit(12, color: C.mute),
            ),
          ),
        ],
      ),
    ),
  );
}

class RisultatoGaraPage extends StatefulWidget {
  final Race race;
  const RisultatoGaraPage(this.race, {super.key});
  @override
  State<RisultatoGaraPage> createState() => _RisultatoGaraState();
}

class _RisultatoGaraState extends State<RisultatoGaraPage> {
  late final time = TextEditingController(
    text: widget.race.resultSec == null ? '' : fmtDur(widget.race.resultSec!),
  );
  late final pos = TextEditingController(
    text: widget.race.resultPos?.toString() ?? '',
  );
  late final tot = TextEditingController(
    text: widget.race.resultTotal?.toString() ?? '',
  );

  @override
  void dispose() {
    time.dispose();
    pos.dispose();
    tot.dispose();
    super.dispose();
  }

  int? get _sec => parseTime(time.text);

  void _save() {
    final s = _sec;
    if (s == null || s <= 0) return;
    final r = widget.race;
    store.saveRace(
      r.withResult(s, int.tryParse(pos.text), int.tryParse(tot.text)),
    );
    // La gara conta come una corsa: entra nei record e nei riepiloghi.
    store.addRun(
      RunEntry(
        DateTime(r.date.year, r.date.month, r.date.day, 9),
        r.km,
        s,
        null,
        'Gara · ${r.name}',
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.race;
    final s = _sec;
    final meters = r.km * 1000;
    final best = topEfforts(store.runs, meters, n: 1);
    final isRecord =
        s != null &&
        recordDistances.any((d) => (d.meters - meters).abs() < 100) &&
        (best.isEmpty || s < best.first.seconds);
    return Scaffold(
      body: PhonePage(
        title: 'RISULTATO',
        right: r.name.toUpperCase(),
        action: Align(
          alignment: Alignment.centerLeft,
          child: _btn(
            'Salva risultato',
            s == null || s <= 0 ? null : _save,
            icon: Icons.check,
          ),
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            pageTitle('Com’è\nandata?', size: 40),
            const SizedBox(height: 6),
            Text(
              '${fmtShort(r.date)} · ${r.km.toStringAsFixed(r.km == r.km.roundToDouble() ? 0 : 1)} km',
              style: outfit(12, color: C.mute),
            ),
            const SizedBox(height: 18),
            label('TEMPO UFFICIALE (ORE:MIN:SEC)'),
            const SizedBox(height: 6),
            TextField(
              controller: time,
              onChanged: (_) => setState(() {}),
              keyboardType: TextInputType.datetime,
              style: ndot(30),
              decoration: _dec('1:48:32'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: pos,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    style: outfit(16),
                    decoration: _dec('Posizione'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: tot,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    style: outfit(16),
                    decoration: _dec('Arrivati'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (s != null && s > 0)
              StatRow([
                if (r.goalSec != null)
                  ('Dall’obiettivo', _delta(s - r.goalSec!)),
                ('Passo', fmtPace(s / 60 / r.km)),
                ('Velocità', '${(r.km / (s / 3600)).toStringAsFixed(1)} km/h'),
              ], valueSize: 17),
            if (isRecord) ...[
              const SizedBox(height: 14),
              Glass(
                ring: C.accent,
                child: Row(
                  children: [
                    const Icon(Icons.emoji_events_outlined, color: C.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'È il tuo miglior tempo su questa distanza.',
                        style: outfit(14),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ================================================================ RIEPILOGO
class RiepilogoCorsaPage extends StatefulWidget {
  const RiepilogoCorsaPage({super.key});
  @override
  State<RiepilogoCorsaPage> createState() => _RiepilogoCorsaState();
}

class _RiepilogoCorsaState extends State<RiepilogoCorsaPage> {
  Period period = Period.settimana;

  Widget _tile(String k, String v, String u) => Expanded(
    child: Glass(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k, style: outfit(12, color: C.mute)),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(child: Text(v, style: ndot(28))),
              const SizedBox(width: 4),
              Text(u, style: outfit(12, color: C.mute)),
            ],
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'RIEPILOGO',
      right: 'CORSA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(
        alignment: Alignment.centerLeft,
        child: startRunButton(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (_, __) {
          final now = DateTime.now();
          final cur = summarize(runsIn(store.runs, periodRange(period, now)));
          final prev = summarize(
            runsIn(store.runs, periodRange(period, now, back: 1)),
          );
          final (vals, labels) = kmBars(store.runs, period, now);
          final peak = vals.fold<double>(0, (a, b) => a > b ? a : b);
          final trend = paceTrend(store.runs, period, now);
          final fastest = trend
              .where((p) => p > 0)
              .fold<double>(0, (a, b) => a == 0 || b < a ? b : a);
          final firstTrend = trend.firstWhere((p) => p > 0, orElse: () => 0);
          final lastTrend = trend.lastWhere((p) => p > 0, orElse: () => 0);
          final dKm = cur.km - prev.km;
          const names = {
            Period.settimana: 'scorsa settimana',
            Period.mese: 'scorso mese',
            Period.anno: 'scorso anno',
          };
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              pageTitle('Il tuo\nandamento', size: 40),
              const SizedBox(height: 14),
              _Chips(
                const ['Settimana', 'Mese', 'Anno'],
                period.index,
                (i) => setState(() => period = Period.values[i]),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _tile('Distanza', cur.km.toStringAsFixed(1), 'km'),
                  const SizedBox(width: 10),
                  _tile(
                    'Uscite',
                    '${cur.runs}',
                    cur.runs == 1 ? 'corsa' : 'corse',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _tile(
                    'Passo medio',
                    cur.runs == 0 ? '—' : fmtPace(cur.paceMinKm),
                    '/km',
                  ),
                  const SizedBox(width: 10),
                  _tile(
                    'Velocità media',
                    cur.runs == 0 ? '—' : cur.speedKmh.toStringAsFixed(1),
                    'km/h',
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  label(
                    period == Period.anno
                        ? 'KM PER MESE'
                        : (period == Period.mese
                              ? 'KM PER SETTIMANA'
                              : 'KM PER GIORNO'),
                    ls: 1.3,
                  ),
                  if (prev.runs > 0)
                    Text(
                      '${dKm >= 0 ? '+' : '−'}${dKm.abs().toStringAsFixed(1)} km sulla ${names[period]}',
                      style: outfit(11, color: C.accent),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Bars(
                [for (final v in vals) peak == 0 ? 0.0 : v / peak],
                labels,
                height: 100,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  label(
                    period == Period.settimana
                        ? 'PASSO, ULTIME 6 SETTIMANE'
                        : 'PASSO, ULTIMI 6 MESI',
                    ls: 1.3,
                  ),
                  if (firstTrend > 0 &&
                      lastTrend > 0 &&
                      firstTrend != lastTrend)
                    Text(
                      '${lastTrend < firstTrend ? '−' : '+'}${fmtPace((lastTrend - firstTrend).abs()).replaceAll('"', '″')}/km',
                      style: outfit(11, color: C.accent),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Bars(
                // più alto = più veloce
                [for (final p in trend) p <= 0 ? 0.0 : fastest / p],
                [for (var i = 0; i < trend.length; i++) '${i + 1}'],
                height: 80,
                highlight: trend.length - 1,
              ),
              const SizedBox(height: 14),
              Text(
                cur.runs == 0
                    ? 'Nessuna corsa in questo periodo.'
                    : 'Media per uscita ${cur.kmPerRun.toStringAsFixed(1)} km · '
                          'tempo totale ${fmtDur(cur.seconds)} · '
                          'più lunga ${cur.longest.toStringAsFixed(1)} km',
                style: outfit(12, color: C.mute, h: 1.4),
              ),
              const SizedBox(height: 14),
              runTabs(context, 'Riepilogo'),
            ],
          );
        },
      ),
    ),
  );
}
