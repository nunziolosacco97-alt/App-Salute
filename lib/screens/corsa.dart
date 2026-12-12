import 'dart:async';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../platform/run_tracker.dart';
import '../theme.dart';
import '../data/records.dart';
import 'corsa_plus.dart';

void goTo(BuildContext c, Widget w) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

Widget pageTitle(String t, {double size = 44}) => Padding(
  padding: const EdgeInsets.only(top: 24),
  child: Text(t, style: outfit(size, w: FontWeight.w300, ls: -.4, h: 1.1)),
);

Widget startRunButton(BuildContext c) => GestureDetector(
  onTap: () => goTo(c, const InCorsoPage()),
  child: Container(
    height: 40,
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: C.dark,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.directions_run, size: 18, color: Colors.white),
        const SizedBox(width: 8),
        Text('Inizia corsa', style: outfit(13, color: Colors.white)),
      ],
    ),
  ),
);

Widget runTabs(BuildContext c, String active) => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    children: [
      for (final (n, w) in [
        ('Gare', const GarePage()),
        ('Storico', const StoricoPage()),
        ('Record', const RecordPage()),
        ('Zone', const ZonePage()),
        ('Riepilogo', const RiepilogoCorsaPage()),
        ('Settimana', const PianoPage()),
      ]) ...[
        GestureDetector(
          onTap: n == active
              ? null
              : () =>
                    Navigator.of(c)
                        .pushReplacement(MaterialPageRoute(builder: (_) => w)),
          child: Tag(n, dark: n == active),
        ),
        const SizedBox(width: 6),
      ],
    ],
  ),
);

// ----------------------------------------------------------------- PIANO
class PianoPage extends StatelessWidget {
  const PianoPage({super.key});
  Widget _status(String s) {
    switch (s) {
      case 'done':
        return _circle(
          C.chip,
          const Icon(Icons.check, size: 16, color: C.accent),
        );
      case 'today':
        return _circle(
          C.dark,
          const Icon(Icons.arrow_forward, size: 14, color: Colors.white),
        );
      case 'race':
        return _circle(
          C.accent,
          const Icon(Icons.check, size: 14, color: Colors.white),
        );
      default:
        return Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: C.line),
          ),
        );
    }
  }

  Widget _circle(Color c, Widget i) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(color: c, shape: BoxShape.circle),
    child: i,
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'PIANO',
      right: 'SETTIMANA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(
        alignment: Alignment.centerLeft,
        child: startRunButton(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final next = store.nextRace;
          final days = [
            for (var i = 0; i < 7; i++) today.subtract(Duration(days: i)),
          ];
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              pageTitle('La tua\nsettimana'),
              const SizedBox(height: 8),
              Text(
                next == null
                    ? 'Quello che hai corso negli ultimi 7 giorni.'
                    : 'Prossima gara: ${next.name}, tra ${next.daysLeft(now)} giorni.',
                style: outfit(12, color: C.mute, h: 1.4),
              ),
              for (final d in days)
                Builder(
                  builder: (_) {
                    final runs = [
                      for (final r in store.runs)
                        if (r.at.year == d.year &&
                            r.at.month == d.month &&
                            r.at.day == d.day)
                          r,
                    ];
                    final km = runs.fold<double>(0, (a, r) => a + r.km);
                    final sec = runs.fold<int>(0, (a, r) => a + r.seconds);
                    final isToday = d == today;
                    final st = runs.isNotEmpty
                        ? 'done'
                        : (isToday ? 'today' : 'todo');
                    return Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Glass(
                        radius: 18,
                        ring: isToday ? C.accent : null,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 56,
                              child: Text(
                                fmtShort(d),
                                style: outfit(12, color: C.mute),
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    runs.isEmpty
                                        ? (isToday ? 'Oggi' : 'Riposo')
                                        : (runs.length == 1
                                              ? 'Corsa'
                                              : '${runs.length} corse'),
                                    style: outfit(14),
                                  ),
                                  Text(
                                    runs.isEmpty
                                        ? 'nessuna corsa'
                                        : '${km.toStringAsFixed(1)} km · ${fmtPace(sec / 60 / km)}/km',
                                    style: outfit(11, color: C.mute),
                                  ),
                                ],
                              ),
                            ),
                            _status(st),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 14),
              runTabs(context, 'Settimana'),
            ],
          );
        },
      ),
    ),
  );
}

// --------------------------------------------------------------- STORICO
class StoricoPage extends StatelessWidget {
  const StoricoPage({super.key});
  Widget _pr(String k, String v) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: C.glass,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: C.line),
      ),
      child: Column(
        children: [
          Text(k, style: outfit(11, color: C.mute)),
          const SizedBox(height: 4),
          Text(v, style: ndot(20)),
        ],
      ),
    ),
  );
  Widget _run(String d, String sub, String km, {bool pr = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(d, style: outfit(14)),
                if (pr) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: C.chip,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('PR', style: outfit(10, color: C.accent)),
                  ),
                ],
              ],
            ),
            Text(sub, style: outfit(11, color: C.mute)),
          ],
        ),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: km, style: ndot(26)),
              TextSpan(text: ' km', style: outfit(12)),
            ],
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'STORICO',
      right: 'CORSE',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(
        alignment: Alignment.centerLeft,
        child: startRunButton(context),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final runs = store.runs;
          final longest = runs.isEmpty
              ? 0.0
              : runs.map((r) => r.km).reduce((a, b) => a > b ? a : b);
          final best = runs.isEmpty
              ? 0.0
              : runs.map((r) => r.paceMinKm).reduce((a, b) => a < b ? a : b);
          final total = runs.fold<double>(0, (a, r) => a + r.km);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              pageTitle('Le tue\ncorse'),
              const SizedBox(height: 16),
              label('RECORD PERSONALI', ls: 1.5),
              const SizedBox(height: 8),
              Row(
                children: [
                  _pr('Più lunga', '${longest.toStringAsFixed(1)} km'),
                  _pr('Passo migliore', fmtPace(best)),
                  _pr('Totale', '${total.round()} km'),
                ],
              ),
              const SizedBox(height: 18),
              label('ULTIME', ls: 1.5),
              if (runs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Nessuna corsa ancora. Corri con l\'orologio: arriva qui da sola.',
                    style: outfit(13, color: C.mute),
                  ),
                ),
              for (final r in runs.take(20))
                GestureDetector(
                  onTap: () => goTo(context, RiepilogoPage(run: r)),
                  child: _run(
                    fmtShort(r.at),
                    '${fmtDur(r.seconds)} · ${fmtPace(r.paceMinKm)}/km'
                    '${r.avgHr != null ? ' · ${r.avgHr} bpm' : ''}',
                    r.km.toStringAsFixed(2),
                    pr: r.km == longest && runs.length > 1,
                  ),
                ),
              const SizedBox(height: 14),
              runTabs(context, 'Storico'),
            ],
          );
        },
      ),
    ),
  );
}

// -------------------------------------------------------------- IN CORSO
class InCorsoPage extends StatefulWidget {
  const InCorsoPage({super.key});
  @override
  State<InCorsoPage> createState() => _InCorsoPageState();
}

class _InCorsoPageState extends State<InCorsoPage> {
  final tracker = RunTracker();
  final DateTime startedAt = DateTime.now();
  Timer? _tick;
  bool paused = false;

  @override
  void initState() {
    super.initState();
    tracker.start();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    tracker.stop();
    tracker.dispose();
    super.dispose();
  }

  void _finish() {
    tracker.stop();
    final run = RunEntry(
      startedAt,
      double.parse(tracker.km.toStringAsFixed(2)),
      tracker.elapsed.inSeconds,
      null,
      'GPS telefono',
      track: tracker.points.length >= 2 ? tracker.thinnedTrack() : null,
    );
    final saved = tracker.km >= 0.05 && store.addRun(run);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => RiepilogoPage(run: saved ? run : null)),
    );
  }

  Widget _round(IconData i, {VoidCallback? onTap}) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: 54,
      height: 54,
      decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
      child: Icon(i, size: 20),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final e = tracker.elapsed;
    final clock =
        '${e.inHours.toString().padLeft(2, '0')}:'
        '${(e.inMinutes % 60).toString().padLeft(2, '0')}:'
        '${(e.inSeconds % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      body: ListenableBuilder(
        listenable: tracker,
        builder: (context, _) => PhonePage(
          title: 'CORSA · IN CORSO',
          right: tracker.error != null
              ? '○ ${tracker.error!.toUpperCase()}'
              : (paused ? '‖ PAUSA' : '● GPS'),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 30),
              Center(
                child: Orb(
                  size: 240,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(clock, style: ndot(40)),
                      label('TEMPO', color: C.ink, ls: 1.5),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: tracker.km.toStringAsFixed(2),
                      style: ndot(84),
                    ),
                    TextSpan(text: ' km', style: ndot(26)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              label('GPS DEL TELEFONO', size: 12, ls: 1.4),
              const SizedBox(height: 18),
              StatRow([
                ('Ritmo', '${tracker.paceText}/km'),
                ('Punti GPS', '${tracker.track.length}'),
              ], valueSize: 19),
              const SizedBox(height: 10),
              Text(
                'Il battito arriva dopo, dall\'orologio, se la corsa è registrata anche lì.',
                style: outfit(11, color: C.mute),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() => paused = !paused);
                        paused ? tracker.pause() : tracker.resume();
                      },
                      child: Container(
                        height: 54,
                        decoration: BoxDecoration(
                          color: C.dark,
                          borderRadius: BorderRadius.circular(27),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              paused ? 'Riprendi' : 'Pausa',
                              style: outfit(15, color: Colors.white),
                            ),
                            const SizedBox(width: 12),
                            Icon(
                              paused ? Icons.play_arrow : Icons.pause,
                              size: 18,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  _round(Icons.flag_outlined, onTap: _finish),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// -------------------------------------------------------------- RIEPILOGO
class RiepilogoPage extends StatelessWidget {
  final RunEntry? run;
  const RiepilogoPage({super.key, this.run});
  @override
  Widget build(BuildContext context) {
    final r = run ?? (store.runs.isEmpty ? null : store.runs.first);
    return Scaffold(
      body: PhonePage(
        title: 'RIEPILOGO',
        right: 'CORSA OUTDOOR',
        action: Row(
          children: [
            const Expanded(
              child: _Wide('Condividi attività', Icons.share_outlined),
            ),
            const SizedBox(width: 10),
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                color: C.chip,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.download, size: 20),
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 16),
            const Center(child: Orb(size: 200)),
            const SizedBox(height: 12),
            if (r == null)
              Text(
                'Corsa troppo breve per essere salvata.',
                style: outfit(15, color: C.mute),
              )
            else ...[
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: r.km.toStringAsFixed(2), style: ndot(76)),
                    TextSpan(text: ' km', style: ndot(26)),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              label(
                '${fmtWhen(r.at).toUpperCase()} · ${r.source}',
                size: 12,
                ls: 1.4,
              ),
              const SizedBox(height: 14),
              StatRow([
                ('Durata', fmtDur(r.seconds)),
                ('Ritmo', fmtPace(r.paceMinKm)),
                ('FC media', r.avgHr?.toString() ?? '—'),
              ], valueSize: 17),
              const SizedBox(height: 10),
              StatRow([
                ('Velocità', '${r.speedKmh.toStringAsFixed(1)} km/h'),
              ], valueSize: 17),
              ..._splits(r),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _splits(RunEntry r) {
    final sp = splitsKm(r);
    if (sp.isEmpty) return const [];
    final fastest = sp.reduce((a, b) => a < b ? a : b);
    return [
      const SizedBox(height: 18),
      label('PARZIALI AL KM', ls: 1.4),
      const SizedBox(height: 8),
      for (var i = 0; i < sp.length; i++)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text('${i + 1}', style: outfit(13, color: C.mute)),
              ),
              Expanded(
                child: Container(
                  height: 8,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: (fastest / sp[i]).clamp(.2, 1.0),
                    child: Container(
                      decoration: BoxDecoration(
                        color: sp[i] == fastest ? C.accent : C.chip,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(fmtDur(sp[i]), style: ndot(18)),
            ],
          ),
        ),
    ];
  }
}

class _Wide extends StatelessWidget {
  final String t;
  final IconData i;
  const _Wide(this.t, this.i);
  @override
  Widget build(BuildContext context) => Container(
    height: 54,
    decoration: BoxDecoration(
      color: C.dark,
      borderRadius: BorderRadius.circular(27),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(t, style: outfit(15, color: Colors.white)),
        const SizedBox(width: 12),
        Icon(i, size: 18, color: Colors.white),
      ],
    ),
  );
}
