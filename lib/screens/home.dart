import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'corsa.dart';
import 'corsa_plus.dart';
import 'esercizi.dart';
import 'cibo.dart';
import 'camminata.dart';
import 'peso.dart';
import 'quick_add.dart';
import 'sistema.dart';
import 'watch.dart';
import 'watch2.dart';
import 'pasti.dart';
import 'benessere.dart';

/// Linea con punti, normalizzata sui valori (0 = basso, 1 = alto).
class Spark extends StatelessWidget {
  final List<double> values;
  final double height;
  const Spark(this.values, {super.key, this.height = 56});
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _SparkPainter(values)),
  );
}

class _SparkPainter extends CustomPainter {
  final List<double> v;
  _SparkPainter(this.v);
  @override
  void paint(Canvas c, Size s) {
    if (v.length < 2) return;
    final lo = v.reduce((a, b) => a < b ? a : b),
        hi = v.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo) == 0 ? 1 : hi - lo;
    Offset pt(int i) => Offset(
      8 + (s.width - 16) * i / (v.length - 1),
      s.height - 8 - (s.height - 16) * ((v[i] - lo) / span),
    );
    final path = Path()..moveTo(pt(0).dx, pt(0).dy);
    for (var i = 1; i < v.length; i++) {
      final a = pt(i - 1), b = pt(i), mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    c.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = C.accent2,
    );
    final p = Paint()..color = C.ink;
    for (var i = 0; i < v.length; i++) {
      c.drawCircle(pt(i), 2.4, p);
    }
  }

  @override
  bool shouldRepaint(_SparkPainter o) => o.v != v;
}

class Bars extends StatelessWidget {
  final List<double> values; // 0..1
  final List<String> labels;
  final int? highlight;
  final double height;
  final List<Color>? colors;
  const Bars(
    this.values,
    this.labels, {
    super.key,
    this.highlight,
    this.height = 96,
    this.colors,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = 0; i < values.length; i++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    height: (height - 18) * values[i].clamp(0, 1),
                    decoration: BoxDecoration(
                      color:
                          colors?[i] ??
                          ((highlight == null || highlight == i)
                              ? C.accent
                              : C.accent3),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(7),
                        bottom: Radius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], style: outfit(10, color: C.mute)),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

// ---------------------------------------------------------------- SPORT
class SportPage extends StatelessWidget {
  const SportPage({super.key});
  @override
  Widget build(BuildContext context) => PhonePage(
    title: "SCEGLI L'ATTIVITÀ",
    right: 'SPORT',
    dock: Section.sport,
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 34),
        const Center(child: Orb(size: 250)),
        const SizedBox(height: 18),
        Text('Corsa', style: outfit(80, w: FontWeight.w300, ls: -1.6, h: 1)),
        const SizedBox(height: 10),
        ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final runs = store.runs;
            if (runs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Nessuna corsa ancora. Avviane una o importala dall’orologio.',
                  style: outfit(13, color: C.mute, h: 1.4),
                ),
              );
            }
            final last = runs.first;
            final recent = runs.take(8).toList().reversed.toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(
                  'ULTIMA ATTIVITÀ · ${fmtWhen(last.at).toUpperCase()}',
                  ls: 1.4,
                  size: 12,
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${last.km.toStringAsFixed(2)} km', style: ndot(34)),
                    accentDot(),
                  ],
                ),
                if (recent.length > 1) ...[
                  const SizedBox(height: 18),
                  Spark([for (final r in recent) r.km]),
                  const SizedBox(height: 4),
                  Text(
                    'km delle ultime ${recent.length} corse',
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border.symmetric(horizontal: BorderSide(color: C.line)),
          ),
          child: Row(
            children: [
              for (final (a, b) in [
                ('Intervalli', 'a serie'),
                ('Gare', 'calendario'),
                ('Esercizi', 'plank e altro'),
              ])
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: a != 'Esercizi'
                          ? const Border(right: BorderSide(color: C.line))
                          : null,
                    ),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: a == 'Gare'
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const GarePage(),
                              ),
                            )
                          : a == 'Esercizi'
                          ? () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const EserciziPage(),
                              ),
                            )
                          : null,
                      child: Column(
                        children: [
                          Text(a, style: outfit(16)),
                          const SizedBox(height: 4),
                          Text(b, style: outfit(11, color: C.mute)),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            PrimaryButton(
              'Avvia corsa',
              Icons.arrow_forward,
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const InCorsoPage())),
            ),
            const Spacer(),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '●',
                    style: outfit(11, color: C.accent),
                  ),
                  TextSpan(
                    text: ' GPS PRONTO',
                    style: outfit(11, color: C.mute, ls: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

// ----------------------------------------------------------------- CIBO
class CiboPage extends StatelessWidget {
  const CiboPage({super.key});
  Widget _macro(String name, String value, String of, double f, Color col) =>
      Column(
        children: [
          DotRing(
            size: 80,
            fraction: f,
            dot: 1.8,
            count: 30,
            color: col,
            child: Text(value, style: ndot(16)),
          ),
          const SizedBox(height: 5),
          Text(name, style: outfit(9, color: C.mute, ls: .6)),
          Text(of, style: outfit(10, color: C.mute)),
        ],
      );
  Widget _meal(BuildContext context, String n, int kcal, int goal, Color col) =>
      GestureDetector(
        onTap: () => showQuickAdd(context, n),
        child: Container(
          height: 62,
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.only(left: 22, right: 11),
          decoration: BoxDecoration(
            color: C.glass,
            borderRadius: BorderRadius.circular(31),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(n, style: outfit(15)),
                        Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: Text(
                            '$kcal / $goal kcal',
                            style: outfit(11, color: C.mute),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: Stack(
                          children: [
                            Container(
                              height: 4,
                              color: const Color(0xFFE6E8F5),
                            ),
                            FractionallySizedBox(
                              widthFactor: (1 - kcal / goal).clamp(0.0, 1.0),
                              child: Container(
                                height: 4,
                                color: col.withValues(alpha: .38),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: C.dark,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, size: 16, color: Colors.white),
              ),
            ],
          ),
        ),
      );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) => PhonePage(
    title: 'CIBO',
    right: fmtHeader(DateTime.now()),
    dock: Section.cibo,
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 24),
        Glass(
          radius: 26,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 14),
          child: Column(
            children: [
              DotRing(
                size: 160,
                fraction: store.kcalOn(store.today) / store.kcalCeiling,
                dot: 2,
                count: 48,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(fmtInt(store.kcalOn(store.today)), style: ndot(42)),
                    Text('KCAL', style: outfit(10, color: C.mute, ls: 1)),
                    Text(
                      'SU ${fmtInt(store.kcalCeiling)} TOTALI',
                      style: outfit(9, color: C.mute, ls: .8),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _macro(
                    'CARBOIDRATI',
                    '${store.sumOn(store.today, (m) => m.carbs).round()}g',
                    'su ${store.carbsGoal.round()} g',
                    store.sumOn(store.today, (m) => m.carbs) / store.carbsGoal,
                    C.accent,
                  ),
                  _macro(
                    'PROTEINE',
                    '${store.sumOn(store.today, (m) => m.protein).round()}g',
                    'su ${store.proteinGoal.round()} g',
                    store.sumOn(store.today, (m) => m.protein) /
                        store.proteinGoal,
                    C.accent2,
                  ),
                  _macro(
                    'GRASSI',
                    '${store.sumOn(store.today, (m) => m.fat).round()}g',
                    'su ${store.fatGoal.round()} g',
                    store.sumOn(store.today, (m) => m.fat) / store.fatGoal,
                    const Color(0xFFB9A8EE),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final (i, t, pg) in <(IconData, String, Widget?)>[
              (Icons.bar_chart, 'Analisi', const AnalisiGiornoPage()),
              (Icons.trending_up, 'Andamento', const AndamentoCiboPage()),
              (Icons.schedule, 'Digiuno', const DigiunoPage()),
              (Icons.shopping_cart_outlined, 'Spesa', const SpesaPage()),
              (Icons.auto_awesome, 'AI', const CaricamentoPage(piatto: false)),
            ])
              GestureDetector(
                onTap: pg == null
                    ? null
                    : () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => pg),
                      ),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: C.glass,
                    shape: BoxShape.circle,
                    border: Border.all(color: C.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(i, size: 17),
                      const SizedBox(height: 4),
                      Text(t, style: outfit(9)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        for (final (n, col) in [
          ('Colazione', const Color(0xFFE8C19A)),
          ('Pranzo', const Color(0xFFE5A29B)),
          ('Cena', const Color(0xFF9FCFB4)),
          ('Merenda', const Color(0xFF9FCFB4)),
        ])
          _meal(
            context,
            n,
            store.kcalOn(store.today, n),
            store.slotGoal(n),
            col,
          ),
      ],
    ),
  );
}

// ------------------------------------------------------------ MOVIMENTO
class MovimentoPage extends StatelessWidget {
  const MovimentoPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) {
    final today = DateTime.now();
    final n = store.stepsOn(today);
    final goal = store.stepsGoal;
    final left = (goal - n).clamp(0, goal);
    final week = store.weekOf(today);
    final vals = [
      for (final d in week) (store.stepsOn(d) / goal).clamp(0.0, 1.0),
    ];
    final todayIdx = today.weekday - 1;
    return PhonePage(
      title: 'MOVIMENTO',
      right: fmtHeader(today),
      dock: Section.movimento,
      dockLabel: 'Storico',
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 14),
          const Center(child: Orb(size: 190)),
          const SizedBox(height: 40),
          Text(fmtInt(n), style: ndot(68, ls: 2.7)),
          const SizedBox(height: 4),
          label(
            left == 0
                ? 'PASSI · OBIETTIVO ${fmtInt(goal)} · RAGGIUNTO'
                : 'PASSI · OBIETTIVO ${fmtInt(goal)} · MANCANO ${fmtInt(left)}',
            size: 12,
            ls: 1.4,
          ),
          const SizedBox(height: 12),
          Bar((n / goal).clamp(0.0, 1.0)),
          const SizedBox(height: 14),
          StatRow([
            ('Distanza', '${store.kmFromSteps(n).toStringAsFixed(1)} km'),
            ('Corsa oggi', '${store.runKmOn(today).toStringAsFixed(1)} km'),
            ('Kcal', '${store.kcalFromSteps(n)}'),
          ]),
          const SizedBox(height: 4),
          Text(
            'Distanza e kcal sono stime dai passi.',
            style: outfit(11, color: C.mute),
          ),
          const SizedBox(height: 14),
          label('QUESTA SETTIMANA · OBIETTIVO ${fmtInt(goal)}', ls: 1.5),
          const SizedBox(height: 8),
          Bars(
            vals,
            const ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
            highlight: todayIdx,
            colors: [
              for (var i = 0; i < 7; i++)
                i == todayIdx
                    ? C.accent2
                    : (store.stepsGoalMet(week[i]) ? C.accent : C.accent3),
            ],
          ),
          if (store.walks.isNotEmpty) ...[
            const SizedBox(height: 18),
            label('ULTIME CAMMINATE', ls: 1.5),
            for (final w in store.walks.take(5))
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => RiepilogoCamminataPage(walk: w),
                  ),
                ),
                child: Container(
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
                          Text(fmtWhen(w.at), style: outfit(14)),
                          Text(
                            '${fmtDur(w.seconds)}'
                            '${w.steps != null ? ' · ${fmtInt(w.steps!)} passi' : ''}'
                            '${w.avgHr != null ? ' · ${w.avgHr} bpm' : ''}',
                            style: outfit(11, color: C.mute),
                          ),
                        ],
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: w.km.toStringAsFixed(2),
                              style: ndot(22),
                            ),
                            TextSpan(text: ' km', style: outfit(12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- PESO
class PesoPage extends StatelessWidget {
  const PesoPage({super.key});
  Widget _row(String d, String w, {bool last = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last ? null : const Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(d, style: outfit(14)),
        Text(w, style: ndot(20)),
      ],
    ),
  );
  List<String> _dates() {
    final w = store.weights.reversed.take(12).toList().reversed.toList();
    if (w.isEmpty) return ['', '', ''];
    return [
      fmtShort(w.first.at),
      fmtShort(w[w.length ~/ 2].at),
      fmtShort(w.last.at),
    ];
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) => PhonePage(
    title: 'PESO',
    right: fmtHeader(DateTime.now()),
    dock: Section.peso,
    dockLabel: 'Storico',
    onDockActive: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const NuovaMisurazionePage()),
    ),
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 28),
        label('PESO ATTUALE', ls: 1.5),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: fmtKg(store.weightNow), style: ndot(80)),
                  TextSpan(text: '  kg', style: ndot(30)),
                ],
              ),
            ),
            accentDot(size: 10, top: 12),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Tag('Ideale ${fmtKg(store.idealKg)} kg'),
            Tag(
              '${store.toIdeal >= 0 ? '−' : '+'}${fmtKg(store.toIdeal.abs())} kg dal peso ideale',
              bg: const Color(0xFFDFE3FF),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (t, pg) in <(String, Widget)>[
              ('Peso ideale', const PesoIdealePage()),
              ('IMC ${store.bmi.toStringAsFixed(1)}', const ImcPage()),
              ('Composizione', const ComposizionePage()),
              ('Età del corpo', const EtaCorpoPage()),
              ('Andamento', const AndamentoPesoPage()),
            ])
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => pg),
                ),
                child: Tag(t),
              ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            label('ULTIME 12 SETTIMANE', ls: 1.5),
            const Row(
              children: [
                Tag('1M'),
                SizedBox(width: 6),
                Tag('3M', dark: true),
                SizedBox(width: 6),
                Tag('1A'),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Spark(
          store.weights
              .map((w) => w.kg)
              .toList()
              .reversed
              .take(12)
              .toList()
              .reversed
              .toList(),
          height: 130,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final t in _dates()) Text(t, style: outfit(11, color: C.mute)),
          ],
        ),
        const SizedBox(height: 20),
        label('ULTIME MISURAZIONI · MI SCALE 2 SINCRONIZZATA', ls: 1.4),
        const SizedBox(height: 4),
        for (final (i, w) in store.weights.reversed.take(3).toList().indexed)
          _row(fmtWhen(w.at), '${fmtKg(w.kg)} kg', last: i == 2),
      ],
    ),
  );
}

// ----------------------------------------------------------- BENESSERE
class BenesserePage extends StatelessWidget {
  const BenesserePage({super.key});
  Widget _check({bool ok = true, bool none = false}) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(
      color: (ok || none) ? C.chip : C.badBg,
      shape: BoxShape.circle,
      border: (ok || none) ? null : Border.all(color: const Color(0xFFE2655C)),
    ),
    child: none
        ? null
        : Icon(
            ok ? Icons.check : Icons.close,
            size: 14,
            color: ok ? C.accent : C.bad,
          ),
  );
  Widget _line(String t, String sub, String v, {bool ok = true}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(t, style: outfit(15)),
              Text(sub, style: outfit(11, color: C.mute)),
            ],
          ),
        ),
        Text(v, style: outfit(14)),
        const SizedBox(width: 10),
        _check(ok: ok),
      ],
    ),
  );
  String _dietText() {
    final d = DateTime.now();
    final st = store.dietState(d);
    if (st == null) return 'niente registrato';
    final t = ['tetto ok', 'cheat day', 'oltre il tetto'][st];
    return store.hasNova4(d) ? '$t · NOVA 4' : t;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) => PhonePage(
    title: 'BENESSERE · OGGI',
    right: fmtHeader(DateTime.now()),
    dock: Section.benessere,
    dockLabel: 'Registra giornata',
    onDockActive: () => Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const RegistraGiornataPage())),
    body: ListView(
      padding: EdgeInsets.zero,
      children: [
        const SizedBox(height: 26),
        Text(
          'Giornata\nin sintesi',
          style: outfit(44, w: FontWeight.w300, ls: -.4, h: 1.1),
        ),
        _line(
          'Dieta',
          'dal Cibo',
          _dietText(),
          ok:
              store.dietState(DateTime.now()) != 2 &&
              !store.hasNova4(DateTime.now()),
        ),
        _line(
          'Corsa',
          'da Sport',
          store.runKmOn(DateTime.now()) > 0
              ? '${store.runKmOn(DateTime.now()).toStringAsFixed(2)} km'
              : 'nessuna',
        ),
        _line(
          'Passi',
          'obiettivo ${fmtInt(store.stepsGoal)} · da Movimento',
          fmtInt(store.stepsOn(DateTime.now())),
          ok: store.stepsGoalMet(DateTime.now()),
        ),
        const SizedBox(height: 12),
        Bar((store.stepsOn(DateTime.now()) / store.stepsGoal).clamp(0.0, 1.0)),
        const SizedBox(height: 18),
        label('PASSI DELLA SETTIMANA', ls: 1.5),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in store.weekOf(DateTime.now()))
              _check(
                ok: store.stepsGoalMet(d),
                none: d.isAfter(DateTime.now()),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in ['L', 'M', 'M', 'G', 'V', 'S', 'D'])
              SizedBox(
                width: 30,
                child: Center(
                  child: Text(d, style: outfit(11, color: C.mute)),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        StatRow(
          [
            ('Dieta', '${store.dietOkDays(DateTime.now())}/7'),
            (
              'Movimento',
              '${store.weekOf(DateTime.now()).where((d) => store.runKmOn(d) > 0).length}/7',
            ),
            (
              'Passi',
              '${store.weekOf(DateTime.now()).where(store.stepsGoalMet).length}/7',
            ),
          ],
          dotValue: true,
          valueSize: 26,
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (t, pg) in <(String, Widget)>[
              ('Prospetto', const ProspettoPage()),
              ('Obiettivi', const ObiettiviPage()),
              ('Calendario', const CalendarioPage()),
              ('Ricordi', const RicordiPage()),
              ('Riepilogo', const RiepilogoSettimanaPage()),
              ('Mese', const RiepilogoMesePage()),
              ('Umore', const UmorePage()),
              ('Impostazioni', const ImpostazioniPage()),
              ('Primo avvio', const PrimoAvvioPage()),
              ('Orologio off', const OrologioNonCollegatoPage()),
              ('Permessi', const PermessiMancantiPage()),
              ('Offline', const OfflinePage()),
              ('Orologio', const OrologioPage()),
              ('Widget', const WidgetPage()),
              ('Orologio corsa', const OrologioCorsaPage()),
              ('Orologio movimento', const OrologioMovimentoPage()),
              ('Quadranti', const OrologioQuadrantiPage()),
              ('Obiettivo passi', const ObiettivoPassiPage()),
              ('Camminata', const CamminataRilevataPage()),
              ('Riepilogo camminata', const RiepilogoCamminataPage()),
              ('Fonte passi', const FontePassiPage()),
              ('Registra pasto', const RegistraPastoPage()),
              ('Bilancia', const BilanciaHotoPage()),
              ('Fuori tetto', const GiornataFuoriTettoPage()),
              ('Cheat day', const CheatDayImpostazioniPage()),
              ('Cheat day in corso', const CheatDayInCorsoPage()),
              ('Prospetto dieta', const ProspettoDietaPage()),
            ])
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => pg),
                ),
                child: Tag(t),
              ),
          ],
        ),
      ],
    ),
  );
}

// ----------------------------------------------------------------- UMORE
class UmorePage extends StatelessWidget {
  const UmorePage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) => PhonePage(
    title: '',
    right: '',
    dock: Section.benessere,
    dockLabel: 'Registra giornata',
    body: Stack(
      children: [
        Positioned(
          right: -8,
          top: 4,
          child: RotatedBox(
            quarterTurns: 1,
            child: Text(
              (store.moodOn(store.today)?.label ?? '—').toUpperCase(),
              style: outfit(13, color: C.mute, ls: 4.5),
            ),
          ),
        ),
        ListView(
          padding: EdgeInsets.zero,
          children: [
            const SizedBox(height: 30),
            Text(
              "Com'è andata\nla giornata?",
              style: outfit(50, w: FontWeight.w300, h: 1.1),
            ),
            const SizedBox(height: 20),
            const Center(child: Orb(size: 240)),
            const SizedBox(height: 22),
            Text('SABATO · 21:58', style: outfit(19, ls: 3.8)),
            const SizedBox(height: 18),
            const StatRow([
              ('Movimento', '11.02 km'),
              ('Dieta', 'Rispettata'),
              ('Obiettivi', '2 su 3'),
            ], valueSize: 15),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final f
                    in store.moodOn(store.today)?.feelings ?? <String>[])
                  Tag(f, dark: true),
              ],
            ),
            const SizedBox(height: 16),
            const Spark([3, 4, 2, 5, 3.5, 5.5, 5], height: 90),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final d in ['L', 'M', 'M', 'G', 'V', 'S', 'D'])
                  Text(d, style: outfit(10, color: C.mute)),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
