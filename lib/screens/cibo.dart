import 'package:flutter/material.dart';
import '../theme.dart';

// Colori NOVA / stato
const _green = Color(0xFF2F9E63);
const _greenBg = Color(0xFFE6F6EE);
const _orange = Color(0xFFD9822B);
const _badRing = Color(0xFFE2655C);

Color _nova(int n) => switch (n) { 1 => _green, 2 => const Color(0xFF7AA83A), 3 => _orange, _ => C.bad };

/// Pagina di dettaglio con scroll sfumato in basso (56 px) e dock opzionale.
class _Sub extends StatelessWidget {
  final String title, right;
  final List<Widget> children;
  final Widget? bottom;
  final bool dock;
  const _Sub(this.title, this.right, this.children, {this.bottom, this.dock = true});
  @override
  Widget build(BuildContext context) => Scaffold(
        body: PhonePage(
          title: title,
          right: right,
          dock: dock ? Section.cibo : null,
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
                padding: const EdgeInsets.only(bottom: 24), children: children),
          ),
        ),
      );
}

Widget _title(String t, {double size = 36, double top = 26}) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(t, style: outfit(size, w: FontWeight.w300, ls: -.4, h: 1.1)));

Widget _novaBadge(int n, {String? text}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
          color: n == 4 ? C.badBg : C.chip,
          borderRadius: BorderRadius.circular(10),
          border: n == 4 ? Border.all(color: _badRing) : null),
      child: Text(text ?? 'NOVA $n${n == 4 ? ' ✕' : ''}',
          style: outfit(10, color: n == 4 ? C.bad : C.accent)),
    );

Widget _square(int n) => Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: _nova(n), borderRadius: BorderRadius.circular(8)),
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

Widget _sectionLabel(String t, {double top = 16}) =>
    Padding(padding: EdgeInsets.only(top: top), child: label(t, ls: 1.5));

/// Riga alimento: quadrato NOVA, nome, sotto, kcal e +.
Widget _foodRow(int nova, String name, String sub, String kcal, String unit,
        {double pad = 12}) =>
    Container(
      padding: EdgeInsets.symmetric(vertical: pad),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
      child: Row(children: [
        _square(nova),
        const SizedBox(width: 12),
        Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, style: outfit(14)),
          const SizedBox(height: 2),
          Text(sub, style: outfit(11, color: C.mute)),
        ])),
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(kcal, style: ndot(18)),
            Text(unit, style: outfit(9, color: C.mute)),
          ]),
        ),
        _plus(),
      ]),
    );

Widget _chips(List<String> items, int active, {double fs = 13}) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (var i = 0; i < items.length; i++)
        Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: fs > 12 ? 8 : 6),
          decoration: BoxDecoration(
              color: i == active ? C.dark : C.chip,
              borderRadius: BorderRadius.circular(19)),
          child: Text(items[i], style: outfit(fs, color: i == active ? Colors.white : C.ink)),
        )
    ]);

Widget _searchBar(String text, {bool filled = false}) => Container(
      height: 48,
      margin: const EdgeInsets.only(top: 14),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .7),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: C.line)),
      child: Row(children: [
        const Icon(Icons.search, size: 20, color: C.mute),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: outfit(15, color: filled ? C.ink : C.mute))),
        if (filled) Text('✕', style: outfit(13, color: C.mute)),
        const SizedBox(width: 10),
        const Icon(Icons.qr_code_scanner, size: 22, color: C.accent),
      ]),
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
              right: left ? BorderSide.none : side),
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(top && left ? 10 : 0),
              topRight: Radius.circular(top && !left ? 10 : 0),
              bottomLeft: Radius.circular(!top && left ? 10 : 0),
              bottomRight: Radius.circular(!top && !left ? 10 : 0)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const bars = [1, 0, 2, 0, 1, 0, 3, 0, 1, 0, 1, 0, 2, 0, 1, 0, 3, 0, 2, 0, 1, 0, 1, 0];
    return Scaffold(
      body: PhonePage(
        title: 'SCANNER',
        right: 'CIBO',
        body: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _title('Inquadra\nil codice', size: 40, top: 24),
          const SizedBox(height: 18),
          Expanded(
            child: GestureDetector(
             onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SchedaProdottoPage())),
             child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const RadialGradient(
                    center: Alignment(0, -.2),
                    radius: .8,
                    colors: [Color(0xFF3A3F6A), Color(0xFF14153A)],
                    stops: [0, .7]),
              ),
              alignment: Alignment.center,
              child: SizedBox(
                width: 250,
                height: 150,
                child: Stack(children: [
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
                      child: Row(children: [
                        for (var i = 0; i < bars.length; i++)
                          if (i % 2 == 0)
                            Expanded(flex: bars[i], child: Container(color: Colors.white))
                          else
                            const Expanded(child: SizedBox()),
                      ]),
                    ),
                  ),
                  Positioned(
                    left: 14,
                    right: 14,
                    top: 74,
                    child: Container(height: 2, decoration: const BoxDecoration(
                        color: C.accent2,
                        boxShadow: [BoxShadow(color: C.accent2, blurRadius: 14)])),
                  ),
                ]),
              ),
            )),
          ),
          const SizedBox(height: 20),
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            for (final (i, t) in [
              (Icons.flashlight_on_outlined, 'Torcia'),
              (Icons.keyboard_alt_outlined, 'Inserisci codice'),
              (Icons.photo_camera_outlined, 'Foto etichetta'),
            ])
              Column(children: [
                _circleBtn(i, s: 50),
                const SizedBox(height: 6),
                Text(t, style: outfit(11, color: C.mute)),
              ]),
          ]),
          const SizedBox(height: 16),
          Center(
              child: Text('Dati da Open Food Facts · NOVA e zuccheri aggiunti',
                  style: outfit(12, color: C.mute))),
        ]),
      ),
    );
  }
}

// ------------------------------------------------------------ SCHEDA PRODOTTO
class SchedaProdottoPage extends StatelessWidget {
  const SchedaProdottoPage({super.key});
  Widget _row(String n, String v, {String? sub, Color? col}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration:
            const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(n, style: outfit(14, color: col ?? C.ink)),
            if (sub != null) Text(sub, style: outfit(11, color: C.mute)),
          ]),
          Text(v, style: ndot(20, color: col ?? C.ink)),
        ]),
      );
  @override
  Widget build(BuildContext context) => _Sub(
        'SCHEDA PRODOTTO',
        'BARCODE ···4821',
        dock: false,
        bottom: Column(children: [
          Row(children: [
            _circleBtn(Icons.shopping_bag_outlined),
            const SizedBox(width: 10),
            const Expanded(child: _Wide('Aggiungi al pasto', Icons.add)),
          ]),
          const SizedBox(height: 10),
          Text("L'icona a sinistra pesa con la bilancia Hoto",
              style: outfit(11, color: C.mute)),
        ]),
        [
          const SizedBox(height: 22),
          Row(children: [
            Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
                child: Text('DF', style: outfit(13, color: C.accent))),
            const SizedBox(width: 10),
            label('DOLCE FORNO', size: 12, ls: 1.9),
          ]),
          const SizedBox(height: 8),
          Text('Biscotti al\ncioccolato',
              style: outfit(38, w: FontWeight.w300, ls: -.4, h: 1.1)),
          const SizedBox(height: 12),
          Row(children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: C.bad, borderRadius: BorderRadius.circular(12)),
                child: Text('Poco sano', style: outfit(12, color: Colors.white))),
            const SizedBox(width: 8),
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                    color: C.badBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _badRing)),
                child: Text('NOVA 4 ✕ ultra-processato',
                    style: outfit(12, color: C.bad))),
          ]),
          _sectionLabel('PER 100 G'),
          _row('Energia', '478 kcal'),
          _row('Zuccheri', '31 g', sub: 'di cui aggiunti 24 g', col: C.bad),
          _row('Grassi', '22 g'),
          _row('Sale', '0.9 g'),
          _row('Proteine', '6.1 g'),
          const SizedBox(height: 12),
          Glass(
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                label('PORZIONE', ls: 1.3),
                Text('30 g', style: ndot(34, ls: 1.3)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Per questa porzione', style: outfit(11, color: C.mute)),
                Text('143 kcal', style: ndot(24, ls: 1)),
              ]),
            ]),
          ),
        ],
      );
}

class _Wide extends StatelessWidget {
  final String text;
  final IconData icon;
  const _Wide(this.text, this.icon);
  @override
  Widget build(BuildContext context) => Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration:
            BoxDecoration(color: C.dark, borderRadius: BorderRadius.circular(27)),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(text, style: outfit(15, color: Colors.white)),
          const SizedBox(width: 12),
          Icon(icon, size: 18, color: Colors.white),
        ]),
      );
}

// ------------------------------------------------------------ ANALISI PIATTO
class AnalisiPiattoPage extends StatelessWidget {
  const AnalisiPiattoPage({super.key});
  Widget _item(int i, String name, int nova, String desc, String qty, String kcal,
          {Color? col}) =>
      Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration:
            const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 2),
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: C.dark, shape: BoxShape.circle),
              child: Text('$i', style: outfit(12, color: Colors.white))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(child: Text(name, style: outfit(14, color: col ?? C.ink))),
              _novaBadge(nova),
            ]),
            const SizedBox(height: 3),
            Text(desc, style: outfit(11, color: C.mute, h: 1.4)),
            const SizedBox(height: 5),
            Row(children: [
              Text(qty, style: ndot(15, ls: .6)),
              Text(' stimati · ', style: outfit(11, color: C.mute)),
              Text(kcal, style: ndot(15, ls: .6, color: col ?? C.ink)),
            ]),
          ])),
        ]),
      );

  Widget _bubble(double l, double t, String n) => Positioned(
      left: l,
      top: t,
      child: Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [
            BoxShadow(color: Color(0x59000000), blurRadius: 8, offset: Offset(0, 2))
          ]),
          child: Text(n, style: outfit(12))));

  @override
  Widget build(BuildContext context) => _Sub(
        'ANALISI PIATTO',
        'STIMA DALLA FOTO',
        dock: false,
        bottom: const _Wide('Conferma pasto', Icons.check),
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
                  stops: [0, .75]),
            ),
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _PlatePainter())),
              _bubble(98, 92, '1'),
              _bubble(222, 82, '2'),
              _bubble(224, 150, '3'),
              Positioned(
                left: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .45),
                      borderRadius: BorderRadius.circular(14)),
                  child: Text('CENA · 20:31',
                      style: outfit(11, color: Colors.white, ls: 1.1)),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 14),
          Row(crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic, children: [
              Text('742', style: ndot(52, ls: 2)),
              const SizedBox(width: 6),
              Text('kcal', style: outfit(18)),
            ]),
            Text('affidabilità media\ncorreggi i grammi se serve',
                textAlign: TextAlign.right, style: outfit(11, color: C.mute)),
          ]),
          _item(1, 'Pasta integrale al pomodoro', 3,
              "Pasta di grano integrale cotta, condita con sugo di pomodoro e un filo d'olio.",
              '180 g', '520 kcal'),
          _item(2, 'Petto di pollo', 1,
              'Petto di pollo cotto, alla piastra. Fonte di proteine magre.', '90 g',
              '150 kcal'),
          _item(3, 'Biscotti al cioccolato', 4,
              'Prodotto industriale con zuccheri aggiunti (9 g) e grassi vegetali.',
              '2 pz', '72 kcal',
              col: C.bad),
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
    Paint f(int col, [double o = 1]) => Paint()..color = Color(col).withValues(alpha: o);
    c.drawOval(Rect.fromCenter(center: const Offset(171, 136), width: 256, height: 196),
        f(0xFF000000, .25));
    c.drawOval(Rect.fromCenter(center: const Offset(167, 120), width: 256, height: 196),
        f(0xFFF4F1EC));
    c.drawOval(Rect.fromCenter(center: const Offset(167, 120), width: 208, height: 156),
        f(0xFFECE8E1));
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
        pasta);
    c.drawCircle(const Offset(122, 116), 30, f(0xFFE5B565, .35));
    for (final o in const [Offset(108, 104), Offset(132, 126), Offset(118, 132)]) {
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
          Rect.fromCenter(center: Offset.zero, width: rect.width, height: rect.height),
          const Radius.circular(13));
      c.drawRRect(rr, chicken);
      c.drawRRect(rr, edge);
      c.restore();
    }
    c.drawCircle(const Offset(232, 164), 17, f(0xFF5B3A2C));
    c.drawCircle(const Offset(214, 170), 15, f(0xFF6D4636));
    for (final o in const [Offset(226, 160), Offset(236, 168), Offset(210, 168), Offset(218, 176)]) {
      c.drawCircle(o, 2, f(0xFF3B241A));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

// ------------------------------------------------------------ NOTIFICHE
class NotifichePage extends StatelessWidget {
  const NotifichePage({super.key});
  Widget _n(IconData i, String time, String t, String d, {Widget? actions}) => Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .75),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: C.line)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(color: C.dark, shape: BoxShape.circle),
                child: Icon(i, size: 12, color: Colors.white)),
            const SizedBox(width: 10),
            Text(time, style: outfit(11, color: C.mute, ls: .9)),
          ]),
          const SizedBox(height: 8),
          Text(t, style: outfit(15)),
          const SizedBox(height: 3),
          Text(d, style: outfit(12, color: C.mute, h: 1.4)),
          if (actions != null) Padding(padding: const EdgeInsets.only(top: 10), child: actions),
        ]),
      );
  @override
  Widget build(BuildContext context) => Scaffold(
        body: PhonePage(
          title: 'NOTIFICHE',
          right: 'LUN 9 NOV',
          body: ListView(padding: EdgeInsets.zero, children: [
            const SizedBox(height: 12),
            Center(child: Text('20:30', style: ndot(84, ls: 5))),
            Center(child: label('LUNEDÌ 9 NOVEMBRE', size: 12, ls: 1.7)),
            const SizedBox(height: 18),
            _n(Icons.restaurant, '20:30', 'Nessun pasto registrato oggi',
                'Sono le 20:30 e non hai inserito niente. Registra la cena prima di dimenticarla.',
                actions: Row(children: [
                  const Tag('Registra ora'),
                  const SizedBox(width: 8),
                  const Tag('Più tardi'),
                ])),
            _n(Icons.directions_walk, '18:00', 'Oggi ti sei mosso poco',
                "1.240 passi su 10.000. Una camminata di 20 minuti ti avvicina all'obiettivo."),
            _n(Icons.directions_walk, '17:42', 'Obiettivo passi raggiunto',
                '10.962 passi oggi. Ottimo lavoro.'),
            _n(Icons.restaurant, '21:10', 'Cheat day oltre il massimo',
                '2.240 kcal: superate le 2.100 concesse. Il giorno diventa rosso.'),
          ]),
        ),
      );
}

// ------------------------------------------------------------ RICERCA
class CercaAlimentoPage extends StatelessWidget {
  final bool recenti;
  const CercaAlimentoPage({super.key, this.recenti = false});
  @override
  Widget build(BuildContext context) => _Sub(
        'AGGIUNGI',
        'PRANZO',
        [
          _title('Cerca un\nalimento'),
          _searchBar(recenti ? 'Cerca un alimento' : 'yogurt', filled: !recenti),
          const SizedBox(height: 12),
          _chips(['Tutti', 'Recenti', 'Preferiti', 'Ricette'], recenti ? 1 : 0),
          if (!recenti) ...[
            const SizedBox(height: 6),
            _foodRow(1, 'Yogurt greco 0%', 'Latteria Alba', '57', 'KCAL / 100 G'),
            _foodRow(1, 'Yogurt bianco intero', 'Latteria Alba', '61', 'KCAL / 100 G'),
            _foodRow(4, 'Yogurt magro alla vaniglia', 'Dolce Forno', '52', 'KCAL / 100 G'),
            _foodRow(4, 'Yogurt alla frutta', 'Dolce Forno', '98', 'KCAL / 100 G'),
            const SizedBox(height: 12),
            Glass(
                child: Row(children: [
              Expanded(
                  child: Text.rich(TextSpan(children: [
                TextSpan(text: 'Non lo trovi?\n', style: outfit(13)),
                TextSpan(
                    text: 'Aggiungi un alimento tuo', style: outfit(11, color: C.mute)),
              ]))),
              const Icon(Icons.chevron_right, size: 18, color: C.mute),
            ])),
          ] else ...[
            _sectionLabel('OGGI · LUN 9 NOV', top: 10),
            _foodRow(1, 'Yogurt greco 0%', '125 g · Latteria Alba', '71', 'KCAL', pad: 11),
            _foodRow(3, 'Pasta integrale al pomodoro', '180 g · Casa Verde', '520', 'KCAL',
                pad: 11),
            _sectionLabel('IERI · DOM 8 NOV'),
            _foodRow(1, 'Petto di pollo alla griglia', '150 g · Generico', '248', 'KCAL',
                pad: 11),
            _foodRow(1, 'Insalata mista', '200 g · Generico', '40', 'KCAL', pad: 11),
            _sectionLabel('SAB 7 NOV'),
            _foodRow(4, 'Biscotti al cioccolato', '30 g · Dolce Forno', '143', 'KCAL',
                pad: 11),
          ],
        ],
      );
}

// ------------------------------------------------------------ DETTAGLIO ALIMENTO
class DettaglioAlimentoPage extends StatelessWidget {
  const DettaglioAlimentoPage({super.key});
  Widget _pill(String t, Color bg, Color fg) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(t, style: outfit(12, color: fg)));
  Widget _list(String head, Color col, Color bg, String mark, List<String> items) =>
      Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          label(head, color: col, ls: 1.3),
          for (final t in items)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 20, child: Text(mark, style: outfit(12, color: col))),
                Expanded(child: Text(t, style: outfit(12, h: 1.3))),
              ]),
            ),
        ]),
      );
  @override
  Widget build(BuildContext context) => _Sub(
        'AGGIUNGI',
        'PRANZO',
        dock: false,
        bottom: const _Wide('Aggiungi al pranzo', Icons.check),
        [
          const SizedBox(height: 18),
          Row(children: [
            Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: C.chip, shape: BoxShape.circle),
                child: Text('DF', style: outfit(12, color: C.accent))),
            const SizedBox(width: 10),
            label('DOLCE FORNO', size: 12, ls: 1.9),
          ]),
          const SizedBox(height: 6),
          Text('Yogurt magro\nalla vaniglia',
              style: outfit(32, w: FontWeight.w300, ls: -.3, h: 1.1)),
          const SizedBox(height: 10),
          Row(children: [
            _pill('Poco sano', C.bad, Colors.white),
            const SizedBox(width: 8),
            _pill('NOVA 4 ✕ ultra-processato', C.badBg, C.bad),
          ]),
          const SizedBox(height: 14),
          Glass(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                label('QUANTITÀ', ls: 1.3),
                label('1 VASETTO · MONODOSE', ls: 1.3),
              ]),
              const SizedBox(height: 6),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration:
                        const BoxDecoration(color: C.chip, shape: BoxShape.circle),
                    child: Text('−', style: outfit(24, w: FontWeight.w300))),
                Row(crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic, children: [
                  Text('125', style: ndot(46, ls: 1.8)),
                  const SizedBox(width: 6),
                  Text('g', style: outfit(16)),
                ]),
                Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration:
                        const BoxDecoration(color: C.chip, shape: BoxShape.circle),
                    child: Text('+', style: outfit(24, w: FontWeight.w300))),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 8, alignment: WrapAlignment.center, children: [
                for (final (i, t) in ['1 vasetto', '½', '100 g', 'Altro'].indexed)
                  Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                      decoration: BoxDecoration(
                          color: i == 0 ? C.dark : C.chip,
                          borderRadius: BorderRadius.circular(17)),
                      child: Text(t, style: outfit(13, color: i == 0 ? Colors.white : C.ink))),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          const StatRow([('kcal', '65'), ('Carbo g', '11'), ('Proteine g', '5.3'), ('Grassi g', '0.1')],
              dotValue: true, valueSize: 22),
          _sectionLabel('INGREDIENTI', top: 12),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            _pill('Latte scremato', _greenBg, _green),
            _pill('Fermenti lattici', _greenBg, _green),
            _pill('Zucchero', C.badBg, C.bad),
            _pill('Amido modificato', C.badBg, C.bad),
            _pill('Aromi', C.chip, C.ink),
            _pill('Addensanti', C.chip, C.ink),
          ]),
          const SizedBox(height: 4),
          _list('OTTIMO PER', _green, _greenBg, '✓',
              ['Pochi grassi · 0.1 g', 'Fonte di proteine · 4.2 g', 'Calcio']),
          _list('PESSIMO PER', C.bad, C.badBg, '✕',
              ['Zuccheri aggiunti · 7 g', 'Amido modificato', 'Ultra-processato']),
          const SizedBox(height: 8),
          Text('Dati da Open Food Facts · per 100 g: 52 kcal',
              style: outfit(10, color: C.mute)),
        ],
      );
}

// ------------------------------------------------------------ ANALISI GIORNO
class AnalisiGiornoPage extends StatelessWidget {
  const AnalisiGiornoPage({super.key});
  Widget _m(String n, String v, double f) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(n, style: outfit(13)),
            Text(v, style: outfit(12, color: C.mute)),
          ]),
          const SizedBox(height: 6),
          Bar(f, height: 8),
        ]),
      );
  Widget _d(String n, String v) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration:
            const BoxDecoration(border: Border(bottom: BorderSide(color: C.line))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic, children: [
          Text(n, style: outfit(13)),
          Row(crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic, children: [
            Text(v, style: ndot(18, ls: .7)),
            Text(' g', style: outfit(11, color: C.mute)),
          ]),
        ]),
      );
  @override
  Widget build(BuildContext context) => _Sub('ANALISI', 'OGGI · LUN 9 NOV', [
        _title('Cosa hai\nmangiato'),
        const SizedBox(height: 14),
        Glass(
            child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('Energia', style: outfit(13)),
            Text('1.482 / 1.800 kcal', style: outfit(12, color: C.mute)),
          ]),
          const SizedBox(height: 6),
          const Bar(.82, height: 8),
          _m('Carboidrati', '163 g / 220 g', .74),
          _m('Proteine', '92 g / 110 g', .84),
          _m('Grassi', '49 g / 60 g', .82),
        ])),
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
            child: Row(children: [
              Expanded(flex: 52, child: Container(color: _green)),
              Expanded(flex: 8, child: Container(color: const Color(0xFF7AA83A))),
              Expanded(flex: 40, child: Container(color: _orange)),
            ]),
          ),
        ),
        const SizedBox(height: 6),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('NOVA 1 · 52%', style: outfit(11, color: C.mute)),
          Text('Nessun NOVA 4 oggi ✓', style: outfit(11, color: _green)),
        ]),
      ]);
}

// ------------------------------------------------------------ ANDAMENTO
class AndamentoCiboPage extends StatelessWidget {
  const AndamentoCiboPage({super.key});
  @override
  Widget build(BuildContext context) => _Sub('ANDAMENTO', 'CIBO', [
        _title('La tua\nsettimana'),
        Container(
          margin: const EdgeInsets.only(top: 14),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: C.chip, borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            Expanded(
                child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: C.dark, borderRadius: BorderRadius.circular(18)),
                    child: Text('Settimana', style: outfit(13, color: Colors.white)))),
            Expanded(
                child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    alignment: Alignment.center,
                    child: Text('Mese', style: outfit(13)))),
          ]),
        ),
        const SizedBox(height: 14),
        Glass(
            child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('2 – 8 NOV', style: outfit(11, color: C.mute)),
            Text('- - tetto 1.800', style: outfit(11, color: C.mute)),
          ]),
          const SizedBox(height: 8),
          const SizedBox(height: 150, width: double.infinity, child: CustomPaint(painter: _WeekPainter())),
        ])),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (final (c, t) in [(C.accent, 'nel tetto'), (_orange, 'cheat day'), (C.bad, 'oltre il massimo')])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Text.rich(TextSpan(children: [
                TextSpan(text: '● ', style: outfit(11, color: c)),
                TextSpan(text: t, style: outfit(11, color: C.mute)),
              ])),
            ),
        ]),
        const SizedBox(height: 14),
        const StatRow([('Media kcal', '1.853'), ('Dieta', '5/7'), ('NOVA 4', '1 giorno')],
            dotValue: true, valueSize: 22),
        const SizedBox(height: 10),
        const StatRow([('Carb media', '205 g'), ('Prot media', '104 g'), ('Grassi media', '58 g')],
            dotValue: true, valueSize: 20),
      ]);
}

class _WeekPainter extends CustomPainter {
  const _WeekPainter();
  @override
  void paint(Canvas c, Size s) {
    final k = s.width / 298;
    const tops = [42.3, 38.6, 40.7, 24.5, 39.1, 43.8, 18.3];
    const cols = [C.accent, C.accent, C.accent, _orange, C.accent, C.accent, C.bad];
    const days = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    final dash = Paint()
      ..color = C.mute
      ..strokeWidth = 1.2;
    for (var x = 0.0; x < 298; x += 9) {
      c.drawLine(Offset(x * k, 38.1), Offset((x + 4) * k, 38.1), dash);
    }
    for (var i = 0; i < 7; i++) {
      final x = (6 + 42.0 * i) * k;
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(x, tops[i], 28 * k, 132 - tops[i]), const Radius.circular(8)),
          Paint()..color = cols[i]);
      final tp = TextPainter(
          text: TextSpan(text: days[i], style: outfit(11, color: C.mute)),
          textDirection: TextDirection.ltr)
        ..layout();
      tp.paint(c, Offset(x + 14 * k - tp.width / 2, 136 - tp.height / 2 + 4));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
