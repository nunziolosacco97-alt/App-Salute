import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import 'cibo.dart' show SubPage, subTitle;

const wInk = Color(0xFFF4F5FF);
const wMute = Color(0xFFB4B9E6);
const wBtnInk = Color(0xFF0A0A14);
const wGreen = Color(0xFF7BE3A4);
const wRing = Color(0xFF9DB0FF);

/// Anello di punti: `count` punti, i primi `fraction` accesi.
class WDots extends CustomPainter {
  final double fraction, r, margin;
  final int count;
  final Color on, off;
  WDots(this.fraction, this.count, this.r, this.margin, this.on, this.off);
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final rad = s.width / 2 - margin;
    final lit = (fraction * count).round();
    for (var i = 0; i < count; i++) {
      final a = -math.pi / 2 + 2 * math.pi * i / count;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * rad,
        r,
        Paint()..color = i < lit ? on : off,
      );
    }
  }

  @override
  bool shouldRepaint(WDots o) => o.fraction != fraction;
}

/// Quadrante tondo da 340 px con cornice.
class WatchFace extends StatelessWidget {
  final Widget child;
  final double? ring; // frazione dell'anello di punti, null = nessun anello
  final String? caption;
  const WatchFace({super.key, required this.child, this.ring, this.caption});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 340,
        height: 340,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFF07070C), width: 8),
          gradient: const RadialGradient(
            colors: [
              Color(0xFF6B74E0),
              Color(0xFF3A3F9A),
              Color(0xFF14153A),
              Color(0xFF04040A),
              Colors.black,
            ],
            stops: [0, .24, .5, .74, 1],
          ),
        ),
        child: ClipOval(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (ring != null)
                Positioned.fill(
                  child: CustomPaint(
                    painter: WDots(
                      ring!,
                      50,
                      2,
                      20,
                      wInk,
                      Colors.white.withValues(alpha: .18),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 46),
                child: child,
              ),
            ],
          ),
        ),
      ),
      if (caption != null)
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 26),
          child: Text(caption!, style: outfit(14, color: C.mute)),
        ),
    ],
  );
}

Widget wt(
  String s, {
  double size = 11,
  Color color = wMute,
  double ls = 2.2,
  FontWeight w = FontWeight.w400,
}) => Text(
  s,
  textAlign: TextAlign.center,
  style: outfit(size, color: color, ls: ls, w: w),
);

Widget wBtn(String t, {double h = 38}) => Container(
  height: h,
  padding: EdgeInsets.symmetric(horizontal: h * .58),
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: wInk,
    borderRadius: BorderRadius.circular(h / 2),
  ),
  child: Text(t, style: outfit(h > 40 ? 14 : 13, color: wBtnInk)),
);

Widget wCirc(Widget child, double s, {Color bg = const Color(0x24FFFFFF)}) =>
    Container(
      width: s,
      height: s,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: child,
    );

Widget wBig(String v, String unit, double size) => Text.rich(
  TextSpan(
    children: [
      TextSpan(
        text: v,
        style: ndot(size, color: wInk),
      ),
      if (unit.isNotEmpty)
        TextSpan(
          text: ' $unit',
          style: ndot(20, color: wInk),
        ),
    ],
  ),
);

// ------------------------------------------------------------ TILE
Widget tileCibo() => WatchFace(
  ring: .64,
  caption: '3 · Tile cibo',
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      wt('CIBO', ls: 3),
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text('318', style: ndot(60, color: wInk, ls: 2.4)),
      ),
      wt('KCAL RIMANENTI', ls: 1.9),
      const SizedBox(height: 10),
      wBtn('Aggiungi recente'),
    ],
  ),
);

Widget tileBenessere() => WatchFace(
  ring: 1,
  caption: '4 · Tile benessere',
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      wt('BENESSERE', ls: 3),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Sereno',
          style: outfit(30, w: FontWeight.w300, color: wInk),
        ),
      ),
      wt('UMORE DI OGGI', ls: 1.9),
      const SizedBox(height: 12),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final on in [true, true, false])
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: on ? wInk : Colors.white.withValues(alpha: .2),
              ),
            ),
        ],
      ),
      const SizedBox(height: 6),
      Text('2 obiettivi su 3 oggi', style: outfit(12, color: wMute)),
    ],
  ),
);

// ------------------------------------------------------------ MENU, CIBO RAPIDO, BENESSERE
Widget menuSezioni() {
  Widget cell(IconData i, String t, String v) => SizedBox(
    width: 84,
    child: Column(
      children: [
        Icon(i, size: 28, color: wInk),
        const SizedBox(height: 4),
        Text(t, style: outfit(13, color: wInk)),
        const SizedBox(height: 4),
        Text(v, style: ndot(18, color: wInk)),
      ],
    ),
  );
  return WatchFace(
    caption: '1 · Menu a 5 sezioni',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wt('LUN 9 NOV', ls: 3),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            cell(Icons.directions_run, 'Sport', '6.02 km'),
            const SizedBox(width: 6),
            cell(Icons.directions_walk, 'Movim.', '6.02 km'),
            const SizedBox(width: 6),
            cell(Icons.restaurant, 'Cibo', '318 kcal'),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            cell(Icons.monitor_weight_outlined, 'Peso', '72.4 kg'),
            const SizedBox(width: 6),
            cell(Icons.sentiment_satisfied_alt, 'Benessere', 'Sereno'),
          ],
        ),
      ],
    ),
  );
}

Widget alimentiRecenti() {
  Widget cell(String l, String n, String q) => Column(
    children: [
      Container(
        width: 56,
        height: 56,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [C.accent2, C.pink],
          ),
        ),
        child: Text(l, style: ndot(26, color: const Color(0xFF14153A))),
      ),
      const SizedBox(height: 3),
      Text(n, style: outfit(11, color: wInk)),
      Text(q, style: outfit(9, color: wMute)),
    ],
  );
  const items = [
    ('P', 'Pollo', '110 g'),
    ('R', 'Riso', '80 g'),
    ('U', 'Uova', '2 pz'),
    ('Y', 'Yogurt', '125 g'),
    ('M', 'Mela', '1 pz'),
    ('+', 'Altro', ''),
  ];
  return WatchFace(
    caption: '2 · Alimenti recenti',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wt('CIBO · RECENTI', ls: 3),
        const SizedBox(height: 14),
        for (final row in [items.sublist(0, 3), items.sublist(3)]) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (l, n, q) in row)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: cell(l, n, q),
                ),
            ],
          ),
          const SizedBox(height: 14),
        ],
        wt('TOCCA PER AGGIUNGERE', ls: .5),
      ],
    ),
  );
}

Widget porzioneWatch() => WatchFace(
  caption: "3 · Porzione (parte dall'ultima usata)",
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      wt('POLLO', ls: 3),
      const SizedBox(height: 8),
      wBig('110', 'g', 64),
      const SizedBox(height: 12),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          wCirc(Text('−', style: outfit(22, color: wInk)), 40),
          const SizedBox(width: 10),
          wt('ULTIMA PORZIONE', size: 13, ls: 0),
          const SizedBox(width: 10),
          wCirc(Text('+', style: outfit(22, color: wInk)), 40),
        ],
      ),
      const SizedBox(height: 10),
      Text('182 kcal', style: outfit(15, color: wInk)),
      const SizedBox(height: 14),
      wBtn('Aggiungi', h: 42),
    ],
  ),
);

Widget registratoWatch() => WatchFace(
  ring: .92,
  caption: '4 · Registrato, kcal rimanenti',
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.check, size: 34, color: wGreen),
      wt('REGISTRATO', color: wGreen, ls: 3),
      const SizedBox(height: 8),
      wBig('136', 'kcal', 64),
      const SizedBox(height: 6),
      wt('RIMANGONO · TETTO 1.800', size: 12, ls: 1.7),
      const SizedBox(height: 10),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text('NOVA 1', style: outfit(11, color: wInk)),
      ),
    ],
  ),
);

Widget umoreWatch() {
  Widget f(IconData i, {bool on = false}) => Padding(
    padding: const EdgeInsets.all(3),
    child: wCirc(
      Icon(i, size: 28, color: on ? wBtnInk : wInk),
      50,
      bg: on ? wInk : Colors.white.withValues(alpha: .14),
    ),
  );
  return WatchFace(
    caption: '5 · Umore (tocca la faccina)',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wt('BENESSERE', ls: 3),
        const SizedBox(height: 8),
        Text("Com'è andata?", style: outfit(15, color: wInk)),
        const SizedBox(height: 16),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            f(Icons.sentiment_very_satisfied_outlined),
            f(Icons.sentiment_neutral_outlined),
            f(Icons.sentiment_satisfied_alt, on: true),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            f(Icons.sentiment_dissatisfied_outlined),
            f(Icons.sentiment_very_dissatisfied_outlined),
          ],
        ),
      ],
    ),
  );
}

Widget sentimentiWatch() {
  Widget c(IconData i, String t, bool on) => SizedBox(
    width: 66,
    child: Column(
      children: [
        wCirc(
          Icon(i, size: 28, color: on ? wBtnInk : wInk),
          58,
          bg: on ? wInk : Colors.white.withValues(alpha: .14),
        ),
        const SizedBox(height: 4),
        Text(t, style: outfit(10, color: wMute)),
      ],
    ),
  );
  return WatchFace(
    caption: '6 · Sentimenti (più di uno)',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wt('SENTIMENTI', ls: 3),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            c(Icons.bolt, 'Motivato', true),
            c(Icons.favorite_border, 'Grato', true),
            c(Icons.nightlight_outlined, 'Stanco', false),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            c(Icons.waves, 'Ansioso', false),
            c(Icons.star_border, 'Orgoglioso', false),
            c(Icons.remove_circle_outline, 'Calmo', false),
          ],
        ),
      ],
    ),
  );
}

Widget riepilogoWatch() {
  Widget p(String a, String b) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check, size: 16, color: wGreen),
        const SizedBox(width: 8),
        Text(a, style: outfit(13, color: wInk)),
        const SizedBox(width: 8),
        Text(b, style: outfit(11, color: wMute)),
      ],
    ),
  );
  return WatchFace(
    caption: '7 · Riepilogo automatico e salva',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        wt('DAL RESTO DELL\'APP', ls: 3),
        const SizedBox(height: 12),
        p('Dieta', 'rispettata'),
        p('Movimento', '6.02 km'),
        const SizedBox(height: 8),
        wBtn('Salva giornata', h: 42),
      ],
    ),
  );
}

Widget pesoWatch() => WatchFace(
  caption: '8 · Peso (storico, scorri)',
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      wt('PESO', ls: 3),
      const SizedBox(height: 8),
      wBig('72.4', 'kg', 72),
      const SizedBox(height: 6),
      Text('IDEALE 70.0 · −0.2 KG', style: outfit(12, color: wMute)),
      const SizedBox(height: 12),
      SizedBox(
        width: 200,
        height: 50,
        child: CustomPaint(painter: _PesoLine()),
      ),
    ],
  ),
);

class _PesoLine extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final sx = s.width / 200, sy = s.height / 50;
    final p = Path()
      ..moveTo(5 * sx, 12 * sy)
      ..cubicTo(30 * sx, 14 * sy, 40 * sx, 20 * sy, 65 * sx, 22 * sy)
      ..cubicTo(90 * sx, 24 * sy, 100 * sx, 30 * sy, 125 * sx, 30 * sy)
      ..cubicTo(150 * sx, 30 * sy, 160 * sx, 36 * sy, 195 * sx, 38 * sy);
    canvas.drawPath(
      p,
      Paint()
        ..color = wRing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    canvas.drawCircle(Offset(195 * sx, 38 * sy), 4, Paint()..color = wInk);
  }

  @override
  bool shouldRepaint(_) => false;
}

/// Galleria dei quadranti dell'orologio (anteprima per l'app Wear OS).
class OrologioPage extends StatelessWidget {
  const OrologioPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage('OROLOGIO', 'ANTEPRIMA', [
    subTitle('Smartwatch', top: 18),
    Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 22),
      child: Text(
        'Menu, cibo rapido e benessere a tocchi. Nessuna scrittura: solo tocchi.',
        style: outfit(12, color: C.mute, h: 1.4),
      ),
    ),
    for (final w in [
      tileCibo(),
      tileBenessere(),
      menuSezioni(),
      alimentiRecenti(),
      porzioneWatch(),
      registratoWatch(),
      umoreWatch(),
      sentimentiWatch(),
      riepilogoWatch(),
      pesoWatch(),
    ])
      Center(
        child: FittedBox(fit: BoxFit.scaleDown, child: w),
      ),
  ], dock: false);
}

// ------------------------------------------------------------ WIDGET NOTHING
const _wk = Color(0xFF141414);
const _red = Color(0xFFD71921);
const _grey = Color(0xFF8A8A8A);

Widget _nRing(
  double size,
  double frac, {
  double dot = 2.5,
  Color on = Colors.white,
  Widget? child,
}) => SizedBox(
  width: size,
  height: size,
  child: CustomPaint(
    painter: WDots(frac, 36, dot, size * .107, on, const Color(0xFF303030)),
    child: child == null ? null : Center(child: child),
  ),
);

Widget _nTile(
  String big,
  String sub,
  String unit,
  double frac, {
  double bigSize = 34,
  Color color = Colors.white,
  String? caption,
}) => Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Container(
      width: 168,
      height: 168,
      decoration: BoxDecoration(
        color: _wk,
        borderRadius: BorderRadius.circular(32),
      ),
      child: _nRing(
        168,
        frac,
        on: color,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(big, style: ndot(bigSize, color: color, ls: 1.4)),
            Text(sub, style: ndot(9, color: _grey, ls: 1.2)),
            const SizedBox(height: 4),
            Text(unit, style: ndot(9, color: _grey, ls: 1.2)),
          ],
        ),
      ),
    ),
    if (caption != null)
      Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Text(caption, style: ndot(9, color: _grey, ls: 1.2)),
      ),
  ],
);

Widget _nStrip() => Container(
  width: 348,
  height: 76,
  padding: const EdgeInsets.symmetric(horizontal: 26),
  decoration: BoxDecoration(
    color: _wk,
    borderRadius: BorderRadius.circular(32),
  ),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      for (final (v, k) in [
        ('318', 'KCAL'),
        ('7.842', 'PASSI'),
        ('6.02', 'KM'),
      ])
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(v, style: ndot(26, color: Colors.white, ls: 1)),
            Text(k, style: ndot(9, color: _grey, ls: 1.2)),
          ],
        ),
    ],
  ),
);

Widget _nDay() => Container(
  width: 348,
  height: 168,
  padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
  decoration: BoxDecoration(
    color: _wk,
    borderRadius: BorderRadius.circular(32),
  ),
  child: Column(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('KCAL RIMANENTI', style: ndot(10, color: _grey, ls: 1.4)),
                const SizedBox(height: 4),
                Text('318', style: ndot(56, color: Colors.white, ls: 2)),
              ],
            ),
          ),
          _nRing(
            76,
            .78,
            dot: 1.75,
            child: Text('78%', style: ndot(15, color: Colors.white)),
          ),
          const SizedBox(width: 12),
          _nRing(
            76,
            .55,
            dot: 1.75,
            child: Text('6.02', style: ndot(15, color: Colors.white)),
          ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              for (final red in [false, false, false, true, false, false, true])
                Container(
                  margin: const EdgeInsets.only(right: 10),
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: red ? _red : Colors.white,
                  ),
                ),
            ],
          ),
          Text('LUN 9 NOV', style: ndot(10, color: _grey, ls: 1.4)),
        ],
      ),
    ],
  ),
);

Widget _nPhone(List<Widget> kids) => Container(
  width: 390,
  height: 844,
  margin: const EdgeInsets.only(bottom: 26),
  padding: const EdgeInsets.fromLTRB(20, 36, 20, 24),
  decoration: BoxDecoration(
    color: Colors.black,
    borderRadius: BorderRadius.circular(38),
    border: Border.all(color: const Color(0xFF111111), width: 8),
  ),
  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: kids),
);

class WidgetPage extends StatelessWidget {
  const WidgetPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage('WIDGET', 'NOTHING', [
    subTitle('Widget', top: 18),
    Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 20),
      child: Text(
        'Stile Nothing Phone (2a): nero, punti e Ndot. Aggiungibili dalla home.',
        style: outfit(12, color: C.mute, h: 1.4),
      ),
    ),
    Center(
      child: FittedBox(
        child: _nPhone([
          Text('WIDGET', style: ndot(34, color: Colors.white, ls: 2)),
          Text(
            'CORSA · CIBO · MOVIMENTO · BENESSERE',
            style: ndot(10, color: _grey, ls: 1.4),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _nTile('318', 'RIMANENTI', 'KCAL', .78),
              const SizedBox(width: 12),
              _nTile('7.842', '/10.000', 'PASSI', .5, bigSize: 30),
            ],
          ),
          const SizedBox(height: 14),
          _nDay(),
          const SizedBox(height: 14),
          _nStrip(),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _wk,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              'Tieni premuto sulla home › Widget › scegli e trascina. Si aggiornano da soli.',
              style: outfit(12, color: const Color(0xFFAAAAAA), h: 1.5),
            ),
          ),
        ]),
      ),
    ),
    Center(
      child: FittedBox(
        child: _nPhone([
          Text('STATI', style: ndot(34, color: Colors.white, ls: 2)),
          Text(
            'LO STESSO WIDGET, TRE SITUAZIONI',
            style: ndot(10, color: _grey, ls: 1.4),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _nTile(
                '318',
                'RIMANENTI',
                'KCAL',
                .78,
                caption: 'SOTTO IL TETTO',
              ),
              const SizedBox(width: 12),
              _nTile(
                '+160',
                'OLTRE',
                'KCAL',
                .78,
                bigSize: 28,
                color: _red,
                caption: 'CHEAT DAY ENTRO IL MASSIMO',
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              _nTile(
                '10.962',
                'OBIETTIVO ✓',
                'PASSI',
                1,
                bigSize: 26,
                caption: 'OBIETTIVO RAGGIUNTO',
              ),
              const SizedBox(width: 12),
              _nTile(
                '+420',
                'OLTRE IL MASSIMO',
                'KCAL',
                1,
                bigSize: 26,
                color: _red,
                caption: 'GIORNO ROSSO',
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: _wk,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              'Bianco e nero, punti e un solo accento rosso: il rosso compare solo quando serve.',
              style: outfit(12, color: const Color(0xFFAAAAAA), h: 1.5),
            ),
          ),
        ]),
      ),
    ),
  ], dock: false);
}
