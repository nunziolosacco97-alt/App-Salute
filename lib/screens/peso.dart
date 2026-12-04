import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cibo.dart';

const _green = Color(0xFF2F9E63);
const _orange = Color(0xFFD9822B);
const _blue = Color(0xFF5A8EE6);

Widget _lbl(String t, {double top = 16}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: label(t, ls: 1.5),
);

/// Riga pillola: pallino, nome, valore a destra.
Widget _pillRow(
  Color dot,
  String name,
  String mid,
  String end, {
  bool on = false,
  double endW = 84,
  Color? endColor,
}) => Container(
  height: 42,
  margin: const EdgeInsets.only(top: 8),
  padding: const EdgeInsets.only(left: 14, right: 16),
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: on ? .75 : .55),
    borderRadius: BorderRadius.circular(21),
    border: Border.all(color: on ? dot : C.line, width: on ? 1.5 : 1),
  ),
  child: Row(
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(name, style: outfit(14))),
      Text(mid, style: outfit(12, color: C.mute)),
      SizedBox(
        width: endW,
        child: Text(
          end,
          textAlign: TextAlign.right,
          style: outfit(endColor == null ? 12 : 13, color: endColor ?? C.ink),
        ),
      ),
    ],
  ),
);

Widget _segmented(
  List<String> items,
  int active, {
  void Function(int)? onTap,
}) => Container(
  margin: const EdgeInsets.only(top: 8),
  padding: const EdgeInsets.all(4),
  decoration: BoxDecoration(
    color: C.chip,
    borderRadius: BorderRadius.circular(22),
  ),
  child: Row(
    children: [
      for (final (i, t) in items.indexed)
        Expanded(
          child: GestureDetector(
            onTap: onTap == null ? null : () => onTap(i),
            behavior: HitTestBehavior.opaque,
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
        ),
    ],
  ),
);

Widget _chip(String t, bool on, {double fs = 14}) => Container(
  padding: EdgeInsets.symmetric(horizontal: 16, vertical: fs > 13 ? 9 : 8),
  decoration: BoxDecoration(
    color: on ? C.dark : C.chip,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text(t, style: outfit(fs, color: on ? Colors.white : C.ink)),
);

Widget _round(String t, {double s = 54, double fs = 26}) => Container(
  width: s,
  height: s,
  alignment: Alignment.center,
  decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
  child: Text(t, style: outfit(fs, w: FontWeight.w300)),
);

SubPage _page(
  String right,
  List<Widget> kids, {
  String? dockLabel,
  Widget? bottom,
}) => SubPage(
  'PESO',
  right,
  kids,
  section: Section.peso,
  dockLabel: dockLabel,
  bottom: bottom,
);

// ------------------------------------------------------------ IMC
(String, Color, Color) _bmiClass(double b) {
  if (b < 18.5) return ('Sottopeso', _blue, const Color(0xFFE8F0FC));
  if (b < 25) return ('Peso forma', _green, const Color(0xFFE6F5EC));
  if (b < 30) return ('Sovrappeso', _orange, const Color(0xFFFFF1E0));
  final cls = b < 35 ? 'I' : (b < 40 ? 'II' : 'III');
  return ('Obeso · classe $cls', C.bad, C.badBg);
}

class ImcPage extends StatelessWidget {
  const ImcPage({super.key});
  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: store, builder: (context, _) => _inner());

  Widget _inner() {
    final h = store.heightCm / 100;
    final bmi = store.bmi;
    final (name, col, bg) = _bmiClass(bmi);
    final kgAt = (double b) => (b * h * h).toStringAsFixed(1);
    final idealBmi = store.idealKg / (h * h);
    final band = bmi < 18.5 ? 0 : (bmi < 25 ? 1 : (bmi < 30 ? 2 : 3));
    return _page('IMC', dockLabel: 'Altezza', [
      subTitle('Il tuo\nIMC', size: 40, top: 18),
      const SizedBox(height: 14),
      Row(
        children: [
          Text(bmi.toStringAsFixed(1), style: ndot(76, ls: 3)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: col),
                  ),
                  child: Text(name, style: outfit(13, color: col)),
                ),
                const SizedBox(height: 6),
                Text(
                  'kg/m² · ${store.weightNow.toStringAsFixed(1)} kg a ${store.heightCm} cm',
                  style: outfit(11, color: C.mute),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 26),
      SizedBox(
        height: 64,
        child: _BmiScale(bmi: bmi, ideal: idealBmi),
      ),
      _lbl('FASCE · A ${store.heightCm} CM', top: 6),
      _pillRow(
        _blue,
        'Sottopeso',
        '< 18.5',
        '< ${kgAt(18.5)} kg',
        on: band == 0,
      ),
      _pillRow(
        _green,
        'Peso forma',
        '18.5 – 24.9',
        '${kgAt(18.5)} – ${kgAt(24.9)} kg',
        on: band == 1,
      ),
      _pillRow(
        _orange,
        'Sovrappeso',
        '25 – 29.9',
        '${kgAt(25)} – ${kgAt(29.9)} kg',
        on: band == 2,
      ),
      _pillRow(C.bad, 'Obeso', '≥ 30', '≥ ${kgAt(30)} kg', on: band == 3),
      const SizedBox(height: 14),
      StatRow(
        [
          ('Altezza cm', '${store.heightCm}'),
          ('Peso kg', store.weightNow.toStringAsFixed(1)),
          ('IMC ideale', idealBmi.toStringAsFixed(1)),
        ],
        dotValue: true,
        valueSize: 24,
      ),
    ]);
  }
}

class _BmiScale extends StatelessWidget {
  final double bmi, ideal;
  const _BmiScale({required this.bmi, required this.ideal});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final w = c.maxWidth;
      double pos(double b) => ((b - 15) / 25).clamp(.03, .97);
      Widget at(double f, Widget child, {double top = 0}) => Positioned(
        left: w * f - 30,
        top: top,
        width: 60,
        child: Center(child: child),
      );
      Widget seg(double f, Color col) => Expanded(
        flex: (f * 100).round(),
        child: Container(
          height: 12,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: col.withValues(alpha: .55),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      );
      return Stack(
        children: [
          Positioned(
            top: 22,
            left: 0,
            right: 0,
            child: Row(
              children: [
                seg(.14, _blue),
                seg(.26, _green),
                seg(.20, _orange),
                seg(.40, C.bad),
              ],
            ),
          ),
          Positioned(
            left: w * pos(bmi) - 1,
            top: 14,
            child: Container(width: 2, height: 28, color: C.ink),
          ),
          Positioned(
            top: 0,
            left: bmi >= ideal ? w * pos(bmi) + 4 : null,
            right: bmi >= ideal ? null : w - w * pos(bmi) + 4,
            child: Text('oggi ${bmi.toStringAsFixed(1)}', style: outfit(11)),
          ),
          Positioned(
            left: w * pos(ideal) - 1,
            top: 14,
            child: Container(width: 2, height: 28, color: _green),
          ),
          Positioned(
            top: 0,
            left: bmi >= ideal ? null : w * pos(ideal) + 4,
            right: bmi >= ideal ? w - w * pos(ideal) + 4 : null,
            child: Text(
              'ideale ${ideal.toStringAsFixed(1)}',
              style: outfit(11, color: _green),
            ),
          ),
          at(.14, Text('18.5', style: outfit(10, color: C.mute)), top: 42),
          at(.40, Text('25', style: outfit(10, color: C.mute)), top: 42),
          at(.60, Text('30', style: outfit(10, color: C.mute)), top: 42),
        ],
      );
    },
  );
}

// ------------------------------------------------------------ COMPOSIZIONE
class ComposizionePage extends StatelessWidget {
  const ComposizionePage({super.key});
  Widget _cell(String n, String v, String u, double f, Color col, String st) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: C.glass,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: C.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n, style: outfit(11, color: C.mute)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(v, style: ndot(28, ls: 1.1)),
                const SizedBox(width: 5),
                Text(u, style: outfit(12, color: C.mute)),
              ],
            ),
            const SizedBox(height: 8),
            Bar(f, height: 4, color: col.withValues(alpha: .8)),
            const SizedBox(height: 6),
            Text(st, style: outfit(11, color: col)),
          ],
        ),
      );
  @override
  Widget build(BuildContext context) {
    final cells = [
      _cell('Grasso corporeo', '31.8', '%', .72, _orange, 'Alto'),
      _cell('Grasso viscerale', '17', 'livello', .85, C.bad, 'Molto alto'),
      _cell('Muscoli', '71.0', 'kg', .60, _green, 'Nella norma'),
      _cell('Acqua', '51.2', '%', .55, _green, 'Nella norma'),
      _cell('Ossa', '3.6', 'kg', .50, _green, 'Nella norma'),
      _cell('Proteine', '16.4', '%', .58, _green, 'Nella norma'),
      _cell('Metabolismo basale', '2.080', 'kcal', .64, _green, 'Buono'),
      _cell('Età metabolica', '41', 'anni', .70, _orange, 'Alta'),
    ];
    return _page('COMPOSIZIONE', dockLabel: 'Composizione', [
      subTitle('Composizione\ncorporea', size: 40, top: 18),
      const SizedBox(height: 8),
      Text(
        'Mi Scale 2 · Lun 9 nov · 07:12 · 110.5 kg',
        style: outfit(12, color: C.mute),
      ),
      const SizedBox(height: 18),
      for (var i = 0; i < cells.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cells[i]),
                const SizedBox(width: 10),
                Expanded(child: cells[i + 1]),
              ],
            ),
          ),
        ),
      const SizedBox(height: 2),
      Text(
        'Valori stimati dalla bilancia tramite impedenza: servono come tendenza, non come misura medica.',
        style: outfit(11, color: C.mute, h: 1.4),
      ),
    ]);
  }
}

// ------------------------------------------------------------ ETÀ DEL CORPO
class EtaCorpoPage extends StatelessWidget {
  const EtaCorpoPage({super.key});
  @override
  Widget build(BuildContext context) => _page(
    'ETÀ DEL CORPO',
    dockLabel: 'Età corpo',
    [
      subTitle('Età\ndel corpo', size: 40, top: 18),
      const SizedBox(height: 14),
      Row(
        children: [
          Text('41', style: ndot(76, ls: 3)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E6),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _orange),
                  ),
                  child: Text(
                    "+12 anni sull'età reale",
                    style: outfit(13, color: _orange),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'età reale 29 · stima Mi Scale 2',
                  style: outfit(11, color: C.mute),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      const SizedBox(height: 54, child: _AgeScale()),
      _lbl('COSA PESA DI PIÙ', top: 10),
      _pillRow(
        C.bad,
        'Grasso viscerale',
        'livello 17',
        '+7 anni',
        endW: 64,
        endColor: C.bad,
      ),
      _pillRow(
        _orange,
        'Grasso corporeo',
        '31.8 %',
        '+4 anni',
        endW: 64,
        endColor: _orange,
      ),
      _pillRow(
        _green,
        'Muscoli',
        '71.0 kg',
        '−1 anno',
        endW: 64,
        endColor: _green,
      ),
      _pillRow(
        _green,
        'Metabolismo basale',
        '2.080 kcal',
        '+2 anni',
        endW: 64,
        endColor: _green,
      ),
      const SizedBox(height: 14),
      Glass(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('ULTIME 12 SETTIMANE', style: outfit(11, color: C.mute)),
                Text('−3 anni', style: outfit(11, color: _green)),
              ],
            ),
            const SizedBox(height: 8),
            const SizedBox(
              height: 48,
              width: double.infinity,
              child: CustomPaint(painter: _AgeLine()),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('44 anni', style: outfit(11, color: C.mute)),
                Text('a 85.0 kg stimata: 33', style: outfit(11, color: C.mute)),
                Text('41 anni', style: outfit(11, color: C.mute)),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class _AgeLine extends CustomPainter {
  const _AgeLine();
  @override
  void paint(Canvas c, Size s) {
    final kx = s.width / 300, ky = s.height / 48;
    final p = Path()
      ..moveTo(2 * kx, 10 * ky)
      ..cubicTo(40 * kx, 12 * ky, 60 * kx, 16 * ky, 100 * kx, 20 * ky)
      ..cubicTo(140 * kx, 24 * ky, 170 * kx, 22 * ky, 210 * kx, 30 * ky)
      ..cubicTo(250 * kx, 36 * ky, 270 * kx, 38 * ky, 298 * kx, 40 * ky);
    c.drawPath(
      p,
      Paint()
        ..color = C.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    c.drawCircle(Offset(2 * kx, 10 * ky), 2.6, Paint()..color = C.accent);
    c.drawCircle(Offset(298 * kx, 40 * ky), 3.2, Paint()..color = C.accent);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _AgeScale extends StatelessWidget {
  const _AgeScale();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      final w = c.maxWidth;
      return Stack(
        children: [
          Positioned(
            top: 24,
            left: 0,
            right: 0,
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: C.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            top: 24,
            left: w * .225,
            width: w * .30,
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: _orange.withValues(alpha: .6),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Positioned(
            top: 18,
            left: w * .225 - 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: C.ink, width: 2),
              ),
            ),
          ),
          Positioned(
            left: w * .225 - 30,
            top: 0,
            width: 60,
            child: Center(child: Text('reale 29', style: outfit(11))),
          ),
          Positioned(
            top: 18,
            left: w * .525 - 8,
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: _orange,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: w * .525 - 30,
            top: 0,
            width: 60,
            child: Center(
              child: Text('corpo 41', style: outfit(11, color: _orange)),
            ),
          ),
          Positioned(
            left: 0,
            top: 40,
            child: Text('20', style: outfit(10, color: C.mute)),
          ),
          Positioned(
            right: 0,
            top: 40,
            child: Text('60', style: outfit(10, color: C.mute)),
          ),
        ],
      );
    },
  );
}

// ------------------------------------------------------------ ANDAMENTO
class AndamentoPesoPage extends StatefulWidget {
  const AndamentoPesoPage({super.key});
  @override
  State<AndamentoPesoPage> createState() => _AndamentoPesoState();
}

class _AndamentoPesoState extends State<AndamentoPesoPage> {
  int range = 1; // 0 = 1 mese, 1 = 3 mesi, 2 = anno
  static const _days = [30, 90, 365];

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: store, builder: (context, _) => _inner());

  Widget _inner() {
    final now = DateTime.now();
    final from = now.subtract(Duration(days: _days[range]));
    final pts = store.weights.where((w) => !w.at.isBefore(from)).toList();
    final cur = store.weightNow;
    final change = pts.length < 2 ? 0.0 : pts.last.kg - pts.first.kg;
    final weeks = _days[range] / 7;
    final perWeek = pts.length < 2 ? 0.0 : change / weeks;
    String sgn(double v) => (v > 0 ? '+' : '') + v.toStringAsFixed(1);
    return _page('ANDAMENTO', dockLabel: 'Registra peso', bottom: null, [
      subTitle('Il tuo\npercorso', size: 40, top: 18),
      _segmented(
        const ['1 mese', '3 mesi', 'Anno'],
        range,
        onTap: (i) => setState(() => range = i),
      ),
      const SizedBox(height: 14),
      Glass(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${cur.toStringAsFixed(1)} kg · oggi',
                style: outfit(11, color: C.mute),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              width: double.infinity,
              child: pts.length < 2
                  ? Center(
                      child: Text(
                        'Servono almeno due pesate nel periodo',
                        style: outfit(12, color: C.mute),
                      ),
                    )
                  : CustomPaint(painter: _PathLine(pts, from, now)),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final f in [0.0, 1 / 3, 2 / 3, 1.0])
                  Text(
                    fmtShort(
                      from.add(
                        Duration(
                          seconds: (now.difference(from).inSeconds * f).round(),
                        ),
                      ),
                    ),
                    style: outfit(11, color: C.mute),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      StatRow(
        [
          ('Attuale', cur.toStringAsFixed(1)),
          ('Ideale', store.idealKg.toStringAsFixed(1)),
          ('Mancano', store.toIdeal.toStringAsFixed(1)),
        ],
        dotValue: true,
        valueSize: 24,
      ),
      const SizedBox(height: 10),
      StatRow(
        [
          ('Nel periodo', sgn(change)),
          ('Media sett.', sgn(perWeek)),
          ('Pesate', '${pts.length}'),
        ],
        dotValue: true,
        valueSize: 24,
      ),
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        decoration: BoxDecoration(
          color: C.glass,
          borderRadius: BorderRadius.circular(34),
          border: Border.all(color: C.line),
        ),
        child: Text(
          "Le pesate arrivano dalla bilancia o dall'inserimento manuale. Il peso ideale si cambia dal profilo.",
          textAlign: TextAlign.center,
          style: outfit(12, color: C.mute, h: 1.45),
        ),
      ),
    ]);
  }
}

class _PathLine extends CustomPainter {
  final List<WeightEntry> pts;
  final DateTime from, to;
  const _PathLine(this.pts, this.from, this.to);
  @override
  void paint(Canvas c, Size s) {
    final kgs = pts.map((p) => p.kg);
    var lo = kgs.reduce((a, b) => a < b ? a : b);
    var hi = kgs.reduce((a, b) => a > b ? a : b);
    if (hi - lo < 0.5) {
      lo -= .25;
      hi += .25;
    }
    final span = to.difference(from).inSeconds.toDouble();
    Offset at(WeightEntry p) => Offset(
      8 + (s.width - 16) * (p.at.difference(from).inSeconds / span),
      12 + (s.height - 24) * (1 - (p.kg - lo) / (hi - lo)),
    );
    final path = Path()..moveTo(at(pts.first).dx, at(pts.first).dy);
    for (final p in pts.skip(1)) {
      path.lineTo(at(p).dx, at(p).dy);
    }
    c.drawPath(
      path,
      Paint()
        ..color = C.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeJoin = StrokeJoin.round,
    );
    for (final (i, p) in pts.indexed) {
      final last = i == pts.length - 1;
      final o = at(p);
      c.drawCircle(
        o,
        last ? 4.5 : 2.8,
        Paint()..color = last ? C.accent : Colors.white,
      );
      c.drawCircle(
        o,
        last ? 4.5 : 2.8,
        Paint()
          ..color = C.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PathLine o) => o.pts != pts;
}

class NuovaMisurazionePage extends StatefulWidget {
  const NuovaMisurazionePage({super.key});
  @override
  State<NuovaMisurazionePage> createState() => _NuovaMisurazioneState();
}

class _NuovaMisurazioneState extends State<NuovaMisurazionePage> {
  late double kg = store.weightNow == 0 ? 70 : store.weightNow;
  bool manual = false;
  Widget _where(IconData i, String t) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Row(
      children: [
        Icon(i, size: 18, color: C.accent),
        const SizedBox(width: 12),
        Text(t, style: outfit(14)),
      ],
    ),
  );
  Widget _step(String t, double d) => GestureDetector(
    onTap: () => setState(() => kg = ((kg + d) * 10).round() / 10),
    child: Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
      child: Text(t, style: outfit(26, w: FontWeight.w300)),
    ),
  );
  Widget _origin(String t, bool on, bool value) => GestureDetector(
    onTap: () => setState(() => manual = value),
    child: _chip(t, on),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'NUOVA MISURAZIONE',
    'PESO',
    dock: false,
    bottom: WideButton(
      'Salva misurazione',
      Icons.check,
      onTap: () {
        store.addWeight(kg, source: manual ? 'A mano' : 'Mi Scale 2');
        Navigator.pop(context);
      },
    ),
    [
      subTitle('Quanto pesi\noggi?', size: 44),
      const SizedBox(height: 8),
      Text(
        manual
            ? 'Inserisci il peso con − e +'
            : 'Con Mi Scale 2 il peso arriva da solo · non si modifica',
        style: outfit(12, color: C.mute),
      ),
      const SizedBox(height: 34),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (manual) _step('−', -.1) else const SizedBox(width: 56),
          Text(fmtKg(kg), style: ndot(72, ls: 2.9)),
          if (manual) _step('+', .1) else const SizedBox(width: 56),
        ],
      ),
      const SizedBox(height: 4),
      Center(
        child: label(
          manual ? 'KG · A MANO' : 'KG · LETTO DALLA BILANCIA',
          size: 12,
          ls: 1.4,
        ),
      ),
      _lbl('ORIGINE', top: 30),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _origin('Mi Scale 2', !manual, false),
          _origin('A mano', manual, true),
        ],
      ),
      _lbl('DOVE COMPARE', top: 26),
      const SizedBox(height: 2),
      _where(
        Icons.monitor_weight_outlined,
        'Peso · andamento, IMC e composizione',
      ),
      _where(
        Icons.sentiment_satisfied_alt_outlined,
        'Benessere · riepilogo giornata',
      ),
    ],
  );
}

// ------------------------------------------------------------ PESO IDEALE
class PesoIdealePage extends StatefulWidget {
  const PesoIdealePage({super.key});
  @override
  State<PesoIdealePage> createState() => _PesoIdealeState();
}

class _PesoIdealeState extends State<PesoIdealePage> {
  double kg = store.idealKg;
  int cm = store.heightCm;
  Widget _tap(Widget w, VoidCallback f) => GestureDetector(onTap: f, child: w);
  @override
  Widget build(BuildContext context) => SubPage(
    'PESO IDEALE',
    'PESO',
    dock: false,
    bottom: WideButton(
      'Salva peso ideale',
      Icons.check,
      onTap: () {
        store.setIdeal(kg, height: cm);
        Navigator.pop(context);
      },
    ),
    [
      subTitle('Qual è il tuo\npeso ideale?', size: 44),
      const SizedBox(height: 8),
      Text(
        'Te lo indica il dietista · puoi cambiarlo',
        style: outfit(12, color: C.mute),
      ),
      const SizedBox(height: 34),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _tap(
            _round('−'),
            () => setState(() => kg = ((kg - .5) * 10).round() / 10),
          ),
          Text(fmtKg(kg), style: ndot(72, ls: 2.9)),
          _tap(
            _round('+'),
            () => setState(() => kg = ((kg + .5) * 10).round() / 10),
          ),
        ],
      ),
      const SizedBox(height: 4),
      Center(
        child: label(
          'KG · ${store.weightNow >= kg ? 'MANCANO' : 'SOTTO DI'} ${fmtKg((store.weightNow - kg).abs())} KG DA OGGI',
          size: 12,
          ls: 1.4,
        ),
      ),
      _lbl('SUGGERITI', top: 30),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in [75.0, 80.0, 85.0, 90.0])
            _tap(_chip(fmtKg(v), v == kg), () => setState(() => kg = v)),
        ],
      ),
      _lbl("ALTEZZA · PER IL CALCOLO DELL'IMC", top: 26),
      Container(
        height: 56,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: C.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _tap(_round('−', s: 40, fs: 22), () => setState(() => cm--)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('$cm', style: ndot(30, ls: 1.2)),
                const SizedBox(width: 6),
                Text('cm', style: outfit(14)),
              ],
            ),
            _tap(_round('+', s: 40, fs: 22), () => setState(() => cm++)),
          ],
        ),
      ),
      Container(
        height: 46,
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.only(left: 14, right: 16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .55),
          borderRadius: BorderRadius.circular(23),
          border: Border.all(color: _green),
        ),
        child: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: _green,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'IMC a ${fmtKg(kg)} kg · ${(kg / ((cm / 100) * (cm / 100))).toStringAsFixed(1)}',
                style: outfit(14),
              ),
            ),
            Text('peso forma', style: outfit(12, color: _green)),
          ],
        ),
      ),
    ],
  );
}

/// Storico delle pesate (terzo elenco della home Peso, con dock "Storico").
class StoricoPesoPage extends StatelessWidget {
  const StoricoPesoPage({super.key});
  Widget _r(String d, String v, {bool last = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      border: last ? null : const Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(d, style: outfit(14)),
        Text(v, style: ndot(20)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final list = store.weights.reversed.toList();
      return _page('STORICO', dockLabel: 'Storico', [
        subTitle('Le tue\npesate', size: 40, top: 18),
        const SizedBox(height: 12),
        for (final (i, w) in list.indexed)
          _r(fmtWhen(w.at), '${fmtKg(w.kg)} kg', last: i == list.length - 1),
      ]);
    },
  );
}
