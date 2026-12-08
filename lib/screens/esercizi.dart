import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/store.dart';
import '../theme.dart';

String _mmss(int sec) =>
    '${(sec ~/ 60).toString().padLeft(2, '0')}:${(sec % 60).toString().padLeft(2, '0')}';

Widget _btn(
  String t,
  VoidCallback? onTap, {
  bool dark = true,
  IconData? icon,
}) => GestureDetector(
  onTap: onTap,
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
);

// ------------------------------------------------------------- ELENCO
class EserciziPage extends StatelessWidget {
  const EserciziPage({super.key});

  void _open(BuildContext context, ExerciseDef d) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => EsercizioInCorsoPage(d)));

  Widget _row(BuildContext context, ExerciseDef d) {
    final last = store.lastSession(d.id);
    final rec = store.recordFor(d.id);
    final sub = d.timed
        ? '${d.sets} ${d.sets == 1 ? 'serie' : 'serie'}'
              '${rec > 0 ? ' · record ${fmtDur(rec)}' : ''}'
        : '${d.planLabel}'
              '${last != null ? ' · ultima ${last.sets.length} × ${last.sets.isEmpty ? 0 : last.best}' : ''}';
    return GestureDetector(
      onTap: () => _open(context, d),
      onLongPress: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => NuovoEsercizioPage(edit: d))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: C.glass,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          d.name,
                          overflow: TextOverflow.ellipsis,
                          style: outfit(18),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        d.timed ? 'TEMPO' : 'RIPET.',
                        style: outfit(10, color: C.accent, ls: 1.2),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(sub, style: outfit(12, color: C.mute)),
                ],
              ),
            ),
            Text(
              d.timed ? fmtDur(d.target) : '${d.sets * d.target}',
              style: ndot(26),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final sec = store.exerciseSecondsOn(DateTime.now());
        final goal = store.exerciseGoalMin * 60;
        return PhonePage(
          title: 'ESERCIZI',
          right: fmtHeader(DateTime.now()),
          dock: Section.sport,
          dockLabel: 'Sport',
          onDockActive: () => Navigator.of(context).maybePop(),
          action: Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NuovoEsercizioPage()),
                ),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.fromLTRB(26, 0, 20, 0),
                  decoration: BoxDecoration(
                    color: C.dark,
                    borderRadius: BorderRadius.circular(27),
                  ),
                  child: Row(
                    children: [
                      Text(
                        'Nuovo esercizio',
                        style: outfit(15, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.add, size: 18, color: Colors.white),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const ProgressiEserciziPage(),
                  ),
                ),
                child: Container(
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  decoration: BoxDecoration(
                    color: C.chip,
                    borderRadius: BorderRadius.circular(27),
                  ),
                  alignment: Alignment.center,
                  child: Text('Progressi', style: outfit(15)),
                ),
              ),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 24),
              Text(
                'Gli esercizi\ndi oggi',
                style: outfit(40, w: FontWeight.w300, ls: -.8, h: 1.05),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(_mmss(sec), style: ndot(44)),
                  accentDot(),
                  const SizedBox(width: 10),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      'di ${store.exerciseGoalMin} min · obiettivo',
                      style: outfit(12, color: C.mute),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Bar(goal == 0 ? 0 : sec / goal),
              const SizedBox(height: 24),
              label('A TEMPO E A RIPETIZIONI', ls: 1.4, size: 11),
              const SizedBox(height: 10),
              for (final d in store.exercises) _row(context, d),
              if (store.exercises.isEmpty)
                Text(
                  'Nessun esercizio. Creane uno con “Nuovo esercizio”.',
                  style: outfit(14, color: C.mute),
                ),
              const SizedBox(height: 6),
              Text(
                'Tocca per iniziare · tieni premuto per modificare.',
                style: outfit(11, color: C.mute),
              ),
            ],
          ),
        );
      },
    ),
  );
}

// ------------------------------------------------------------- IN CORSO
enum _Phase { ready, countdown, work, rest }

class EsercizioInCorsoPage extends StatefulWidget {
  final ExerciseDef def;
  const EsercizioInCorsoPage(this.def, {super.key});
  @override
  State<EsercizioInCorsoPage> createState() => _EsercizioInCorsoState();
}

class _EsercizioInCorsoState extends State<EsercizioInCorsoPage> {
  ExerciseDef get d => widget.def;
  _Phase phase = _Phase.ready;
  bool paused = false;
  int set = 0; // indice della serie corrente
  int reps = 0;
  final results = <int>[];
  int phaseMs = 0, totalMs = 0, restSec = 0, lastSec = -1;
  final _sw = Stopwatch();
  int _last = 0;
  Timer? _timer;
  late final int record = store.recordFor(d.id);

  @override
  void initState() {
    super.initState();
    restSec = d.rest;
  }

  @override
  void dispose() {
    _timer?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  void _start() {
    WakelockPlus.enable();
    _sw.start();
    _last = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    _enter(d.countdown ? _Phase.countdown : _Phase.work);
  }

  void _enter(_Phase p) {
    setState(() {
      phase = p;
      phaseMs = 0;
      lastSec = -1;
      if (p == _Phase.work) reps = 0;
      if (p == _Phase.rest) restSec = d.rest;
    });
  }

  void _buzz({bool strong = false}) {
    if (!d.alert) return;
    strong ? HapticFeedback.heavyImpact() : HapticFeedback.selectionClick();
    if (strong) SystemSound.play(SystemSoundType.alert);
  }

  void _tick() {
    final now = _sw.elapsedMilliseconds;
    // Il timer batte ogni 100 ms; se l'app resta indietro recupero il ritardo.
    final dt = (now - _last).clamp(100, 1000);
    _last = now;
    if (paused || phase == _Phase.ready) return;
    phaseMs += dt;
    totalMs += dt;
    final sec = phaseMs ~/ 1000;
    switch (phase) {
      case _Phase.countdown:
        if (sec != lastSec) {
          lastSec = sec;
          HapticFeedback.selectionClick();
        }
        if (phaseMs >= 3000) _enter(_Phase.work);
      case _Phase.work:
        if (d.timed) {
          final left = d.target - sec;
          if (sec != lastSec) {
            lastSec = sec;
            if (left <= 5 && left > 0) _buzz();
          }
          if (phaseMs >= d.target * 1000) {
            _buzz(strong: true);
            _finishSet(d.target);
            return;
          }
        }
      case _Phase.rest:
        if (sec != lastSec) {
          lastSec = sec;
          if (restSec - sec <= 3 && restSec - sec > 0) _buzz();
        }
        if (phaseMs >= restSec * 1000) {
          _buzz(strong: true);
          set++;
          _enter(d.countdown ? _Phase.countdown : _Phase.work);
        }
      default:
    }
    if (mounted) setState(() {});
  }

  void _finishSet(int value) {
    results.add(value);
    if (results.length >= d.sets) {
      _finish();
    } else if (d.rest <= 0) {
      set++;
      _enter(d.countdown ? _Phase.countdown : _Phase.work);
    } else {
      _enter(_Phase.rest);
    }
  }

  void _finish() {
    _timer?.cancel();
    if (results.isEmpty) {
      Navigator.of(context).pop();
      return;
    }
    final s = ExerciseSession(
      DateTime.now(),
      d.id,
      d.name,
      d.timed,
      List.of(results),
      totalMs ~/ 1000,
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => RiepilogoEsercizioPage(s, previousRecord: record),
      ),
    );
  }

  Future<void> _ask() async {
    if (phase == _Phase.ready) {
      Navigator.of(context).pop();
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Terminare l’esercizio?'),
        content: Text(
          results.isEmpty
              ? 'Non c’è ancora nessuna serie completa: non verrà salvato nulla.'
              : 'Le ${results.length} serie fatte finora si salvano.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Continua'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Termina'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      // La serie in corso conta solo se a tempo e già avviata.
      if (phase == _Phase.work && d.timed && phaseMs > 3000) {
        results.add(phaseMs ~/ 1000);
      } else if (phase == _Phase.work && !d.timed && reps > 0) {
        results.add(reps);
      }
      _finish();
    }
  }

  @override
  Widget build(BuildContext context) {
    final inRest = phase == _Phase.rest;
    final big = switch (phase) {
      _Phase.ready => d.timed ? fmtDur(d.target) : '${d.target}',
      _Phase.countdown => '${3 - (phaseMs ~/ 1000).clamp(0, 2)}',
      _Phase.work =>
        d.timed
            ? _mmss((d.target - phaseMs / 1000).ceil().clamp(0, 99999))
            : '$reps',
      _Phase.rest => _mmss((restSec - phaseMs / 1000).ceil().clamp(0, 99999)),
    };
    final frac = switch (phase) {
      _Phase.work => d.timed ? phaseMs / (d.target * 1000) : reps / d.target,
      _Phase.rest => phaseMs / (restSec * 1000),
      _Phase.countdown => phaseMs / 3000,
      _ => 0.0,
    };
    final sub = switch (phase) {
      _Phase.ready => d.timed ? 'per serie' : 'ripetizioni per serie',
      _Phase.countdown => 'preparati',
      _Phase.work =>
        d.timed
            ? 'mancano ${(d.target - phaseMs / 1000).ceil().clamp(0, 99999)} s'
            : 'di ${d.target} ripetizioni',
      _Phase.rest => 'riposo · prossima: serie ${set + 2} di ${d.sets}',
    };
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _ask();
      },
      child: Scaffold(
        body: PhonePage(
          title: '${d.name.toUpperCase()} · ${inRest ? 'RIPOSO' : 'IN CORSO'}',
          right: 'SERIE ${(set + 1).clamp(1, d.sets)} DI ${d.sets}',
          action: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (phase == _Phase.ready)
                _btn('Inizia', _start, icon: Icons.play_arrow)
              else ...[
                if (phase == _Phase.work && !d.timed)
                  _btn(
                    'Serie finita',
                    reps == 0 ? null : () => _finishSet(reps),
                  )
                else if (inRest)
                  _btn('Salta riposo', () {
                    HapticFeedback.selectionClick();
                    set++;
                    _enter(d.countdown ? _Phase.countdown : _Phase.work);
                  })
                else
                  _btn(
                    paused ? 'Riprendi' : 'Pausa',
                    () => setState(() => paused = !paused),
                    icon: paused ? Icons.play_arrow : Icons.pause,
                  ),
                const SizedBox(width: 10),
                _btn('Termina', _ask, dark: false),
              ],
            ],
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 28),
              Center(
                child: GestureDetector(
                  onTap: phase == _Phase.work && !d.timed && !paused
                      ? () {
                          HapticFeedback.lightImpact();
                          setState(() => reps++);
                          if (reps == d.target) _buzz(strong: true);
                        }
                      : null,
                  child: DotRing(
                    size: 270,
                    fraction: frac,
                    count: 60,
                    dot: 2.4,
                    color: inRest ? C.accent2 : C.accent,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          big,
                          style: ndot(phase == _Phase.countdown ? 96 : 68),
                        ),
                        const SizedBox(height: 6),
                        Text(sub, style: outfit(12, color: C.mute)),
                      ],
                    ),
                  ),
                ),
              ),
              if (phase == _Phase.work && !d.timed) ...[
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    'Tocca il cerchio a ogni ripetizione',
                    style: outfit(12, color: C.mute),
                  ),
                ),
              ],
              if (inRest) ...[
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        restSec = (restSec - 15).clamp(5, 600);
                      }),
                      child: Tag('−15 s'),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => setState(() => restSec += 15),
                      child: Tag('+15 s'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 22),
              StatRow([
                (
                  d.timed ? 'Record' : 'Record serie',
                  record == 0 ? '—' : (d.timed ? fmtDur(record) : '$record'),
                ),
                ('Serie', '${results.length}/${d.sets}'),
                ('Tempo', fmtDur(totalMs ~/ 1000)),
              ], valueSize: 17),
              const SizedBox(height: 10),
              if (results.isNotEmpty)
                Text(
                  [
                    for (var i = 0; i < results.length; i++)
                      'Serie ${i + 1} ✓ ${d.timed ? fmtDur(results[i]) : results[i]}',
                  ].join(' · '),
                  style: outfit(12, color: C.mute),
                ),
              if (d.alert)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    d.timed
                        ? 'Vibra negli ultimi 5 secondi · e a fine serie'
                        : 'Vibra quando raggiungi l’obiettivo',
                    style: outfit(11, color: C.mute),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- RIEPILOGO
class RiepilogoEsercizioPage extends StatelessWidget {
  final ExerciseSession session;
  final int previousRecord;
  const RiepilogoEsercizioPage(
    this.session, {
    super.key,
    required this.previousRecord,
  });
  @override
  Widget build(BuildContext context) {
    final s = session;
    final isRecord = s.best > previousRecord && previousRecord > 0;
    String v(int x) => s.timed ? fmtDur(x) : '$x';
    return Scaffold(
      body: PhonePage(
        title: 'RIEPILOGO',
        right: s.name.toUpperCase(),
        action: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _btn('Salva', () {
              store.addSession(s);
              Navigator.of(context).popUntil((r) => r.isFirst);
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const EserciziPage()));
            }, icon: Icons.check),
            const SizedBox(width: 10),
            _btn(
              'Scarta',
              () => Navigator.of(context).popUntil((r) => r.isFirst),
              dark: false,
            ),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 24),
            const Center(child: Orb(size: 170)),
            const SizedBox(height: 14),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: v(s.total), style: ndot(70)),
                  TextSpan(text: s.timed ? '' : ' rip.', style: ndot(24)),
                ],
              ),
            ),
            const SizedBox(height: 6),
            label(
              '${fmtWhen(s.at).toUpperCase()}${isRecord ? ' · RECORD' : ''}',
              size: 12,
              ls: 1.4,
              color: isRecord ? C.accent : C.mute,
            ),
            const SizedBox(height: 16),
            StatRow([
              ('Serie', '${s.sets.length}'),
              ('Durata', fmtDur(s.seconds)),
              (s.timed ? 'Migliore' : 'Migliore', v(s.best)),
            ], valueSize: 17),
            const SizedBox(height: 16),
            for (var i = 0; i < s.sets.length; i++)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: C.glass,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: C.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Serie ${i + 1}', style: outfit(15)),
                    Text(v(s.sets[i]), style: ndot(22)),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            Text(
              'Il tempo di lavoro entra nei minuti al giorno.',
              style: outfit(11, color: C.mute),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- NUOVO / MODIFICA
class NuovoEsercizioPage extends StatefulWidget {
  final ExerciseDef? edit;
  const NuovoEsercizioPage({super.key, this.edit});
  @override
  State<NuovoEsercizioPage> createState() => _NuovoEsercizioState();
}

class _NuovoEsercizioState extends State<NuovoEsercizioPage> {
  late final TextEditingController name = TextEditingController(
    text: widget.edit?.name ?? '',
  );
  late bool timed = widget.edit?.timed ?? true;
  late int target = widget.edit?.target ?? 45;
  late int sets = widget.edit?.sets ?? 3;
  late int rest = widget.edit?.rest ?? 30;
  late bool countdown = widget.edit?.countdown ?? true;
  late bool alert = widget.edit?.alert ?? true;
  late int goalMin = store.exerciseGoalMin;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Widget _step(String t, String value, VoidCallback minus, VoidCallback plus) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(t, style: outfit(15))),
            GestureDetector(
              onTap: () => setState(minus),
              child: const _Round(Icons.remove),
            ),
            SizedBox(
              width: 78,
              child: Center(child: Text(value, style: ndot(22))),
            ),
            GestureDetector(
              onTap: () => setState(plus),
              child: const _Round(Icons.add),
            ),
          ],
        ),
      );

  Widget _seg(String a, String b) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: C.chip,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final (i, t) in [a, b].indexed)
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() {
                final nt = i == 0;
                if (nt != timed) {
                  timed = nt;
                  target = nt ? 45 : 15;
                }
              }),
              child: Container(
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: (i == 0) == timed ? C.dark : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  t,
                  style: outfit(
                    14,
                    color: (i == 0) == timed ? Colors.white : C.ink,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  void _save() {
    final n = name.text.trim();
    if (n.isEmpty) return;
    final id =
        widget.edit?.id ??
        '${n.toLowerCase()}_${DateTime.now().millisecondsSinceEpoch}';
    store.saveExercise(
      ExerciseDef(
        id,
        n,
        timed: timed,
        target: target,
        sets: sets,
        rest: rest,
        countdown: countdown,
        alert: alert,
      ),
    );
    store.setExerciseGoal(goalMin);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: widget.edit == null ? 'NUOVO ESERCIZIO' : 'MODIFICA',
      right: 'ESERCIZI',
      action: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _btn('Salva esercizio', _save, icon: Icons.check),
          if (widget.edit != null) ...[
            const SizedBox(width: 10),
            _btn('Elimina', () {
              store.deleteExercise(widget.edit!.id);
              Navigator.of(context).pop();
            }, dark: false),
          ],
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 22),
          Text(
            widget.edit == null
                ? 'Crea il tuo\nesercizio'
                : 'Modifica\nl’esercizio',
            style: outfit(36, w: FontWeight.w300, ls: -.7, h: 1.05),
          ),
          const SizedBox(height: 20),
          label('NOME'),
          const SizedBox(height: 6),
          TextField(
            controller: name,
            textCapitalization: TextCapitalization.sentences,
            style: outfit(17),
            decoration: InputDecoration(
              hintText: 'Plank laterale',
              filled: true,
              fillColor: C.glass,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: C.line),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: C.line),
              ),
            ),
          ),
          const SizedBox(height: 18),
          label('TIPO'),
          const SizedBox(height: 6),
          _seg('A tempo', 'A ripetizioni'),
          const SizedBox(height: 16),
          label('SERIE'),
          if (timed)
            _step(
              'Durata serie',
              fmtDur(target),
              () => target = (target - 5).clamp(5, 3600),
              () => target = (target + 5).clamp(5, 3600),
            )
          else
            _step(
              'Ripetizioni',
              '$target',
              () => target = (target - 1).clamp(1, 500),
              () => target = (target + 1).clamp(1, 500),
            ),
          _step(
            'Numero di serie',
            '$sets',
            () => sets = (sets - 1).clamp(1, 20),
            () => sets = (sets + 1).clamp(1, 20),
          ),
          _step(
            'Riposo',
            '$rest s',
            () => rest = (rest - 5).clamp(0, 600),
            () => rest = (rest + 5).clamp(0, 600),
          ),
          const SizedBox(height: 10),
          label('OBIETTIVO'),
          _step(
            'Minuti al giorno',
            '$goalMin',
            () => goalMin = (goalMin - 1).clamp(1, 240),
            () => goalMin = (goalMin + 1).clamp(1, 240),
          ),
          const SizedBox(height: 6),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: countdown,
            onChanged: (v) => setState(() => countdown = v),
            title: Text('Conto alla rovescia 3-2-1', style: outfit(15)),
            subtitle: Text(
              'Prima di ogni serie',
              style: outfit(12, color: C.mute),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: alert,
            onChanged: (v) => setState(() => alert = v),
            title: Text('Vibrazione e suono', style: outfit(15)),
            subtitle: Text(
              'Ultimi 5 secondi e fine serie',
              style: outfit(12, color: C.mute),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Round extends StatelessWidget {
  final IconData icon;
  const _Round(this.icon);
  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
    child: Icon(icon, size: 18),
  );
}

// ------------------------------------------------------------- PROGRESSI
class ProgressiEserciziPage extends StatelessWidget {
  const ProgressiEserciziPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: ListenableBuilder(
      listenable: store,
      builder: (_, __) {
        final today = DateTime.now();
        final days = [
          for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i)),
        ];
        final secs = [for (final d in days) store.exerciseSecondsOn(d)];
        final goal = store.exerciseGoalMin * 60;
        final peak = [goal, ...secs].reduce((a, b) => a > b ? a : b);
        final active = secs.where((s) => s > 0).length;
        const dn = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
        return PhonePage(
          title: 'PROGRESSI',
          right: 'SETTIMANA',
          dock: Section.sport,
          onDockActive: () => Navigator.of(context).maybePop(),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              const SizedBox(height: 22),
              Text(
                'Come stai\nandando',
                style: outfit(40, w: FontWeight.w300, ls: -.8, h: 1.05),
              ),
              const SizedBox(height: 22),
              label(
                'MINUTI AL GIORNO · OBIETTIVO ${store.exerciseGoalMin}',
                size: 11,
                ls: 1.2,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 120,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 14,
                              height: peak == 0
                                  ? 3
                                  : (secs[i] / peak * 90).clamp(3, 90),
                              decoration: BoxDecoration(
                                color: secs[i] >= goal && goal > 0
                                    ? C.accent
                                    : (secs[i] > 0 ? C.accent2 : C.track),
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              dn[days[i].weekday - 1],
                              style: outfit(11, color: C.mute),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              StatRow([
                ('Giorni su 7', '$active'),
                (
                  'Totale',
                  '${(secs.fold(0, (a, b) => a + b) / 60).round()} min',
                ),
                ('Sessioni', '${store.sessions.length}'),
              ], valueSize: 17),
              const SizedBox(height: 22),
              label('RECORD PER ESERCIZIO', size: 11, ls: 1.2),
              const SizedBox(height: 10),
              for (final e in store.exercises)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: C.glass,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: C.line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.name, style: outfit(15)),
                            Text(
                              '${store.sessions.where((s) => s.exId == e.id).length} sessioni',
                              style: outfit(11, color: C.mute),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        store.recordFor(e.id) == 0
                            ? '—'
                            : (e.timed
                                  ? fmtDur(store.recordFor(e.id))
                                  : '${store.recordFor(e.id)}'),
                        style: ndot(22),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    ),
  );
}
