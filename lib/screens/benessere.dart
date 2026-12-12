import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cibo.dart';

const _orange = Color(0xFFD9822B);
const _badRing = Color(0xFFE2655C);
const _lav1 = Color(0xFFF3D3EA);
const _lav2 = Color(0xFFDCCDF5);

SubPage _page(
  String right,
  List<Widget> kids, {
  String? dockLabel = 'Registra giornata',
  Widget? bottom,
  String title = 'BENESSERE',
  VoidCallback? onDock,
}) => SubPage(
  title,
  right,
  kids,
  section: Section.benessere,
  dockLabel: dockLabel,
  bottom: bottom,
  onDock: onDock,
);

Widget _lbl(String t, {double top = 16}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: label(t, ls: 1.5),
);

Widget _seg(List<String> items, int active) => Container(
  margin: const EdgeInsets.only(top: 18),
  padding: const EdgeInsets.all(4),
  decoration: BoxDecoration(
    color: C.chip,
    borderRadius: BorderRadius.circular(22),
  ),
  child: Row(
    children: [
      for (final (i, t) in items.indexed)
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 9),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i == active ? C.dark : null,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              t,
              style: outfit(13, color: i == active ? Colors.white : C.ink),
            ),
          ),
        ),
    ],
  ),
);

Widget _chip(String t, bool on, {double fs = 13}) => Container(
  padding: EdgeInsets.symmetric(horizontal: fs > 12 ? 14 : 12, vertical: 8),
  decoration: BoxDecoration(
    color: on ? C.dark : C.chip,
    borderRadius: BorderRadius.circular(19),
  ),
  child: Text(t, style: outfit(fs, color: on ? Colors.white : C.ink)),
);

/// Pallino di stato: 0 = fatto, 1 = non rispettato, 2 = vuoto.
Widget _state(int s, {double size = 30}) => Container(
  width: size,
  height: size,
  decoration: BoxDecoration(
    color: s == 0 ? C.chip : (s == 1 ? C.badBg : null),
    shape: BoxShape.circle,
    border: s == 0 ? null : Border.all(color: s == 1 ? _badRing : C.line),
  ),
  child: s == 2
      ? null
      : Icon(
          s == 0 ? Icons.check : Icons.close,
          size: size * .45,
          color: s == 0 ? C.accent : C.bad,
        ),
);

Widget _week(List<int> st, {double size = 30}) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [for (final s in st) _state(s, size: size)],
);

Widget _days({double w = 30}) => Padding(
  padding: const EdgeInsets.only(top: 4),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final d in ['L', 'M', 'M', 'G', 'V', 'S', 'D'])
        SizedBox(
          width: w,
          child: Center(
            child: Text(d, style: outfit(11, color: C.mute)),
          ),
        ),
    ],
  ),
);

Widget _bigStats(
  List<(String, String)> items, {
  double size = 26,
  double pad = 14,
  double top = 16,
}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: Container(
    padding: EdgeInsets.symmetric(vertical: pad),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .35),
      border: const Border.symmetric(horizontal: BorderSide(color: C.line)),
    ),
    child: IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(
              child: Column(
                children: [
                  Text(items[i].$1, style: outfit(11, color: C.mute)),
                  Text(items[i].$2, style: ndot(size)),
                ],
              ),
            ),
            if (i < items.length - 1)
              const VerticalDivider(width: 1, color: C.line),
          ],
        ],
      ),
    ),
  ),
);

// Linea dell'umore giornaliero: un punto per giorno (0..4, 4 in alto).
class _MoodLine extends CustomPainter {
  final List<int?> v;
  const _MoodLine(this.v);
  @override
  void paint(Canvas c, Size s) {
    if (v.isEmpty) return;
    final n = v.length;
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      final m = v[i];
      if (m == null) continue;
      final x = n == 1 ? s.width / 2 : s.width * (.05 + .9 * i / (n - 1));
      final y = s.height * (.1 + .6 * (1 - m / 4));
      pts.add(Offset(x, y));
    }
    if (pts.isEmpty) return;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final a = pts[i - 1], b = pts[i];
      final mx = (a.dx + b.dx) / 2;
      path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
    }
    c.drawPath(
      path,
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    var best = pts.first;
    for (final p in pts) {
      if (p.dy < best.dy) best = p;
      c.drawCircle(p, 2.6, Paint()..color = C.ink);
    }
    c.drawCircle(best, 10, Paint()..color = C.accent2.withValues(alpha: .4));
    c.drawCircle(best, 4, Paint()..color = C.ink);
  }

  @override
  bool shouldRepaint(covariant _MoodLine o) => true;
}

Widget _moodChart(List<int?> v, {double h = 100}) => SizedBox(
  height: h,
  width: double.infinity,
  child: CustomPaint(painter: _MoodLine(v)),
);

/// Dati di una settimana, pronti per i grafici.
class _WeekData {
  final List<DateTime> days;
  _WeekData(DateTime d) : days = store.weekOf(d);
  List<int?> get moods => [for (final d in days) store.moodValue(d)];
  List<int> get diet => [
    for (final d in days)
      switch (store.dietState(d)) {
        null => 2,
        0 => store.hasNova4(d) ? 1 : 0,
        _ => 1,
      },
  ];

  /// null = nessun dato, true = obiettivo passi raggiunto.
  List<bool?> get move => [
    for (final d in days) store.stepsOn(d) == 0 ? null : store.stepsGoalMet(d),
  ];
  int get dietOk => diet.where((x) => x == 0).length;
  int get moveOk => move.where((x) => x == true).length;
  int get moodDays => moods.where((x) => x != null).length;
  String get avgLabel => Store.moodLabelFor(store.avgMood(days));
  String get range =>
      '${days.first.day} – ${fmtShort(days.last).toUpperCase()}';
}

Widget _moveDots(List<bool?> m) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: 13),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final x in m)
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: x == true ? C.accent : null,
            shape: BoxShape.circle,
            border: x == true
                ? null
                : Border.all(color: x == false ? C.bad : C.line, width: 1.5),
          ),
        ),
    ],
  ),
);

Widget _feelChips(Iterable<DateTime> days) {
  final top = store.topFeelings(days);
  if (top.isEmpty) {
    return Text(
      'Nessun sentimento registrato',
      style: outfit(12, color: C.mute),
    );
  }
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final (i, e) in top.indexed) _chip('${e.key} ×${e.value}', i == 0),
    ],
  );
}

// ------------------------------------------------------------ PROSPETTO
class ProspettoPage extends StatelessWidget {
  const ProspettoPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final w = _WeekData(store.today);
      return _page(w.range, title: 'PROSPETTO', [
        subTitle(
          'Una settimana\n${w.avgLabel == '—' ? 'da riempire' : 'da ${w.avgLabel.toLowerCase()}'}',
          size: 44,
        ),
        const SizedBox(height: 8),
        Text('Umore medio: ${w.avgLabel}', style: outfit(12, color: C.mute)),
        const SizedBox(height: 20),
        _moodChart(w.moods),
        _days(w: 34),
        _lbl('DIETA RISPETTATA'),
        const SizedBox(height: 8),
        _week(w.diet, size: 34),
        _lbl('MOVIMENTO', top: 14),
        const SizedBox(height: 8),
        _moveDots(w.move),
        _bigStats(
          [
            ('dieta', '${w.dietOk}/7'),
            ('movimento', '${w.moveOk}/7'),
            ('umore', '${w.moodDays}/7'),
          ],
          size: 28,
          top: 18,
        ),
        const SizedBox(height: 16),
        _feelChips(w.days),
      ]);
    },
  );
}

// ------------------------------------------------------------ REGISTRA GIORNATA
class RegistraGiornataPage extends StatefulWidget {
  const RegistraGiornataPage({super.key});
  @override
  State<RegistraGiornataPage> createState() => _RegistraGiornataState();
}

class _RegistraGiornataState extends State<RegistraGiornataPage> {
  late int mood = store.moodOn(store.today)?.mood ?? 2;
  late final Set<String> feelings = {...?store.moodOn(store.today)?.feelings};
  Widget _face(String t, int sel, int i) => GestureDetector(
    onTap: () => setState(() => mood = i),
    child: Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: sel == i ? C.dark : C.chip,
            shape: BoxShape.circle,
          ),
          child: Icon(
            switch (i) {
              0 => Icons.sentiment_dissatisfied_outlined,
              1 => Icons.sentiment_neutral_outlined,
              2 => Icons.sentiment_satisfied_outlined,
              3 => Icons.sentiment_satisfied_alt_outlined,
              _ => Icons.sentiment_very_satisfied_outlined,
            },
            size: 24,
            color: sel == i ? Colors.white : C.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(t, style: outfit(11, color: C.mute)),
      ],
    ),
  );
  Widget _ro(String n, String d) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: C.chip,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.check, size: 16, color: C.accent),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n, style: outfit(13)),
              Text(d, style: outfit(10, color: C.mute)),
            ],
          ),
        ],
      ),
    ),
  );
  Widget _sq(IconData i) => Container(
    width: 64,
    height: 64,
    decoration: BoxDecoration(
      color: C.chip,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Icon(i, size: 22, color: C.ink),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'REGISTRA GIORNATA',
    'LUN 9 NOV',
    dock: false,
    bottom: WideButton(
      'Salva giornata',
      Icons.arrow_forward,
      onTap: () {
        store.setMood(MoodEntry(store.today, mood, feelings.toList()));
        Navigator.pop(context);
      },
    ),
    [
      subTitle("Com'è andata\nla giornata?", size: 46),
      const SizedBox(height: 22),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (i, t) in [
            'Male',
            'Così così',
            'Sereno',
            'Bene',
            'Top',
          ].indexed)
            _face(t, mood, i),
        ],
      ),
      _lbl('CHE SENTIMENTI HAI PROVATO?', top: 22),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final t in [
            'Motivato',
            'Grato',
            'Stanco',
            'Ansioso',
            'Orgoglioso',
            'Calmo',
          ])
            GestureDetector(
              onTap: () => setState(
                () =>
                    feelings.contains(t) ? feelings.remove(t) : feelings.add(t),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: feelings.contains(t) ? C.dark : C.chip,
                  borderRadius: BorderRadius.circular(19),
                ),
                child: Text(
                  t,
                  style: outfit(
                    13,
                    color: feelings.contains(t) ? Colors.white : C.ink,
                  ),
                ),
              ),
            ),
        ],
      ),
      _lbl("DAL RESTO DELL'APP · SOLA LETTURA", top: 22),
      const SizedBox(height: 10),
      Row(
        children: [
          _ro('Dieta', 'kcal ok · no NOVA 4'),
          const SizedBox(width: 8),
          _ro('Movimento', 'Corsa 6.02 km'),
        ],
      ),
      _lbl('NOTA, VOCALE E RICORDO', top: 20),
      const SizedBox(height: 10),
      Row(
        children: [
          Expanded(
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: C.line),
              ),
              child: Text(
                'Scrivi una nota sulla giornata…',
                style: outfit(13, color: C.mute),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _sq(Icons.mic_none),
          const SizedBox(width: 10),
          _sq(Icons.photo_camera_outlined),
        ],
      ),
    ],
  );
}

// ------------------------------------------------------------ OBIETTIVI
const _goalIcons = [
  Icons.directions_run,
  Icons.block,
  Icons.home_outlined,
  Icons.directions_walk,
  Icons.water_drop_outlined,
  Icons.dark_mode_outlined,
  Icons.menu_book_outlined,
  Icons.favorite_border,
];

String _goalTag(Goal g) =>
    '${g.category} · ${g.isAuto ? 'automatico' : 'manuale'}';

class ObiettiviPage extends StatefulWidget {
  const ObiettiviPage({super.key});
  @override
  State<ObiettiviPage> createState() => _ObiettiviState();
}

class _ObiettiviState extends State<ObiettiviPage> {
  String filter = 'Tutti';
  Widget _g(BuildContext c, Goal g) {
    final done = store.goalWeekDone(g, store.today);
    return GestureDetector(
      onTap: () => Navigator.push(
        c,
        MaterialPageRoute(builder: (_) => ObiettivoDettaglioPage(goalId: g.id)),
      ),
      child: Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: C.glass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.line),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: C.chip,
                shape: BoxShape.circle,
              ),
              child: Icon(_goalIcons[g.icon], size: 22, color: C.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.name, style: outfit(15)),
                  const SizedBox(height: 2),
                  Text(g.desc, style: outfit(11, color: C.mute)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < g.perWeek; i++)
                        Container(
                          width: 9,
                          height: 9,
                          margin: const EdgeInsets.only(right: 5),
                          decoration: BoxDecoration(
                            color: i < done ? C.accent : C.line,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 1),
                          child: Text(
                            _goalTag(g),
                            overflow: TextOverflow.ellipsis,
                            style: outfit(11, color: C.mute),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text('$done/${g.perWeek}', style: ndot(24, ls: 1)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final week = store.weekOf(store.today);
      final list = store.goals
          .where((g) => filter == 'Tutti' || g.category == filter)
          .toList();
      return _page(
        '${week.first.day} – ${fmtShort(week.last).toUpperCase()}',
        title: 'OBIETTIVI',
        dockLabel: 'Nuovo',
        onDock: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const NuovoObiettivoPage()),
        ),
        [
          subTitle('I tuoi\nobiettivi', size: 44, top: 24),
          const SizedBox(height: 8),
          Text(
            'Settimana in corso · ${store.goals.length} attivi',
            style: outfit(12, color: C.mute),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in ['Tutti', 'Sport', 'Cibo', 'Movimento'])
                GestureDetector(
                  onTap: () => setState(() => filter = t),
                  child: _chip(t, filter == t),
                ),
            ],
          ),
          for (final g in list) _g(context, g),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 30),
              child: Text(
                'Nessun obiettivo. Tocca "Nuovo" per crearne uno.',
                style: outfit(13, color: C.mute),
              ),
            ),
        ],
      );
    },
  );
}

class NuovoObiettivoPage extends StatefulWidget {
  final Goal? edit;
  const NuovoObiettivoPage({super.key, this.edit});
  @override
  State<NuovoObiettivoPage> createState() => _NuovoObiettivoState();
}

class _NuovoObiettivoState extends State<NuovoObiettivoPage> {
  late final name = TextEditingController(text: widget.edit?.name ?? '');
  late final desc = TextEditingController(text: widget.edit?.desc ?? '');
  late int icon = widget.edit?.icon ?? 0;
  late String cat = widget.edit?.category ?? 'Sport';
  late int perWeek = widget.edit?.perWeek ?? 3;
  late bool auto = widget.edit?.auto ?? false;

  Widget _f(String l, TextEditingController c) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
    decoration: BoxDecoration(
      color: C.glass,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: TextField(
      controller: c,
      style: outfit(15),
      decoration: InputDecoration(
        border: InputBorder.none,
        labelText: l,
        labelStyle: outfit(11, color: C.mute),
      ),
    ),
  );
  Widget _round(String t, int d) => GestureDetector(
    onTap: () => setState(() => perWeek = (perWeek + d).clamp(1, 7)),
    child: Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
      child: Text(t, style: outfit(22, w: FontWeight.w300)),
    ),
  );
  void _save() {
    final n = name.text.trim();
    if (n.isEmpty) return;
    store.saveGoal(
      Goal(
        widget.edit?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        n,
        desc.text.trim(),
        cat,
        icon,
        perWeek,
        auto,
        widget.edit?.done,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => SubPage(
    widget.edit == null ? 'NUOVO OBIETTIVO' : 'MODIFICA OBIETTIVO',
    'BENESSERE',
    dock: false,
    bottom: WideButton('Salva obiettivo', Icons.check, onTap: _save),
    [
      _lbl('ICONA', top: 22),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (final (i, ic) in _goalIcons.indexed)
            GestureDetector(
              onTap: () => setState(() => icon = i),
              child: Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: i == icon ? C.dark : C.chip,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  ic,
                  size: 24,
                  color: i == icon ? Colors.white : C.ink,
                ),
              ),
            ),
        ],
      ),
      _f('NOME', name),
      _f('DESCRIZIONE', desc),
      _lbl('CATEGORIA'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final t in ['Sport', 'Cibo', 'Movimento', 'Benessere', 'Altro'])
            GestureDetector(
              onTap: () => setState(() => cat = t),
              child: _chip(t, cat == t),
            ),
        ],
      ),
      _lbl('FREQUENZA'),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _round('−', -1),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('$perWeek', style: ndot(48, ls: 1.9)),
              const SizedBox(width: 8),
              Text('giorni a settimana', style: outfit(15)),
            ],
          ),
          _round('+', 1),
        ],
      ),
      _lbl('COME LO TRACCI'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          GestureDetector(
            onTap: () => setState(() => auto = true),
            child: _chip('Automatico', auto),
          ),
          GestureDetector(
            onTap: () => setState(() => auto = false),
            child: _chip('Manuale', !auto),
          ),
        ],
      ),
      if (auto && !Goal.autoCategories.contains(cat))
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Per questa categoria il tracciamento resta manuale.',
            style: outfit(11, color: C.mute),
          ),
        ),
    ],
  );
}

class ObiettivoDettaglioPage extends StatelessWidget {
  final String goalId;
  const ObiettivoDettaglioPage({super.key, required this.goalId});
  Widget _col(double h, Color c, String t) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: h,
            decoration: BoxDecoration(
              color: c,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(7),
                bottom: Radius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(t, style: outfit(10, color: C.mute)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final g = store.goals.where((x) => x.id == goalId).firstOrNull;
      if (g == null) return const SizedBox();
      final today = DateTime(
        store.today.year,
        store.today.month,
        store.today.day,
      );
      final week = store.weekOf(today);
      return SubPage(
        'OBIETTIVO',
        '${g.isAuto ? 'AUTOMATICO' : 'MANUALE'} · ${g.category.toUpperCase()}',
        section: Section.benessere,
        dockLabel: 'Obiettivo',
        bottom: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => NuovoObiettivoPage(edit: g),
                  ),
                ),
                child: Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: C.dark,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    'Modifica',
                    style: outfit(15, color: Colors.white),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () {
                store.deleteGoal(g);
                Navigator.pop(context);
              },
              child: Container(
                height: 50,
                padding: const EdgeInsets.symmetric(horizontal: 22),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: C.badBg,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Text('Elimina', style: outfit(15, color: C.bad)),
              ),
            ),
          ],
        ),
        [
          const SizedBox(height: 30),
          Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: C.dark,
                shape: BoxShape.circle,
              ),
              child: Icon(_goalIcons[g.icon], size: 40, color: Colors.white),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Text(
                g.name,
                style: outfit(40, w: FontWeight.w300, h: 1.1),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${g.perWeek} giorni a settimana · ${g.isAuto ? 'automatico' : 'manuale'}',
                style: outfit(12, color: C.mute),
              ),
            ),
          ),
          if (g.desc.isNotEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(g.desc, style: outfit(13, color: C.mute)),
              ),
            ),
          _lbl('QUESTA SETTIMANA', top: 36),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final d in week)
                GestureDetector(
                  onTap: g.isAuto || d.isAfter(today)
                      ? null
                      : () => store.toggleGoalDay(g, d),
                  child: _state(
                    store.goalDoneOn(g, d) ? 0 : (d.isBefore(today) ? 1 : 2),
                    size: 40,
                  ),
                ),
            ],
          ),
          _days(w: 40),
          if (!g.isAuto)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'Tocca un giorno per segnarlo fatto o no.',
                style: outfit(11, color: C.mute),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 30),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .35),
                border: const Border.symmetric(
                  horizontal: BorderSide(color: C.line),
                ),
              ),
              child: IntrinsicHeight(
                child: Row(
                  children: [
                    for (final (i, (a, b)) in [
                      (
                        '${store.goalWeekDone(g, today)}/${g.perWeek}',
                        'settimana',
                      ),
                      ('${store.goalStreak(g)}', 'giorni di fila'),
                      ('${store.goalBestStreak(g)}', 'miglior serie'),
                    ].indexed) ...[
                      Expanded(
                        child: Column(
                          children: [
                            Text(a, style: ndot(38, ls: 1.5)),
                            Text(b, style: outfit(11, color: C.mute)),
                          ],
                        ),
                      ),
                      if (i < 2) const VerticalDivider(width: 1, color: C.line),
                    ],
                  ],
                ),
              ),
            ),
          ),
          _lbl('ULTIME 4 SETTIMANE', top: 32),
          const SizedBox(height: 10),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var w = 3; w >= 0; w--)
                  () {
                    final d = today.subtract(Duration(days: 7 * w));
                    final n = store.goalWeekDone(g, d);
                    final ok = n >= g.perWeek;
                    return _col(
                      8 + 88.0 * (n / g.perWeek).clamp(0, 1),
                      ok
                          ? C.accent
                          : (w == 0 ? C.accent3 : const Color(0xFFF0B6B1)),
                      '$n/${g.perWeek}',
                    );
                  }(),
              ],
            ),
          ),
        ],
      );
    },
  );
}

// ------------------------------------------------------------ CALENDARIO
class CalendarioPage extends StatefulWidget {
  const CalendarioPage({super.key});
  @override
  State<CalendarioPage> createState() => _CalendarioState();
}

class _CalendarioState extends State<CalendarioPage> {
  late DateTime month = DateTime(store.today.year, store.today.month);
  static const _moodCols = [_lav1, _lav2, C.accent3, C.accent2, C.accent];
  static const _dark = [true, true, true, false, false];
  static const _monthNames = [
    'Gennaio',
    'Febbraio',
    'Marzo',
    'Aprile',
    'Maggio',
    'Giugno',
    'Luglio',
    'Agosto',
    'Settembre',
    'Ottobre',
    'Novembre',
    'Dicembre',
  ];
  Widget _cell(int d) {
    final day = DateTime(month.year, month.month, d);
    final mv = store.moodValue(day);
    final ds = store.dietState(day);
    final String? bdg = ds == 1
        ? '!'
        : (ds == 2 || (ds == 0 && store.hasNova4(day)) ? '✕' : null);
    final m = mv == null ? null : (_moodCols[mv], _dark[mv], bdg);
    if (m == null) {
      return Center(
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(
            child: Text(
              '$d',
              style: outfit(12, color: const Color(0xFF9A9DB8)),
            ),
          ),
        ),
      );
    }
    final badge = m.$3;
    return Center(
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: m.$1,
          shape: BoxShape.circle,
          boxShadow: badge == null
              ? null
              : [
                  BoxShadow(
                    color: badge == '!' ? const Color(0xFFFDF0E1) : C.badBg,
                    spreadRadius: 2.5,
                  ),
                  BoxShadow(
                    color: badge == '!' ? const Color(0xFFEAA95F) : _badRing,
                    spreadRadius: 4,
                  ),
                ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Text('$d', style: outfit(12, color: m.$2 ? C.ink : Colors.white)),
            if (badge != null)
              Positioned(
                right: -9,
                top: -9,
                child: Container(
                  width: 14,
                  height: 14,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badge == '!' ? _orange : C.bad,
                    shape: BoxShape.circle,
                  ),
                  child: Text(badge, style: outfit(9, color: Colors.white)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _nav(IconData i, int step) => GestureDetector(
    onTap: () =>
        setState(() => month = DateTime(month.year, month.month + step)),
    child: Container(
      width: 44,
      height: 44,
      decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
      child: Icon(i, size: 20),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final offset = DateTime(month.year, month.month, 1).weekday - 1;
    final days = store.monthDays(month);
    final dietRec = days.where((d) => store.dietState(d) != null).length;
    final dietOk = days
        .where((d) => store.dietState(d) == 0 && !store.hasNova4(d))
        .length;
    final stepsRec = days.where((d) => store.stepsOn(d) > 0).length;
    final stepsOk = days
        .where((d) => store.stepsOn(d) > 0 && store.stepsGoalMet(d))
        .length;
    return _page('UMORE', title: 'CALENDARIO', [
      Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _nav(Icons.chevron_left, -1),
            Column(
              children: [
                Text(
                  _monthNames[month.month - 1],
                  style: outfit(36, w: FontWeight.w300, h: 1.1),
                ),
                Text('${month.year}', style: outfit(12, color: C.mute)),
              ],
            ),
            _nav(Icons.chevron_right, 1),
          ],
        ),
      ),
      const SizedBox(height: 22),
      Row(
        children: [
          for (final d in ['L', 'M', 'M', 'G', 'V', 'S', 'D'])
            Expanded(
              child: Center(
                child: Text(d, style: outfit(11, color: C.mute)),
              ),
            ),
        ],
      ),
      const SizedBox(height: 10),
      GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        childAspectRatio: 390 / 7 / 36 * .9,
        children: [
          for (var i = 0; i < offset; i++) const SizedBox(),
          for (var d = 1; d <= days.length; d++) _cell(d),
        ],
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          Text('Male', style: outfit(11, color: C.mute)),
          const SizedBox(width: 8),
          for (final c in [_lav1, _lav2, C.accent3, C.accent2, C.accent])
            Container(
              width: 22,
              height: 10,
              margin: const EdgeInsets.only(right: 3),
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          const SizedBox(width: 5),
          Text('Top', style: outfit(11, color: C.mute)),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '! ',
                  style: outfit(11, color: _orange),
                ),
                TextSpan(
                  text: 'cheat day',
                  style: outfit(11, color: C.mute),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '✕ ',
                  style: outfit(11, color: C.bad),
                ),
                TextSpan(
                  text: 'dieta non rispettata',
                  style: outfit(11, color: C.mute),
                ),
              ],
            ),
          ),
        ],
      ),
      _bigStats([
        (
          'Umore medio',
          store.avgMood(days) == null
              ? '—'
              : (store.avgMood(days)! + 1).toStringAsFixed(1),
        ),
        ('Dieta', '$dietOk/$dietRec'),
        ('Passi', '$stepsOk/$stepsRec'),
      ], top: 14),
    ]);
  }
}

// ------------------------------------------------------------ RICORDI
class RicordiPage extends StatelessWidget {
  const RicordiPage({super.key});
  Widget _r(
    Color a,
    Color b,
    String when,
    String date,
    String mood,
    String note,
  ) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .65),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: C.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [a, b],
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Stack(
              children: [
                Positioned(
                  left: -30,
                  bottom: -40,
                  child: Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .3),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 24,
                  top: 20,
                  child: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .55),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(when, ls: 1.5),
                const SizedBox(height: 2),
                Text(date, style: outfit(15)),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: C.chip,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(mood, style: outfit(12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(note, style: outfit(12, color: C.mute, h: 1.4)),
      ],
    ),
  );
  static const _mesi = [
    'gennaio',
    'febbraio',
    'marzo',
    'aprile',
    'maggio',
    'giugno',
    'luglio',
    'agosto',
    'settembre',
    'ottobre',
    'novembre',
    'dicembre',
  ];
  static const _giorni = [
    'Lunedì',
    'Martedì',
    'Mercoledì',
    'Giovedì',
    'Venerdì',
    'Sabato',
    'Domenica',
  ];

  /// L'umore salvato più vicino a [daysAgo] giorni fa (entro una settimana).
  MoodEntry? _near(int daysAgo) {
    final target = DateTime.now().subtract(Duration(days: daysAgo));
    MoodEntry? best;
    var bd = 8;
    for (final m in store.moods) {
      final d = m.day.difference(target).inDays.abs();
      if (d < bd) {
        bd = d;
        best = m;
      }
    }
    return best;
  }

  Widget _from(MoodEntry m, String when, Color a, Color b) => _r(
    a,
    b,
    when,
    '${_giorni[m.day.weekday - 1]} ${m.day.day} ${_mesi[m.day.month - 1]}'
    '${m.day.year != DateTime.now().year ? ' ${m.day.year}' : ''}',
    m.feelings.isNotEmpty ? m.feelings.first : m.label,
    m.note.isEmpty ? 'Umore: ${m.label}.' : m.note,
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final tre = _near(90), anno = _near(365);
      return _page(
        'BENESSERE',
        title: 'RICORDI',
        dockLabel: 'Aggiungi ricordo',
        [
          subTitle("Un po' di\ntempo fa", size: 40, top: 24),
          const SizedBox(height: 8),
          Text(
            'Le note delle tue giornate, di 3 mesi e di un anno fa.',
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          if (tre == null && anno == null)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(
                'Ancora nessun ricordo: compariranno quando avrai registrato '
                'l’umore per qualche mese.',
                style: outfit(13, color: C.mute, h: 1.4),
              ),
            ),
          if (tre != null) _from(tre, '3 MESI FA', C.accent2, _lav1),
          if (anno != null)
            _from(anno, '1 ANNO FA', _lav1, const Color(0xFFC4B6EE)),
        ],
      );
    },
  );
}

// ------------------------------------------------------------ RIEPILOGO
class RiepilogoSettimanaPage extends StatelessWidget {
  const RiepilogoSettimanaPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final w = _WeekData(store.today);
      final prev = store.avgMood(
        store.weekOf(store.today.subtract(const Duration(days: 7))),
      );
      final cur = store.avgMood(w.days);
      final delta = (cur != null && prev != null) ? cur - prev : null;
      return _page('${w.range}', title: 'RIEPILOGO', [
        subTitle(
          'Una settimana\n${w.avgLabel == '—' ? 'da riempire' : 'da ${w.avgLabel.toLowerCase()}'}',
          size: 40,
          top: 24,
        ),
        const SizedBox(height: 8),
        Text(
          'Umore medio: ${w.avgLabel}${delta == null ? '' : ' · ${delta >= 0 ? '+' : '−'}${delta.abs().toStringAsFixed(1)} rispetto alla scorsa'}',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
        _seg(['Settimana', 'Mese'], 0),
        const SizedBox(height: 16),
        _moodChart(w.moods, h: 90),
        _days(w: 34),
        _lbl('DIETA', top: 14),
        const SizedBox(height: 6),
        _week(w.diet, size: 34),
        _lbl('MOVIMENTO', top: 12),
        const SizedBox(height: 6),
        _moveDots(w.move),
        _bigStats([
          ('Dieta', '${w.dietOk}/7'),
          ('Movimento', '${w.moveOk}/7'),
          ('Umore', '${w.moodDays}/7'),
        ], top: 14),
        const SizedBox(height: 12),
        _feelChips(w.days),
      ]);
    },
  );
}

class RiepilogoMesePage extends StatelessWidget {
  const RiepilogoMesePage({super.key});
  Widget _bar(double h, Color c, String t) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            height: h,
            decoration: BoxDecoration(
              color: c,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(6),
                bottom: Radius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(t, style: outfit(10, color: C.mute)),
        ],
      ),
    ),
  );
  static const _moodCols = [_lav1, _lav2, C.accent3, C.accent2, C.accent];
  Widget _row(String n, double f, String v, int cheat, int bad) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(
          children: [
            SizedBox(
              width: 78,
              child: Text(n, style: outfit(12, color: C.mute)),
            ),
            Expanded(child: Bar(f, height: 6)),
            SizedBox(
              width: 56,
              child: Text(
                v,
                textAlign: TextAlign.right,
                style: ndot(15, ls: .6),
              ),
            ),
          ],
        ),
      ),
      if (cheat > 0 || bad > 0)
        Padding(
          padding: const EdgeInsets.only(left: 88, top: 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  if (cheat > 0)
                    TextSpan(
                      text: '! $cheat cheat day',
                      style: outfit(11, color: _orange),
                    ),
                  if (cheat > 0)
                    TextSpan(
                      text: ' · ',
                      style: outfit(11, color: C.mute),
                    ),
                  TextSpan(
                    text: '✕ $bad non rispettati',
                    style: outfit(11, color: C.bad),
                  ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final now = store.today;
      final days = store.monthDays(now);
      final n = days.length;
      const months = [
        'GENNAIO',
        'FEBBRAIO',
        'MARZO',
        'APRILE',
        'MAGGIO',
        'GIUGNO',
        'LUGLIO',
        'AGOSTO',
        'SETTEMBRE',
        'OTTOBRE',
        'NOVEMBRE',
        'DICEMBRE',
      ];
      final avg = store.avgMood(days);
      final counts = List.filled(5, 0);
      for (final d in days) {
        final m = store.moodValue(d);
        if (m != null) counts[m]++;
      }
      final maxC = counts.reduce((a, b) => a > b ? a : b);
      final dietOk = days
          .where((d) => store.dietState(d) == 0 && !store.hasNova4(d))
          .length;
      final dietRec = days.where((d) => store.dietState(d) != null).length;
      final cheat = days.where((d) => store.dietState(d) == 1).length;
      final stepsRec = days.where((d) => store.stepsOn(d) > 0).length;
      final stepsOk = days
          .where((d) => store.stepsOn(d) > 0 && store.stepsGoalMet(d))
          .length;
      final moodRec = days.where((d) => store.moodValue(d) != null).length;
      return _page('${months[now.month - 1]} ${now.year}', title: 'RIEPILOGO', [
        subTitle(
          'Un mese\n${avg == null ? 'da riempire' : 'da ${Store.moodLabelFor(avg).toLowerCase()}'}',
          size: 40,
          top: 24,
        ),
        const SizedBox(height: 8),
        Text(
          'Umore medio: ${Store.moodLabelFor(avg)}',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
        _seg(['Settimana', 'Mese'], 1),
        const SizedBox(height: 16),
        SizedBox(
          height: 34,
          child: Row(
            children: [
              for (final d in days)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: store.moodValue(d) == null
                          ? C.chip
                          : _moodCols[store.moodValue(d)!],
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final t in ['1', '10', '20', '$n'])
                Text(t, style: outfit(10, color: C.mute)),
            ],
          ),
        ),
        _lbl('COME TI SEI SENTITO', top: 14),
        const SizedBox(height: 8),
        SizedBox(
          height: 70,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < 5; i++)
                _bar(
                  maxC == 0 ? 4 : 10 + 56.0 * counts[i] / maxC,
                  _moodCols[i],
                  '${counts[i]}',
                ),
            ],
          ),
        ),
        _lbl('GIORNI NEL MESE', top: 14),
        _row(
          'Dieta',
          dietRec == 0 ? 0 : dietOk / n,
          '$dietOk/$n',
          cheat,
          dietRec - dietOk - cheat < 0 ? 0 : dietRec - dietOk - cheat,
        ),
        _row(
          'Passi',
          stepsRec == 0 ? 0 : stepsOk / n,
          '$stepsOk/$n',
          0,
          stepsRec - stepsOk,
        ),
        _row('Umore', moodRec / n, '$moodRec/$n', 0, 0),
        const SizedBox(height: 26),
        _feelChips(days),
      ]);
    },
  );
}
