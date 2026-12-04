import 'dart:async';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../platform/run_tracker.dart';
import '../theme.dart';
import 'home.dart';

void _go(BuildContext c, Widget w) =>
    Navigator.of(c).push(MaterialPageRoute(builder: (_) => w));

Widget _title(String t, {double size = 44}) => Padding(
  padding: const EdgeInsets.only(top: 24),
  child: Text(t, style: outfit(size, w: FontWeight.w300, ls: -.4, h: 1.1)),
);

Widget _startRun(BuildContext c) => GestureDetector(
  onTap: () => _go(c, const InCorsoPage()),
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

Widget _tabs(BuildContext c, String active) => Row(
  children: [
    for (final (n, w) in [
      ('Gara', const GaraPage()),
      ('Piano', const PianoPage()),
      ('Storico', const StoricoPage()),
      ('Totali', const TotaliPage()),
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
);

// ------------------------------------------------------------------ GARA
class GaraPage extends StatelessWidget {
  const GaraPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'GARA',
      right: 'MEZZA MARATONA',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(alignment: Alignment.centerLeft, child: _startRun(context)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 20),
          Center(
            child: Orb(
              size: 210,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('20', style: ndot(76, ls: 3)),
                  label('GIORNI', color: C.ink, ls: 1.5),
                ],
              ),
            ),
          ),
          _title('Mezza maratona', size: 40),
          const SizedBox(height: 8),
          Text(
            'Domenica 29 novembre · 21.1 km · data modificabile',
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          const SizedBox(height: 16),
          const StatRow(
            [
              ('Distanza', '21.1 km'),
              ('Ritmo obiettivo', '5\'30"'),
              ('Tempo', '1:56'),
            ],
            dotValue: true,
            valueSize: 22,
          ),
          const SizedBox(height: 16),
          label('PREPARAZIONE', ls: 1.5),
          const SizedBox(height: 8),
          const Bar(.62),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Corsa lunga più lunga: 14.2 km',
                style: outfit(11, color: C.mute),
              ),
              Text('62%', style: outfit(11, color: C.mute)),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => _go(context, const PianoPage()),
            child: Glass(
              child: Row(
                children: [
                  const Icon(Icons.directions_run, color: C.accent, size: 20),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Prossima uscita', style: outfit(14)),
                      Text(
                        'Mer 11 · 8 km facili · 5\'50"',
                        style: outfit(11, color: C.mute),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          _tabs(context, 'Gara'),
        ],
      ),
    ),
  );
}

// ----------------------------------------------------------------- PIANO
class PianoPage extends StatelessWidget {
  const PianoPage({super.key});
  static const _days = [
    ('Lun 23', 'Corsa media', '8 km · 5\'45"', 'done'),
    ('Mar 24', 'Riposo', 'Camminata libera', 'done'),
    ('Mer 25', 'Ritmo gara', '5 km · 5\'30"', 'today'),
    ('Gio 26', 'Scarico', '4 km facili', 'todo'),
    ('Ven 27', 'Riposo', 'Stretching e idratazione', 'todo'),
    ('Sab 28', 'Attivazione', '3 km + 4 allunghi', 'todo'),
    ('Dom 29', 'Mezza maratona', '21.1 km · obiettivo 1:56', 'race'),
  ];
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
      right: 'ULTIMI 7 GIORNI',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(alignment: Alignment.centerLeft, child: _startRun(context)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _title('Verso\nla gara'),
          const SizedBox(height: 8),
          Text(
            'Scarico negli ultimi giorni, poi ritmo gara. Indicativo: adattalo a te.',
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          for (final (d, t, s, st) in _days)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Glass(
                radius: 18,
                ring: (st == 'today' || st == 'race') ? C.accent : null,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      child: Text(d, style: outfit(12, color: C.mute)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t, style: outfit(14)),
                          Text(s, style: outfit(11, color: C.mute)),
                        ],
                      ),
                    ),
                    _status(st),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 14),
          _tabs(context, 'Piano'),
        ],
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
      action: Align(alignment: Alignment.centerLeft, child: _startRun(context)),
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
              _title('Le tue\ncorse'),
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
                  onTap: () => _go(context, RiepilogoPage(run: r)),
                  child: _run(
                    fmtShort(r.at),
                    '${fmtDur(r.seconds)} · ${fmtPace(r.paceMinKm)}/km'
                    '${r.avgHr != null ? ' · ${r.avgHr} bpm' : ''}',
                    r.km.toStringAsFixed(2),
                    pr: r.km == longest && runs.length > 1,
                  ),
                ),
              const SizedBox(height: 14),
              _tabs(context, 'Storico'),
            ],
          );
        },
      ),
    ),
  );
}

// ---------------------------------------------------------------- TOTALI
class TotaliPage extends StatefulWidget {
  const TotaliPage({super.key});
  @override
  State<TotaliPage> createState() => _TotaliPageState();
}

class _TotaliPageState extends State<TotaliPage> {
  bool week = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'TOTALI',
      right: 'KM CORSI',
      dock: Section.sport,
      dockLabel: 'Sport',
      action: Align(alignment: Alignment.centerLeft, child: _startRun(context)),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _title('Questa\nsettimana', size: 40),
          const SizedBox(height: 16),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '17.4', style: ndot(84, ls: 3)),
                TextSpan(text: ' km', style: ndot(26)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '3 uscite · +2.1 km rispetto alla scorsa',
            style: outfit(12, color: C.mute),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: C.chip,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                for (final (n, w) in [('Settimana', true), ('Mese', false)])
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => week = w),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: week == w ? C.dark : null,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(
                          child: Text(
                            n,
                            style: outfit(
                              13,
                              color: week == w ? Colors.white : C.ink,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          label('ULTIME 8 SETTIMANE · KM', ls: 1.5),
          const SizedBox(height: 10),
          const Bars(
            [.47, .65, .53, .88, .79, 1, .85, .59],
            ['W38', 'W39', 'W40', 'W41', 'W42', 'W43', 'W44', 'W45'],
            highlight: 7,
            height: 110,
          ),
          const SizedBox(height: 18),
          const StatRow(
            [('Uscite', '3'), ('Ritmo medio', '5\'27"'), ('Più lunga', '11.0')],
            dotValue: true,
            valueSize: 20,
          ),
          const SizedBox(height: 14),
          Glass(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label('NOVEMBRE', ls: 1.4),
                    Text('23.4 km', style: ndot(30)),
                  ],
                ),
                Text('9 giorni · 4 uscite', style: outfit(12, color: C.mute)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _tabs(context, 'Totali'),
        ],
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
            ],
          ],
        ),
      ),
    );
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
