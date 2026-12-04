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
}) => SubPage(
  title,
  right,
  kids,
  section: Section.benessere,
  dockLabel: dockLabel,
  bottom: bottom,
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

// Linea dell'umore giornaliero (valori 0-1, 1 = in alto).
class _MoodLine extends CustomPainter {
  final double h;
  const _MoodLine(this.h);
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 334;
    final ky = s.height / 100;
    final p = Path()
      ..moveTo(17 * k, 50 * ky)
      ..cubicTo(42 * k, 50 * ky, 42 * k, 30 * ky, 67 * k, 30 * ky)
      ..cubicTo(92 * k, 30 * ky, 92 * k, 30 * ky, 117 * k, 30 * ky)
      ..cubicTo(142 * k, 30 * ky, 142 * k, 70 * ky, 167 * k, 70 * ky)
      ..cubicTo(192 * k, 70 * ky, 192 * k, 30 * ky, 217 * k, 30 * ky)
      ..cubicTo(242 * k, 30 * ky, 242 * k, 10 * ky, 267 * k, 10 * ky)
      ..cubicTo(292 * k, 10 * ky, 292 * k, 50 * ky, 317 * k, 50 * ky);
    c.drawPath(
      p,
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    for (final x in [17, 67, 117, 167, 217, 317]) {
      final y = {17: 50, 67: 30, 117: 30, 167: 70, 217: 30, 317: 50}[x]!;
      c.drawCircle(Offset(x * k, y * ky), 2.6, Paint()..color = C.ink);
    }
    c.drawCircle(
      Offset(267 * k, 10 * ky),
      10,
      Paint()..color = C.accent2.withValues(alpha: .4),
    );
    c.drawCircle(Offset(267 * k, 10 * ky), 4, Paint()..color = C.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

Widget _moodChart({double h = 100}) => SizedBox(
  height: h,
  width: double.infinity,
  child: CustomPaint(painter: _MoodLine(h)),
);

// ------------------------------------------------------------ PROSPETTO
class ProspettoPage extends StatelessWidget {
  const ProspettoPage({super.key});
  @override
  Widget build(BuildContext context) => _page('2 – 8 NOV', title: 'PROSPETTO', [
    subTitle('Una settimana\nserena', size: 44),
    const SizedBox(height: 8),
    Text(
      'Umore medio: Sereno · settimana 45',
      style: outfit(12, color: C.mute),
    ),
    const SizedBox(height: 20),
    _moodChart(),
    _days(w: 34),
    _lbl('DIETA RISPETTATA'),
    const SizedBox(height: 8),
    _week([0, 0, 1, 0, 0, 1, 2].map((e) => e == 2 ? 1 : e).toList(), size: 34),
    _lbl('MOVIMENTO', top: 14),
    const SizedBox(height: 8),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final bad in [false, false, false, true, false, false, true])
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: bad ? null : C.accent,
                shape: BoxShape.circle,
                border: bad ? Border.all(color: C.bad, width: 1.5) : null,
              ),
            ),
        ],
      ),
    ),
    _bigStats(
      [('dieta', '5/7'), ('movimento', '5/7'), ('obiettivi', '14/21')],
      size: 28,
      top: 18,
    ),
    const SizedBox(height: 16),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chip('Motivato ×4', true),
        _chip('Grato ×3', false),
        _chip('Stanco ×2', false),
      ],
    ),
  ]);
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
class _Goal {
  final IconData icon;
  final String name, desc, tag;
  final int done, total;
  const _Goal(this.icon, this.name, this.desc, this.tag, this.done, this.total);
}

class ObiettiviPage extends StatelessWidget {
  const ObiettiviPage({super.key});
  static const goals = [
    _Goal(
      Icons.directions_run,
      'Corsa',
      '3 uscite a settimana verso la mezza',
      'Sport · automatico',
      2,
      3,
    ),
    _Goal(
      Icons.block,
      'No dolci',
      'Niente zuccheri aggiunti',
      'Cibo · automatico',
      4,
      5,
    ),
    _Goal(
      Icons.directions_walk,
      '10.000 passi',
      'Obiettivo giornaliero',
      'Movimento · automatico',
      5,
      7,
    ),
  ];
  Widget _g(BuildContext c, _Goal g) => GestureDetector(
    onTap: () => Navigator.push(
      c,
      MaterialPageRoute(builder: (_) => const ObiettivoDettaglioPage()),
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
            child: Icon(g.icon, size: 22, color: C.accent),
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
                    for (var i = 0; i < g.total; i++)
                      Container(
                        width: 9,
                        height: 9,
                        margin: const EdgeInsets.only(right: 5),
                        decoration: BoxDecoration(
                          color: i < g.done ? C.accent : C.line,
                          shape: BoxShape.circle,
                        ),
                      ),
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 1),
                        child: Text(
                          g.tag,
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
          Text('${g.done}/${g.total}', style: ndot(24, ls: 1)),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) =>
      _page('9 – 15 NOV', title: 'OBIETTIVI', dockLabel: 'Nuovo', [
        subTitle('I tuoi\nobiettivi', size: 44, top: 24),
        const SizedBox(height: 8),
        Text('Settimana in corso · 3 attivi', style: outfit(12, color: C.mute)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('Tutti', true),
            _chip('Sport', false),
            _chip('Cibo', false),
            _chip('Movimento', false),
          ],
        ),
        for (final g in goals) _g(context, g),
      ]);
}

class NuovoObiettivoPage extends StatelessWidget {
  const NuovoObiettivoPage({super.key});
  Widget _f(String l, String v) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: C.glass,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(l, size: 10, ls: 1.4),
        const SizedBox(height: 3),
        Text(v, style: outfit(15)),
      ],
    ),
  );
  Widget _round(String t) => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
    child: Text(t, style: outfit(22, w: FontWeight.w300)),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'NUOVO OBIETTIVO',
    'BENESSERE',
    dock: false,
    bottom: const WideButton('Salva obiettivo', Icons.check),
    [
      _lbl('ICONA', top: 22),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        alignment: WrapAlignment.spaceBetween,
        children: [
          for (final (i, ic) in [
            Icons.directions_run,
            Icons.block,
            Icons.home_outlined,
            Icons.directions_walk,
            Icons.water_drop_outlined,
            Icons.dark_mode_outlined,
            Icons.menu_book_outlined,
            Icons.favorite_border,
          ].indexed)
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: i == 1 ? C.dark : C.chip,
                shape: BoxShape.circle,
              ),
              child: Icon(ic, size: 24, color: i == 1 ? Colors.white : C.ink),
            ),
        ],
      ),
      _f('NOME', 'No dolci'),
      _f('DESCRIZIONE', 'Niente zuccheri aggiunti né ultra-processati dolci'),
      _lbl('CATEGORIA'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (t, o) in [
            ('Sport', false),
            ('Cibo', true),
            ('Movimento', false),
            ('Benessere', false),
            ('Altro', false),
          ])
            _chip(t, o),
        ],
      ),
      _lbl('FREQUENZA'),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _round('−'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('5', style: ndot(48, ls: 1.9)),
              const SizedBox(width: 8),
              Text('giorni a settimana', style: outfit(15)),
            ],
          ),
          _round('+'),
        ],
      ),
      _lbl('COME LO TRACCI'),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [_chip('Automatico', true), _chip('Manuale', false)],
      ),
    ],
  );
}

class ObiettivoDettaglioPage extends StatelessWidget {
  const ObiettivoDettaglioPage({super.key});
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
  Widget build(BuildContext context) => SubPage(
    'OBIETTIVO',
    'COSTRUITO · CIBO',
    section: Section.benessere,
    dockLabel: 'Obiettivo',
    bottom: Row(
      children: [
        Expanded(
          child: Container(
            height: 50,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: C.dark,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Text('Modifica', style: outfit(15, color: Colors.white)),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: C.badBg,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text('Elimina', style: outfit(15, color: C.bad)),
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
          child: const Icon(Icons.block, size: 40, color: Colors.white),
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(
            'No dolci',
            style: outfit(40, w: FontWeight.w300, h: 1.1),
          ),
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '5 giorni a settimana · automatico',
            style: outfit(12, color: C.mute),
          ),
        ),
      ),
      Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Text(
            'Niente zuccheri aggiunti né ultra-processati dolci',
            style: outfit(13, color: C.mute),
          ),
        ),
      ),
      _lbl('QUESTA SETTIMANA', top: 36),
      const SizedBox(height: 10),
      _week([0, 0, 1, 0, 0, 2, 2], size: 40),
      _days(w: 40),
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
                  ('4/5', 'settimana'),
                  ('2', 'giorni di fila'),
                  ('11', 'miglior serie'),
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
            _col(96, C.accent3, '5/5'),
            _col(58, const Color(0xFFF0B6B1), '3/5'),
            _col(96, C.accent3, '5/5'),
            _col(77, C.accent, '4/5'),
          ],
        ),
      ),
    ],
  );
}

// ------------------------------------------------------------ CALENDARIO
class CalendarioPage extends StatelessWidget {
  const CalendarioPage({super.key});
  // giorno -> (colore, testo scuro?, badge)
  static const _mood = {
    1: (C.accent3, true, null),
    2: (C.accent2, false, null),
    3: (C.accent2, false, null),
    4: (C.accent3, true, '!'),
    5: (_lav2, true, '✕'),
    6: (C.accent, false, null),
    7: (C.accent2, false, null),
    8: (C.accent3, true, '✕'),
    9: (C.accent2, false, null),
  };
  Widget _cell(int d) {
    final m = _mood[d];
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

  Widget _nav(IconData i) => Container(
    width: 44,
    height: 44,
    decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
    child: Icon(i, size: 20),
  );
  @override
  Widget build(BuildContext context) {
    const offset = 6; // il 1 novembre 2026 è una domenica
    return _page('UMORE', title: 'CALENDARIO', [
      Padding(
        padding: const EdgeInsets.only(top: 44),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _nav(Icons.chevron_left),
            Column(
              children: [
                Text('Novembre', style: outfit(36, w: FontWeight.w300, h: 1.1)),
                Text('2026', style: outfit(12, color: C.mute)),
              ],
            ),
            _nav(Icons.chevron_right),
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
          for (var d = 1; d <= 30; d++) _cell(d),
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
        ('Umore medio', '3.7'),
        ('Dieta', '6/9'),
        ('Movimento', '7/9'),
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
  @override
  Widget build(BuildContext context) =>
      _page('BENESSERE', title: 'RICORDI', dockLabel: 'Aggiungi ricordo', [
        subTitle("Un po' di\ntempo fa", size: 40, top: 24),
        const SizedBox(height: 8),
        Text(
          'Le foto e le note delle tue giornate, ogni 3 mesi e ogni anno.',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
        _r(
          C.accent2,
          _lav1,
          '3 MESI FA',
          'Domenica 9 agosto',
          'Motivato',
          'Prima uscita lunga dopo le ferie. Fatica, ma bella sensazione.',
        ),
        _r(
          _lav1,
          const Color(0xFFC4B6EE),
          '1 ANNO FA',
          'Domenica 9 novembre 2025',
          'Sereno',
          'Giornata tranquilla. Mi ripromettevo di iniziare a correre di più.',
        ),
      ]);
}

// ------------------------------------------------------------ RIEPILOGO
class RiepilogoSettimanaPage extends StatelessWidget {
  const RiepilogoSettimanaPage({super.key});
  @override
  Widget build(BuildContext context) =>
      _page('SETTIMANA 45 · 2–8 NOV', title: 'RIEPILOGO', [
        subTitle('Una settimana\nserena', size: 40, top: 24),
        const SizedBox(height: 8),
        Text(
          'Umore medio: Sereno · +0.4 rispetto alla scorsa',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
        _seg(['Settimana', 'Mese'], 0),
        const SizedBox(height: 16),
        _moodChart(h: 90),
        _days(w: 34),
        _lbl('DIETA', top: 14),
        const SizedBox(height: 6),
        _week([0, 0, 0, 1, 0, 0, 1], size: 34),
        _lbl('MOVIMENTO', top: 12),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final bad in [false, false, false, true, false, false, true])
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: bad ? null : C.accent,
                    shape: BoxShape.circle,
                    border: bad ? Border.all(color: C.bad, width: 1.5) : null,
                  ),
                ),
            ],
          ),
        ),
        _bigStats([
          ('Dieta', '5/7'),
          ('Movimento', '5/7'),
          ('Obiettivi', '14/21'),
        ], top: 14),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('Motivato ×4', true),
            _chip('Grato ×3', false),
            _chip('Stanco ×2', false),
          ],
        ),
      ]);
}

class RiepilogoMesePage extends StatelessWidget {
  const RiepilogoMesePage({super.key});
  static const _cols = [
    C.accent3,
    C.accent2,
    C.accent2,
    C.accent3,
    _lav2,
    C.accent,
    C.accent2,
    C.accent3,
    C.accent2,
    C.accent2,
    C.accent,
    C.accent3,
    C.accent2,
    C.accent2,
    _lav2,
    C.accent3,
    C.accent2,
    C.accent,
    C.accent2,
    C.accent2,
    C.accent3,
    C.accent2,
    C.accent,
    C.accent2,
    C.accent3,
    C.accent2,
    C.accent2,
    C.accent2,
    C.accent,
    C.accent2,
    C.accent2,
  ];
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
  Widget _row(String n, double f, String v, String sub) => Column(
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
      Padding(
        padding: const EdgeInsets.only(left: 88, top: 4),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                if (sub.contains('cheat'))
                  TextSpan(
                    text: '! 3 cheat day',
                    style: outfit(11, color: _orange),
                  ),
                if (sub.contains('cheat'))
                  TextSpan(
                    text: ' · ',
                    style: outfit(11, color: C.mute),
                  ),
                TextSpan(
                  text: '✕ ${sub.replaceAll('cheat|', '')}',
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
  Widget build(BuildContext context) =>
      _page('OTTOBRE 2026', title: 'RIEPILOGO', [
        subTitle('Un mese\nin crescita', size: 40, top: 24),
        const SizedBox(height: 8),
        Text(
          'Umore medio: Bene · +0.3 rispetto a settembre',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
        _seg(['Settimana', 'Mese'], 1),
        const SizedBox(height: 16),
        SizedBox(
          height: 34,
          child: Row(
            children: [
              for (final c in _cols)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: c,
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
              for (final t in ['1', '10', '20', '31'])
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
              _bar(16, _lav1, '2'),
              _bar(21, _lav2, '3'),
              _bar(56, C.accent3, '10'),
              _bar(66, C.accent2, '12'),
              _bar(26, C.accent, '4'),
            ],
          ),
        ),
        _lbl('GIORNI NEL MESE', top: 14),
        _row('Dieta', .71, '22/31', 'cheat|6 non rispettati'),
        _row('Corsa', .81, '25/31', '6 non rispettati'),
        _row('Passi', .68, '21/31', '10 non rispettati'),
        _row('Obiettivi', .68, '68/100', '32 non rispettati'),
        const SizedBox(height: 26),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _chip('Motivato ×14', true),
            _chip('Grato ×9', false),
            _chip('Stanco ×7', false),
          ],
        ),
      ]);
}
