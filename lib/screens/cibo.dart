import 'dart:async';

import 'package:flutter/material.dart';

import '../data/store.dart';
import '../platform/open_food_facts.dart';
import '../theme.dart';
import 'product_dialog.dart';
import 'scanner_live.dart';

// Colori NOVA / stato
const _green = Color(0xFF2F9E63);
const _greenBg = Color(0xFFE6F6EE);
const _orange = Color(0xFFD9822B);
const _badRing = Color(0xFFE2655C);

Color _nova(int n) => switch (n) {
  1 => _green,
  2 => const Color(0xFF7AA83A),
  3 => _orange,
  _ => C.bad,
};

/// Pagina di dettaglio con scroll sfumato in basso (56 px) e dock opzionale.
class SubPage extends StatelessWidget {
  final String title, right;
  final List<Widget> children;
  final Widget? bottom;
  final bool dock;
  final Section section;
  final String? dockLabel;
  final VoidCallback? onDock;
  const SubPage(
    this.title,
    this.right,
    this.children, {
    this.bottom,
    this.dock = true,
    this.section = Section.cibo,
    this.dockLabel,
    this.onDock,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: title,
      right: right,
      dock: dock ? section : null,
      dockLabel: dockLabel,
      onDockActive: onDock,
      action: bottom,
      body: ShaderMask(
        shaderCallback: (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black, Colors.black, Colors.transparent],
          stops: [0, .88, 1],
        ).createShader(r),
        blendMode: BlendMode.dstIn,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: children,
        ),
      ),
    ),
  );
}

Widget subTitle(String t, {double size = 36, double top = 26}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: Text(t, style: outfit(size, w: FontWeight.w300, ls: -.4, h: 1.1)),
);

Widget _novaBadge(int n, {String? text}) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
  decoration: BoxDecoration(
    color: n == 4 ? C.badBg : C.chip,
    borderRadius: BorderRadius.circular(10),
    border: n == 4 ? Border.all(color: _badRing) : null,
  ),
  child: Text(
    text ?? 'NOVA $n${n == 4 ? ' ✕' : ''}',
    style: outfit(10, color: n == 4 ? C.bad : C.accent),
  ),
);

Widget _square(int n) => Container(
  width: 26,
  height: 26,
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: _nova(n),
    borderRadius: BorderRadius.circular(8),
  ),
  child: Text('$n', style: outfit(14, color: Colors.white)),
);

Widget _plus() => Container(
  width: 34,
  height: 34,
  decoration: const BoxDecoration(color: C.dark, shape: BoxShape.circle),
  child: const Icon(Icons.add, size: 16, color: Colors.white),
);

Widget _circleBtn(IconData i, {double s = 54}) => Container(
  width: s,
  height: s,
  decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
  child: Icon(i, size: 22, color: C.ink),
);

Widget _sectionLabel(String t, {double top = 16}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: label(t, ls: 1.5),
);

/// Riga alimento: quadrato NOVA, nome, sotto, kcal e +.
Widget _foodRow(
  int nova,
  String name,
  String sub,
  String kcal,
  String unit, {
  double pad = 12,
}) => Container(
  padding: EdgeInsets.symmetric(vertical: pad),
  decoration: const BoxDecoration(
    border: Border(bottom: BorderSide(color: C.line)),
  ),
  child: Row(
    children: [
      _square(nova),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: outfit(14)),
            const SizedBox(height: 2),
            Text(sub, style: outfit(11, color: C.mute)),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(kcal, style: ndot(18)),
            Text(unit, style: outfit(9, color: C.mute)),
          ],
        ),
      ),
      _plus(),
    ],
  ),
);

Widget _chips(List<String> items, int active, {double fs = 13}) => Wrap(
  spacing: 8,
  runSpacing: 8,
  children: [
    for (var i = 0; i < items.length; i++)
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: fs > 12 ? 8 : 6,
        ),
        decoration: BoxDecoration(
          color: i == active ? C.dark : C.chip,
          borderRadius: BorderRadius.circular(19),
        ),
        child: Text(
          items[i],
          style: outfit(fs, color: i == active ? Colors.white : C.ink),
        ),
      ),
  ],
);

// ------------------------------------------------------------ SCANNER
class ScannerPage extends StatelessWidget {
  const ScannerPage({super.key});
  Widget _corner(Alignment a) {
    const side = BorderSide(color: Colors.white, width: 3);
    final top = a.y < 0, left = a.x < 0;
    return Align(
      alignment: a,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          border: Border(
            top: top ? side : BorderSide.none,
            bottom: top ? BorderSide.none : side,
            left: left ? side : BorderSide.none,
            right: left ? BorderSide.none : side,
          ),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(top && left ? 10 : 0),
            topRight: Radius.circular(top && !left ? 10 : 0),
            bottomLeft: Radius.circular(!top && left ? 10 : 0),
            bottomRight: Radius.circular(!top && !left ? 10 : 0),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bars = [
      1,
      0,
      2,
      0,
      1,
      0,
      3,
      0,
      1,
      0,
      1,
      0,
      2,
      0,
      1,
      0,
      3,
      0,
      2,
      0,
      1,
      0,
      1,
      0,
    ];
    return Scaffold(
      body: PhonePage(
        title: 'SCANNER',
        right: 'CIBO',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            subTitle('Inquadra\nil codice', size: 40, top: 24),
            const SizedBox(height: 18),
            Expanded(
              child: GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LiveScannerPage()),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const RadialGradient(
                      center: Alignment(0, -.2),
                      radius: .8,
                      colors: [Color(0xFF3A3F6A), Color(0xFF14153A)],
                      stops: [0, .7],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: 250,
                    height: 150,
                    child: Stack(
                      children: [
                        _corner(Alignment.topLeft),
                        _corner(Alignment.topRight),
                        _corner(Alignment.bottomLeft),
                        _corner(Alignment.bottomRight),
                        Positioned(
                          left: 40,
                          right: 40,
                          top: 34,
                          bottom: 34,
                          child: Opacity(
                            opacity: .5,
                            child: Row(
                              children: [
                                for (var i = 0; i < bars.length; i++)
                                  if (i % 2 == 0)
                                    Expanded(
                                      flex: bars[i],
                                      child: Container(color: Colors.white),
                                    )
                                  else
                                    const Expanded(child: SizedBox()),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          left: 14,
                          right: 14,
                          top: 74,
                          child: Container(
                            height: 2,
                            decoration: const BoxDecoration(
                              color: C.accent2,
                              boxShadow: [
                                BoxShadow(color: C.accent2, blurRadius: 14),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final (i, t) in [
                  (Icons.flashlight_on_outlined, 'Torcia'),
                  (Icons.keyboard_alt_outlined, 'Inserisci codice'),
                  (Icons.photo_camera_outlined, 'Foto etichetta'),
                ])
                  Column(
                    children: [
                      _circleBtn(i, s: 50),
                      const SizedBox(height: 6),
                      Text(t, style: outfit(11, color: C.mute)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'Dati da Open Food Facts · NOVA e zuccheri aggiunti',
                style: outfit(12, color: C.mute),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ SCHEDA PRODOTTO
class SchedaProdottoPage extends StatelessWidget {
  const SchedaProdottoPage({super.key});
  Widget _row(String n, String v, {String? sub, Color? col}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(n, style: outfit(14, color: col ?? C.ink)),
            if (sub != null) Text(sub, style: outfit(11, color: C.mute)),
          ],
        ),
        Text(v, style: ndot(20, color: col ?? C.ink)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'SCHEDA PRODOTTO',
    'BARCODE ···4821',
    dock: false,
    bottom: Column(
      children: [
        Row(
          children: [
            _circleBtn(Icons.shopping_bag_outlined),
            const SizedBox(width: 10),
            const Expanded(child: WideButton('Aggiungi al pasto', Icons.add)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          "L'icona a sinistra pesa con la bilancia Hoto",
          style: outfit(11, color: C.mute),
        ),
      ],
    ),
    [
      const SizedBox(height: 22),
      Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: C.chip,
              shape: BoxShape.circle,
            ),
            child: Text('DF', style: outfit(13, color: C.accent)),
          ),
          const SizedBox(width: 10),
          label('DOLCE FORNO', size: 12, ls: 1.9),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'Biscotti al\ncioccolato',
        style: outfit(38, w: FontWeight.w300, ls: -.4, h: 1.1),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: C.bad,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text('Poco sano', style: outfit(12, color: Colors.white)),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: C.badBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _badRing),
            ),
            child: Text(
              'NOVA 4 ✕ ultra-processato',
              style: outfit(12, color: C.bad),
            ),
          ),
        ],
      ),
      _sectionLabel('PER 100 G'),
      _row('Energia', '478 kcal'),
      _row('Zuccheri', '31 g', sub: 'di cui aggiunti 24 g', col: C.bad),
      _row('Grassi', '22 g'),
      _row('Sale', '0.9 g'),
      _row('Proteine', '6.1 g'),
      const SizedBox(height: 12),
      Glass(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('PORZIONE', ls: 1.3),
                Text('30 g', style: ndot(34, ls: 1.3)),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('Per questa porzione', style: outfit(11, color: C.mute)),
                Text('143 kcal', style: ndot(24, ls: 1)),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}

class WideButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback? onTap;
  const WideButton(this.text, this.icon, {this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      height: 54,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: C.dark,
        borderRadius: BorderRadius.circular(27),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(text, style: outfit(15, color: Colors.white)),
          const SizedBox(width: 12),
          Icon(icon, size: 18, color: Colors.white),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------ ANALISI PIATTO
class AnalisiPiattoPage extends StatelessWidget {
  const AnalisiPiattoPage({super.key});
  Widget _item(
    int i,
    String name,
    int nova,
    String desc,
    String qty,
    String kcal, {
    Color? col,
  }) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          margin: const EdgeInsets.only(top: 2),
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: C.dark,
            shape: BoxShape.circle,
          ),
          child: Text('$i', style: outfit(12, color: Colors.white)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(name, style: outfit(14, color: col ?? C.ink)),
                  ),
                  _novaBadge(nova),
                ],
              ),
              const SizedBox(height: 3),
              Text(desc, style: outfit(11, color: C.mute, h: 1.4)),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(qty, style: ndot(15, ls: .6)),
                  Text(' stimati · ', style: outfit(11, color: C.mute)),
                  Text(kcal, style: ndot(15, ls: .6, color: col ?? C.ink)),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _bubble(double l, double t, String n) => Positioned(
    left: l,
    top: t,
    child: Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Color(0x59000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Text(n, style: outfit(12)),
    ),
  );

  @override
  Widget build(BuildContext context) => SubPage(
    'ANALISI PIATTO',
    'STIMA DALLA FOTO',
    dock: false,
    bottom: const WideButton('Conferma pasto', Icons.check),
    [
      const SizedBox(height: 18),
      Container(
        height: 232,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const RadialGradient(
            center: Alignment(-.4, -.6),
            radius: 1.1,
            colors: [Color(0xFF5B4636), Color(0xFF2B211B)],
            stops: [0, .75],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _PlatePainter())),
            _bubble(98, 92, '1'),
            _bubble(222, 82, '2'),
            _bubble(224, 150, '3'),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'CENA · 20:31',
                  style: outfit(11, color: Colors.white, ls: 1.1),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('742', style: ndot(52, ls: 2)),
              const SizedBox(width: 6),
              Text('kcal', style: outfit(18)),
            ],
          ),
          Text(
            'affidabilità media\ncorreggi i grammi se serve',
            textAlign: TextAlign.right,
            style: outfit(11, color: C.mute),
          ),
        ],
      ),
      _item(
        1,
        'Pasta integrale al pomodoro',
        3,
        "Pasta di grano integrale cotta, condita con sugo di pomodoro e un filo d'olio.",
        '180 g',
        '520 kcal',
      ),
      _item(
        2,
        'Petto di pollo',
        1,
        'Petto di pollo cotto, alla piastra. Fonte di proteine magre.',
        '90 g',
        '150 kcal',
      ),
      _item(
        3,
        'Biscotti al cioccolato',
        4,
        'Prodotto industriale con zuccheri aggiunti (9 g) e grassi vegetali.',
        '2 pz',
        '72 kcal',
        col: C.bad,
      ),
    ],
  );
}

/// Il piatto della foto (ellissi, pasta, pollo e biscotti stilizzati).
class _PlatePainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 334;
    c.save();
    c.scale(k, k);
    Paint f(int col, [double o = 1]) =>
        Paint()..color = Color(col).withValues(alpha: o);
    c.drawOval(
      Rect.fromCenter(center: const Offset(171, 136), width: 256, height: 196),
      f(0xFF000000, .25),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(167, 120), width: 256, height: 196),
      f(0xFFF4F1EC),
    );
    c.drawOval(
      Rect.fromCenter(center: const Offset(167, 120), width: 208, height: 156),
      f(0xFFECE8E1),
    );
    final pasta = Paint()
      ..color = const Color(0xFFE5B565)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    final p1 = Path()
      ..moveTo(86, 110)
      ..cubicTo(96, 84, 138, 80, 152, 102)
      ..cubicTo(166, 124, 138, 142, 114, 136)
      ..cubicTo(90, 130, 84, 110, 106, 102);
    c.drawPath(p1, pasta);
    c.drawPath(
      Path()
        ..moveTo(96, 118)
        ..quadraticBezierTo(124, 88, 148, 116),
      pasta,
    );
    c.drawCircle(const Offset(122, 116), 30, f(0xFFE5B565, .35));
    for (final o in const [
      Offset(108, 104),
      Offset(132, 126),
      Offset(118, 132),
    ]) {
      c.drawCircle(o, 5.5, f(0xFFC9442F));
    }
    final chicken = f(0xFFEFDCC0);
    final edge = Paint()
      ..color = const Color(0xFFD4B98E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final (rect, ang) in [
      (const Rect.fromLTWH(186, 84, 58, 26), -14.0),
      (const Rect.fromLTWH(192, 112, 60, 26), 8.0),
    ]) {
      c.save();
      c.translate(rect.center.dx, rect.center.dy);
      c.rotate(ang * 3.14159 / 180);
      final rr = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: rect.width,
          height: rect.height,
        ),
        const Radius.circular(13),
      );
      c.drawRRect(rr, chicken);
      c.drawRRect(rr, edge);
      c.restore();
    }
    c.drawCircle(const Offset(232, 164), 17, f(0xFF5B3A2C));
    c.drawCircle(const Offset(214, 170), 15, f(0xFF6D4636));
    for (final o in const [
      Offset(226, 160),
      Offset(236, 168),
      Offset(210, 168),
      Offset(218, 176),
    ]) {
      c.drawCircle(o, 2, f(0xFF3B241A));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _WeekPainter o) => true;
}

// ------------------------------------------------------------ NOTIFICHE
class NotifichePage extends StatelessWidget {
  const NotifichePage({super.key});
  Widget _n(IconData i, String time, String t, String d, {Widget? actions}) =>
      Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .75),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: C.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: C.dark,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(i, size: 12, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text(time, style: outfit(11, color: C.mute, ls: .9)),
              ],
            ),
            const SizedBox(height: 8),
            Text(t, style: outfit(15)),
            const SizedBox(height: 3),
            Text(d, style: outfit(12, color: C.mute, h: 1.4)),
            if (actions != null)
              Padding(padding: const EdgeInsets.only(top: 10), child: actions),
          ],
        ),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'NOTIFICHE',
      right: 'LUN 9 NOV',
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: 12),
          Center(child: Text('20:30', style: ndot(84, ls: 5))),
          Center(child: label('LUNEDÌ 9 NOVEMBRE', size: 12, ls: 1.7)),
          const SizedBox(height: 18),
          _n(
            Icons.restaurant,
            '20:30',
            'Nessun pasto registrato oggi',
            'Sono le 20:30 e non hai inserito niente. Registra la cena prima di dimenticarla.',
            actions: Row(
              children: [
                const Tag('Registra ora'),
                const SizedBox(width: 8),
                const Tag('Più tardi'),
              ],
            ),
          ),
          _n(
            Icons.directions_walk,
            '18:00',
            'Oggi ti sei mosso poco',
            "1.240 passi su 10.000. Una camminata di 20 minuti ti avvicina all'obiettivo.",
          ),
          _n(
            Icons.directions_walk,
            '17:42',
            'Obiettivo passi raggiunto',
            '10.962 passi oggi. Ottimo lavoro.',
          ),
          _n(
            Icons.restaurant,
            '21:10',
            'Cheat day oltre il massimo',
            '2.240 kcal: superate le 2.100 concesse. Il giorno diventa rosso.',
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------ RICERCA
class CercaAlimentoPage extends StatefulWidget {
  final bool recenti;
  final String slot;
  const CercaAlimentoPage({
    super.key,
    this.recenti = false,
    this.slot = 'Pranzo',
  });
  @override
  State<CercaAlimentoPage> createState() => _CercaAlimentoState();
}

class _CercaAlimentoState extends State<CercaAlimentoPage> {
  final ctl = TextEditingController();
  late bool recenti = widget.recenti;
  List<Product> results = [];
  bool loading = false;
  String? error;
  Timer? _deb;

  @override
  void dispose() {
    _deb?.cancel();
    ctl.dispose();
    super.dispose();
  }

  void _changed(String q) {
    _deb?.cancel();
    if (q.trim().length < 3) {
      setState(() {
        results = [];
        error = null;
        loading = false;
      });
      return;
    }
    _deb = Timer(const Duration(milliseconds: 500), () => _search(q.trim()));
  }

  Future<void> _search(String q) async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final r = await searchProducts(q);
      if (!mounted || ctl.text.trim() != q) return;
      setState(() {
        results = r;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'Ricerca non riuscita: serve internet.';
      });
    }
  }

  Future<void> _pick(Product p) async {
    if (await confirmAddProduct(context, p, widget.slot) && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) =>
      SubPage('AGGIUNGI', widget.slot.toUpperCase(), [
        subTitle('Cerca un\nalimento'),
        Container(
          height: 48,
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, size: 20, color: C.mute),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: ctl,
                  onChanged: _changed,
                  style: outfit(15),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Cerca un alimento',
                    hintStyle: outfit(15, color: C.mute),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final (i, t) in ['Tutti', 'Recenti'].indexed)
              GestureDetector(
                onTap: () => setState(() => recenti = i == 1),
                child: Container(
                  margin: const EdgeInsets.only(right: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: (i == 1) == recenti ? C.dark : C.chip,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Text(
                    t,
                    style: outfit(
                      13,
                      color: (i == 1) == recenti ? Colors.white : C.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (!recenti) ...[
          if (loading)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text('Cerco…', style: outfit(13, color: C.mute)),
            ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(error!, style: outfit(13, color: C.bad)),
            ),
          if (!loading && error == null && results.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: Text(
                'Scrivi almeno 3 lettere. Cerca su Open Food Facts.',
                style: outfit(13, color: C.mute),
              ),
            ),
          for (final p in results)
            GestureDetector(
              onTap: () => _pick(p),
              child: _foodRow(
                p.nova ?? 1,
                p.name,
                p.brand ?? '',
                '${p.kcal.round()}',
                'KCAL / 100 G',
              ),
            ),
        ] else
          ..._recent(),
      ]);

  List<Widget> _recent() {
    final seen = <String>{};
    final list = [
      for (final m in store.meals.reversed)
        if (seen.add(m.name)) m,
    ].take(20).toList();
    if (list.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Text(
            'Niente di recente: i pasti che registri compariranno qui.',
            style: outfit(13, color: C.mute),
          ),
        ),
      ];
    }
    return [
      for (final m in list)
        GestureDetector(
          onTap: () async {
            store.addMeal(
              MealEntry(
                DateTime.now(),
                widget.slot,
                m.name,
                m.kcal,
                carbs: m.carbs,
                protein: m.protein,
                fat: m.fat,
                nova: m.nova,
              ),
            );
            if (mounted) Navigator.pop(context);
          },
          child: _foodRow(
            m.nova,
            m.name,
            fmtShort(m.at),
            '${m.kcal}',
            'KCAL',
            pad: 11,
          ),
        ),
    ];
  }
}

// ------------------------------------------------------------ DETTAGLIO ALIMENTO
class DettaglioAlimentoPage extends StatelessWidget {
  const DettaglioAlimentoPage({super.key});
  Widget _pill(String t, Color bg, Color fg) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(t, style: outfit(12, color: fg)),
  );
  Widget _list(
    String head,
    Color col,
    Color bg,
    String mark,
    List<String> items,
  ) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        label(head, color: col, ls: 1.3),
        for (final t in items)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 20,
                  child: Text(mark, style: outfit(12, color: col)),
                ),
                Expanded(child: Text(t, style: outfit(12, h: 1.3))),
              ],
            ),
          ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'AGGIUNGI',
    'PRANZO',
    dock: false,
    bottom: const WideButton('Aggiungi al pranzo', Icons.check),
    [
      const SizedBox(height: 18),
      Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: C.chip,
              shape: BoxShape.circle,
            ),
            child: Text('DF', style: outfit(12, color: C.accent)),
          ),
          const SizedBox(width: 10),
          label('DOLCE FORNO', size: 12, ls: 1.9),
        ],
      ),
      const SizedBox(height: 6),
      Text(
        'Yogurt magro\nalla vaniglia',
        style: outfit(32, w: FontWeight.w300, ls: -.3, h: 1.1),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          _pill('Poco sano', C.bad, Colors.white),
          const SizedBox(width: 8),
          _pill('NOVA 4 ✕ ultra-processato', C.badBg, C.bad),
        ],
      ),
      const SizedBox(height: 14),
      Glass(
        radius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                label('QUANTITÀ', ls: 1.3),
                label('1 VASETTO · MONODOSE', ls: 1.3),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: C.chip,
                    shape: BoxShape.circle,
                  ),
                  child: Text('−', style: outfit(24, w: FontWeight.w300)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('125', style: ndot(46, ls: 1.8)),
                    const SizedBox(width: 6),
                    Text('g', style: outfit(16)),
                  ],
                ),
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: C.chip,
                    shape: BoxShape.circle,
                  ),
                  child: Text('+', style: outfit(24, w: FontWeight.w300)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final (i, t) in [
                  '1 vasetto',
                  '½',
                  '100 g',
                  'Altro',
                ].indexed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: i == 0 ? C.dark : C.chip,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Text(
                      t,
                      style: outfit(13, color: i == 0 ? Colors.white : C.ink),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const StatRow(
        [
          ('kcal', '65'),
          ('Carbo g', '11'),
          ('Proteine g', '5.3'),
          ('Grassi g', '0.1'),
        ],
        dotValue: true,
        valueSize: 22,
      ),
      _sectionLabel('INGREDIENTI', top: 12),
      const SizedBox(height: 8),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          _pill('Latte scremato', _greenBg, _green),
          _pill('Fermenti lattici', _greenBg, _green),
          _pill('Zucchero', C.badBg, C.bad),
          _pill('Amido modificato', C.badBg, C.bad),
          _pill('Aromi', C.chip, C.ink),
          _pill('Addensanti', C.chip, C.ink),
        ],
      ),
      const SizedBox(height: 4),
      _list('OTTIMO PER', _green, _greenBg, '✓', [
        'Pochi grassi · 0.1 g',
        'Fonte di proteine · 4.2 g',
        'Calcio',
      ]),
      _list('PESSIMO PER', C.bad, C.badBg, '✕', [
        'Zuccheri aggiunti · 7 g',
        'Amido modificato',
        'Ultra-processato',
      ]),
      const SizedBox(height: 8),
      Text(
        'Dati da Open Food Facts · per 100 g: 52 kcal',
        style: outfit(10, color: C.mute),
      ),
    ],
  );
}

// ------------------------------------------------------------ ANALISI GIORNO
class AnalisiGiornoPage extends StatelessWidget {
  const AnalisiGiornoPage({super.key});
  Widget _m(String n, String v, double f) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(n, style: outfit(13)),
            Text(v, style: outfit(12, color: C.mute)),
          ],
        ),
        const SizedBox(height: 6),
        Bar(f, height: 8),
      ],
    ),
  );
  Widget _d(String n, String v) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(n, style: outfit(13)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(v, style: ndot(18, ls: .7)),
            Text(' g', style: outfit(11, color: C.mute)),
          ],
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(
    BuildContext context,
  ) => SubPage('ANALISI', 'OGGI · LUN 9 NOV', [
    subTitle('Cosa hai\nmangiato'),
    const SizedBox(height: 14),
    Glass(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Energia', style: outfit(13)),
              Text(
                '${fmtInt(store.kcalOn(store.today))} / ${fmtInt(store.kcalCeiling)} kcal',
                style: outfit(12, color: C.mute),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Bar(store.kcalOn(store.today) / store.kcalCeiling, height: 8),
          _m(
            'Carboidrati',
            '${store.sumOn(store.today, (m) => m.carbs).round()} g / ${store.carbsGoal.round()} g',
            store.sumOn(store.today, (m) => m.carbs) / store.carbsGoal,
          ),
          _m(
            'Proteine',
            '${store.sumOn(store.today, (m) => m.protein).round()} g / ${store.proteinGoal.round()} g',
            store.sumOn(store.today, (m) => m.protein) / store.proteinGoal,
          ),
          _m(
            'Grassi',
            '${store.sumOn(store.today, (m) => m.fat).round()} g / ${store.fatGoal.round()} g',
            store.sumOn(store.today, (m) => m.fat) / store.fatGoal,
          ),
        ],
      ),
    ),
    _sectionLabel('DETTAGLI'),
    const SizedBox(height: 2),
    _d('Zuccheri aggiunti', '12'),
    _d('Fibre', '21'),
    _d('Sale', '4.1'),
    _sectionLabel('GRUPPI NOVA', top: 14),
    const SizedBox(height: 8),
    ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 12,
        child: Row(
          children: [
            for (final (n, c) in [
              (1, _green),
              (2, const Color(0xFF7AA83A)),
              (3, _orange),
              (4, C.bad),
            ])
              if (store.novaPercent(store.today)[n]! > 0)
                Expanded(
                  flex: store.novaPercent(store.today)[n]!,
                  child: Container(color: c),
                ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 6),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'NOVA 1 · ${store.novaPercent(store.today)[1]}%',
          style: outfit(11, color: C.mute),
        ),
        store.hasNova4(store.today)
            ? Text('NOVA 4 presente oggi', style: outfit(11, color: C.bad))
            : Text('Nessun NOVA 4 oggi ✓', style: outfit(11, color: _green)),
      ],
    ),
  ]);
}

// ------------------------------------------------------------ ANDAMENTO
class AndamentoCiboPage extends StatelessWidget {
  const AndamentoCiboPage({super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );
  Widget _inner(BuildContext context) => SubPage('ANDAMENTO', 'CIBO', [
    subTitle('La tua\nsettimana'),
    Container(
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: C.chip,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.dark,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text('Settimana', style: outfit(13, color: Colors.white)),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 9),
              alignment: Alignment.center,
              child: Text('Mese', style: outfit(13)),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 14),
    Glass(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${fmtShort(store.weekOf(store.today).first).toUpperCase()} – ${fmtShort(store.weekOf(store.today).last).toUpperCase()}',
                style: outfit(11, color: C.mute),
              ),
              Text(
                '- - tetto ${fmtInt(store.kcalCeiling)}',
                style: outfit(11, color: C.mute),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(
              painter: _WeekPainter(
                store.weekOf(store.today).map((d) => store.kcalOn(d)).toList(),
                store.kcalCeiling,
              ),
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 10),
    Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (c, t) in [
          (C.accent, 'nel tetto'),
          (_orange, 'cheat day'),
          (C.bad, 'oltre il massimo'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 7),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '● ',
                    style: outfit(11, color: c),
                  ),
                  TextSpan(
                    text: t,
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ),
            ),
          ),
      ],
    ),
    const SizedBox(height: 14),
    StatRow(
      [
        (
          'Media kcal',
          fmtInt(store.weekAvg(store.today, (m) => m.kcal.toDouble())),
        ),
        ('Dieta', '${store.dietOkDays(store.today)}/7'),
        (
          'NOVA 4',
          '${store.weekOf(store.today).where(store.hasNova4).length} giorni',
        ),
      ],
      dotValue: true,
      valueSize: 22,
    ),
    const SizedBox(height: 10),
    StatRow(
      [
        (
          'Carb media',
          '${store.weekAvg(store.today, (m) => m.carbs).round()} g',
        ),
        (
          'Prot media',
          '${store.weekAvg(store.today, (m) => m.protein).round()} g',
        ),
        (
          'Grassi media',
          '${store.weekAvg(store.today, (m) => m.fat).round()} g',
        ),
      ],
      dotValue: true,
      valueSize: 20,
    ),
  ]);
}

class _WeekPainter extends CustomPainter {
  final List<int> kcal;
  final int ceiling;
  const _WeekPainter(this.kcal, this.ceiling);
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 298;
    final tops = [
      for (final v in kcal)
        (132 - v * (132 - 38.1) / ceiling).clamp(4.0, 132.0),
    ];
    final cols = [
      for (final v in kcal)
        v <= ceiling ? C.accent : (v <= ceiling + 300 ? _orange : C.bad),
    ];
    const days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    final dash = Paint()
      ..color = C.mute
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < 298; x += 9) {
      c.drawLine(Offset(x * k, 38.1), Offset((x + 4) * k, 38.1), dash);
    }
    for (var i = 0; i < 7; i++) {
      final x = (6 + 42.0 * i) * k;
      if (kcal[i] > 0)
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, tops[i], 28 * k, 132 - tops[i]),
            const Radius.circular(8),
          ),
          Paint()..color = cols[i],
        );
      final tp = TextPainter(
        text: TextSpan(
          text: days[i],
          style: outfit(11, color: C.mute),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, Offset(x + 14 * k - tp.width / 2, 136 - tp.height / 2 + 4));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ------------------------------------------------------------ DIGIUNO
class DigiunoPage extends StatelessWidget {
  const DigiunoPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'DIGIUNO',
      right: 'CIBO',
      dock: Section.cibo,
      action: const WideButton('Termina digiuno', Icons.check),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          subTitle('Finestra\n16 : 8'),
          const SizedBox(height: 18),
          Text(
            "Mangi dalle 12:30 alle 20:30. Fuori da questa finestra l'app ti avvisa solo se lo chiedi.",
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          const SizedBox(height: 10),
          Center(
            child: DotRing(
              size: 220,
              fraction: 59 / 60,
              dot: 3,
              count: 60,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  label('ORE DI DIGIUNO', ls: 1.5),
                  Text('15:50', style: ndot(42, ls: 1.7)),
                  Text(
                    'si apre la finestra tra 10 min',
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 38),
          const StatRow(
            [('Inizio', '20:30'), ('Fine', '12:30'), ('Ore', '16')],
            dotValue: true,
            valueSize: 22,
          ),
          _sectionLabel('ULTIMI 7 GIORNI'),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (i, d) in ['L', 'M', 'M', 'G', 'V', 'S', 'D'].indexed)
                Column(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: i < 5 ? C.chip : null,
                        shape: BoxShape.circle,
                        border: Border.all(color: C.line),
                      ),
                      child: i < 5
                          ? const Icon(Icons.check, size: 14, color: C.accent)
                          : null,
                    ),
                    const SizedBox(height: 4),
                    Text(d, style: outfit(10, color: C.mute)),
                  ],
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------ SPESA
class SpesaPage extends StatelessWidget {
  const SpesaPage({super.key});
  Widget _it(String n, String q, {bool done = false}) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.line)),
    ),
    child: Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: done ? C.dark : null,
            borderRadius: BorderRadius.circular(8),
            border: done
                ? null
                : Border.all(color: const Color(0xFFB9BDE0), width: 1.5),
          ),
          child: done
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            n,
            style: outfit(
              14,
              color: done ? C.mute : C.ink,
            ).copyWith(decoration: done ? TextDecoration.lineThrough : null),
          ),
        ),
        Text(q, style: outfit(12, color: C.mute)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'SPESA',
      right: 'CIBO',
      dock: Section.cibo,
      action: const WideButton('Condividi lista', Icons.arrow_forward),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          subTitle('Lista della\nspesa'),
          _sectionLabel('FRUTTA E VERDURA'),
          _it('Zucchine', '4'),
          _it('Carote', '500 g'),
          _it('Mele', '6', done: true),
          _sectionLabel('PROTEINE', top: 14),
          _it('Uova', '12'),
          _it('Tonno al naturale', '3 lattine'),
          _it('Petto di pollo', '600 g', done: true),
          _sectionLabel('DISPENSA', top: 14),
          _it('Lenticchie secche', '500 g'),
          _it('Fagioli cannellini', '2 barattoli'),
          Container(
            height: 46,
            margin: const EdgeInsets.only(top: 14),
            padding: const EdgeInsets.only(left: 16, right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .7),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: C.line),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Aggiungi articolo',
                    style: outfit(14, color: C.mute),
                  ),
                ),
                _plus(),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

// ------------------------------------------------------------ CARICAMENTI
class CaricamentoPage extends StatelessWidget {
  final bool piatto;
  const CaricamentoPage({super.key, this.piatto = true});
  Widget _step(String t, int state) => Container(
    height: 46,
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: C.glass,
      borderRadius: BorderRadius.circular(23),
      border: Border.all(color: C.line),
    ),
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: state == 0 ? C.chip : null,
            shape: BoxShape.circle,
            border: state == 0
                ? null
                : Border.all(
                    color: state == 1 ? C.accent : C.line,
                    width: state == 1 ? 1.5 : 1,
                  ),
          ),
          child: state == 0
              ? const Icon(Icons.check, size: 16, color: C.accent)
              : state == 1
              ? Center(
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: C.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(width: 14),
        Text(t, style: outfit(14, color: state == 2 ? C.mute : C.ink)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: piatto ? 'ANALISI PASTO' : 'IDEE PER STASERA',
      right: piatto ? 'CENA' : 'AI',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          Center(
            child: SizedBox(
              width: 250,
              height: 250,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [C.accent2, C.pink],
                        stops: [0, .95],
                      ),
                    ),
                  ),
                  Container(
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 0),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0x00FFFFFF),
                          Color(0xF2FFFFFF),
                          Color(0xF2FFFFFF),
                          Color(0x00FFFFFF),
                        ],
                        stops: [0, .2, .8, 1],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.white.withValues(alpha: .7),
                          blurRadius: 16,
                          spreadRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  CustomPaint(
                    size: const Size(250, 250),
                    painter: _TargetPainter(),
                  ),
                  Icon(
                    piatto ? Icons.photo_camera_outlined : Icons.auto_awesome,
                    size: 44,
                    color: C.ink,
                  ),
                ],
              ),
            ),
          ),
          subTitle(
            piatto ? 'Sto guardando\nil piatto' : 'Penso a cosa\nmangiare',
            size: 34,
          ),
          const SizedBox(height: 8),
          Text(
            piatto
                ? 'Riconosco gli alimenti e stimo le quantità.'
                : 'Uso le kcal che ti restano e i tuoi preferiti.',
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          const SizedBox(height: 20),
          _step(piatto ? 'Alimenti riconosciuti' : 'Kcal e macro rimasti', 0),
          _step(piatto ? 'Stima delle porzioni' : 'Alimenti preferiti', 1),
          _step(piatto ? 'Calcolo di kcal e NOVA' : 'Ricette adatte', 2),
          const Spacer(),
          Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: C.chip,
              borderRadius: BorderRadius.circular(23),
            ),
            child: Text('Annulla', style: outfit(14)),
          ),
        ],
      ),
    ),
  );
}

class _TargetPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final ctr = Offset(s.width / 2, s.height / 2);
    c.drawCircle(
      ctr,
      76,
      Paint()
        ..color = C.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    final d = Paint()
      ..color = C.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var a = 0.0; a < 6.2832; a += 7 / 50) {
      c.drawArc(Rect.fromCircle(center: ctr, radius: 50), a, 2 / 50, false, d);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ------------------------------------------------------------ ALIMENTI PERSONALIZZATI
class NonTrovatoPage extends StatelessWidget {
  const NonTrovatoPage({super.key});
  Widget _sec(String t) => Container(
    height: 46,
    margin: const EdgeInsets.only(top: 10),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: C.chip,
      borderRadius: BorderRadius.circular(23),
    ),
    child: Text(t, style: outfit(14)),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: 'SCANNER',
      right: 'NON TROVATO',
      body: Column(
        children: [
          const Spacer(),
          Container(
            width: 96,
            height: 96,
            decoration: const BoxDecoration(
              color: C.chip,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.qr_code, size: 40, color: C.accent),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 32),
            child: Text(
              'Prodotto non\nin archivio',
              textAlign: TextAlign.center,
              style: outfit(36, w: FontWeight.w300, ls: -.4, h: 1.1),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Il codice non è su Open Food Facts. Puoi aggiungerlo tu: resta salvato sul telefono e al prossimo scan lo riconosce.',
            textAlign: TextAlign.center,
            style: outfit(12, color: C.mute, h: 1.4),
          ),
          const SizedBox(height: 20),
          Glass(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  Text('8001234567890', style: ndot(26, ls: 1.5)),
                  const SizedBox(height: 4),
                  Text('CODICE LETTO', style: outfit(11, color: C.mute)),
                ],
              ),
            ),
          ),
          const Spacer(),
          const WideButton('Aggiungi prodotto', Icons.add),
          _sec('Riscansiona'),
          _sec('Registra come piatto generico'),
        ],
      ),
    ),
  );
}

Widget _field(String l, String v, {String unit = '', bool expand = true}) {
  final w = Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .7),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            label(l, size: 10, ls: 1.2),
            const SizedBox(height: 2),
            Text(v, style: outfit(15)),
          ],
        ),
        Text(unit, style: outfit(12, color: C.mute)),
      ],
    ),
  );
  return expand ? w : Expanded(child: w);
}

class AggiungiProdottoPage extends StatelessWidget {
  const AggiungiProdottoPage({super.key});
  Widget _two(Widget a, Widget b) => Row(
    children: [
      Expanded(child: a),
      const SizedBox(width: 8),
      Expanded(child: b),
    ],
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'PRODOTTO',
    '8001234567890',
    dock: false,
    bottom: const WideButton('Salva e registra', Icons.check),
    [
      subTitle('Aggiungi\nprodotto'),
      Container(
        height: 40,
        margin: const EdgeInsets.only(top: 10),
        decoration: BoxDecoration(
          color: C.chip,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.photo_camera_outlined, size: 18, color: C.accent),
            const SizedBox(width: 8),
            Text('Leggi etichetta', style: outfit(13)),
          ],
        ),
      ),
      _field('NOME ARTICOLO', 'Biscotti integrali'),
      _field('MARCA', 'Dolce Forno'),
      _field('PORZIONE', '30', unit: 'g'),
      _sectionLabel('VALORI PER 100 G', top: 14),
      _two(_field('KCAL', '452'), _field('GRASSI', '16.0', unit: 'g')),
      _two(
        _field('CARBOIDRATI', '68.0', unit: 'g'),
        _field('DI CUI ZUCCHERI', '21.0', unit: 'g'),
      ),
      _two(
        _field('PROTEINE', '7.5', unit: 'g'),
        _field('SALE', '0.8', unit: 'g'),
      ),
      _sectionLabel('GRUPPO NOVA', top: 12),
      const SizedBox(height: 8),
      Row(
        children: [
          for (final n in [1, 2, 3, 4])
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: n == 4
                    ? BoxDecoration(
                        border: Border.all(color: C.ink, width: 2),
                        borderRadius: BorderRadius.circular(10),
                      )
                    : null,
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _nova(n),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('$n', style: outfit(19, color: Colors.white)),
                ),
              ),
            ),
          Text('ultra-processato', style: outfit(11, color: C.bad)),
        ],
      ),
    ],
  );
}

class PiattoGenericoPage extends StatelessWidget {
  const PiattoGenericoPage({super.key});
  Widget _ing(String n, String g, {double top = 8}) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(n, style: outfit(13)),
        Text(g, style: outfit(13, color: C.mute)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'PIATTO GENERICO',
    'CIBO',
    dock: false,
    bottom: Column(
      children: [
        const WideButton('Registra', Icons.check),
        Container(
          height: 46,
          margin: const EdgeInsets.only(top: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: C.chip,
            borderRadius: BorderRadius.circular(23),
          ),
          child: Text('Salva anche come ricetta', style: outfit(14)),
        ),
      ],
    ),
    [
      subTitle('Piatto\ngenerico', top: 28),
      const SizedBox(height: 18),
      Text(
        'Per ciò che non ha un codice: un piatto al ristorante, un pasto di casa.',
        style: outfit(12, color: C.mute, h: 1.4),
      ),
      _field('NOME', 'Pasta al pomodoro'),
      _sectionLabel('PORZIONE', top: 14),
      const SizedBox(height: 8),
      _chips(['Piccola', 'Media', 'Grande'], 1),
      const SizedBox(height: 14),
      Glass(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                label('STIMA', ls: 1.5),
                Text('modificabile', style: outfit(11, color: C.mute)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('540', style: ndot(46, ls: 1.8)),
                const SizedBox(width: 6),
                Text('kcal', style: outfit(13, color: C.mute)),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text('Carb 88 g', style: outfit(12, color: C.mute)),
                const SizedBox(width: 16),
                Text('Prot 17 g', style: outfit(12, color: C.mute)),
                const SizedBox(width: 16),
                Text('Grassi 12 g', style: outfit(12, color: C.mute)),
              ],
            ),
          ],
        ),
      ),
      _sectionLabel('INGREDIENTI (FACOLTATIVO)', top: 14),
      const SizedBox(height: 8),
      Glass(
        child: Column(
          children: [
            _ing('Pasta secca', '90 g', top: 0),
            _ing('Passata di pomodoro', '120 g'),
            _ing('Olio extravergine', '10 g'),
          ],
        ),
      ),
      const SizedBox(height: 10),
      Row(
        children: [
          Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _orange,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('3', style: outfit(12, color: Colors.white)),
          ),
          const SizedBox(width: 10),
          Text('Gruppo NOVA stimato', style: outfit(12, color: C.mute)),
        ],
      ),
    ],
  );
}

class MieiAlimentiPage extends StatelessWidget {
  const MieiAlimentiPage({super.key});
  Widget _card(String n, String sub, String k, int nova) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Glass(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n, style: outfit(14)),
                const SizedBox(height: 2),
                Text(sub, style: outfit(11, color: C.mute)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(k, style: ndot(20, ls: .8)),
              Text('KCAL', style: outfit(10, color: C.mute)),
            ],
          ),
          const SizedBox(width: 12),
          _square(nova),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'I MIEI ALIMENTI',
    'CIBO',
    bottom: const WideButton('Nuovo alimento', Icons.add),
    [
      subTitle('Creati\nda te', top: 28),
      const SizedBox(height: 24),
      _chips(['Prodotti', 'Piatti', 'Ricette'], 0),
      _card('Biscotti integrali', 'Dolce Forno · per 100 g', '452', 4),
      _card('Yogurt greco 0%', 'Marca generica · per 100 g', '57', 1),
      _card('Pasta al pomodoro', 'Piatto · porzione media', '540', 3),
      _card('Insalata di pollo', 'Ricetta · 3 ingredienti', '310', 2),
      const SizedBox(height: 14),
      Glass(
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: C.chip,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_outlined, size: 20, color: C.accent),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                "Tocca un alimento per modificarlo o eliminarlo. Le registrazioni passate restano com'erano.",
                style: outfit(12, color: C.mute, h: 1.4),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
