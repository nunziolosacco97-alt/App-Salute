import 'package:flutter/material.dart';

import '../theme.dart';
import 'cibo.dart' show SubPage, subTitle;
import 'watch.dart';

Widget _col(List<Widget> k) =>
    Column(mainAxisSize: MainAxisSize.min, children: k);
Widget _sp(double h) => SizedBox(height: h);
Widget _n(String v, double size) => Text(
  v,
  style: ndot(size, color: wInk, ls: size / 20),
);
Widget _dot(Color c) => Container(
  width: 8,
  height: 8,
  decoration: BoxDecoration(shape: BoxShape.circle, color: c),
);
Widget _chipW(String t) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: .14),
    borderRadius: BorderRadius.circular(16),
  ),
  child: Text(t, style: outfit(12, color: wInk)),
);
Widget _btnGhost(String t) => Container(
  height: 38,
  padding: const EdgeInsets.symmetric(horizontal: 22),
  alignment: Alignment.center,
  decoration: BoxDecoration(
    color: Colors.white.withValues(alpha: .16),
    borderRadius: BorderRadius.circular(19),
  ),
  child: Text(t, style: outfit(13, color: wInk)),
);
Widget _stat(String v, String l) => Column(
  children: [
    Text(v, style: ndot(28, color: wInk, ls: 1)),
    wt(l, size: 10, ls: 1.6),
  ],
);

// ------------------------------------------------------------ CORSA A OBIETTIVO
List<Widget> corsaObiettivoWatch() => [
  WatchFace(
    caption: '1 · Scelta attività',
    child: _col([
      wt('SCEGLI', ls: 3),
      _sp(6),
      Text(
        'Corsa',
        style: outfit(34, w: FontWeight.w300, color: wInk),
      ),
      wt('ULTIMA · 11.02 KM', ls: 1.6),
      _sp(12),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final t in ['Cammin.', 'Interv.', 'Mezza'])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _chipW(t),
            ),
        ],
      ),
      _sp(14),
      wBtn('Avanti →'),
    ]),
  ),
  WatchFace(
    caption: '2 · Imposta obiettivo (ultima sessione in fondo)',
    child: _col([
      wt('OBIETTIVO KM', ls: 3),
      _sp(10),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final t in ['5', '8', '10', '15', '21.1'])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _chipW(t),
            ),
        ],
      ),
      _sp(10),
      wBig('11.02', 'km', 56),
      _sp(4),
      wt('★ ULTIMA SESSIONE', size: 11, ls: 1.8, color: wGreen),
      _sp(10),
      wBtn('Imposta obiettivo'),
    ]),
  ),
  WatchFace(
    caption: '3 · Pronto',
    child: _col([
      wt('OBIETTIVO · 11.02 KM', ls: 2),
      _sp(8),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(wGreen),
          const SizedBox(width: 8),
          wt('GPS PRONTO', color: wGreen, ls: 2),
        ],
      ),
      _sp(18),
      wBtn('Via', h: 52),
    ]),
  ),
  WatchFace(
    ring: 1,
    caption: '4 · Conto alla rovescia',
    child: _col([wt('OBIETTIVO · 11.02 KM', ls: 2), _sp(8), _n('3', 110)]),
  ),
  WatchFace(
    ring: .55,
    caption: '5 · In corsa verso l\'obiettivo',
    child: _col([
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(wGreen),
          const SizedBox(width: 8),
          wt('CORSA · GPS', color: wGreen, ls: 2),
        ],
      ),
      _sp(4),
      wBig('6.02', 'km', 64),
      wt('MANCANO 5.00 KM', size: 12, ls: 1.6),
      _sp(10),
      _n('00:32:14', 30),
    ]),
  ),
  WatchFace(
    caption: '6 · Metriche (scorri)',
    child: _col([
      wt('METRICHE', ls: 3),
      _sp(12),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_stat("5'21\"", 'RITMO'), _stat('158', 'FC')],
      ),
      _sp(6),
      wt('ZONA 3 · 139–160 BPM', size: 11, ls: 1.4, color: wGreen),
      _sp(10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_stat('178', 'CADENZA'), _stat('362', 'KCAL')],
      ),
    ]),
  ),
  WatchFace(
    caption: '7 · Pausa',
    child: _col([
      wt('IN PAUSA', ls: 3),
      _sp(6),
      _n('00:32:14', 44),
      _sp(4),
      wt('6.02 KM · MANCANO 5.00', size: 12, ls: 1.4),
      _sp(14),
      wBtn('Riprendi'),
      _sp(8),
      _btnGhost('Termina'),
    ]),
  ),
  WatchFace(
    ring: 1,
    caption: '8 · Obiettivo raggiunto',
    child: _col([
      const Icon(Icons.check, size: 30, color: wGreen),
      wt('OBIETTIVO RAGGIUNTO', color: wGreen, ls: 2.4),
      _sp(6),
      wBig('11.02', 'km', 60),
      _sp(4),
      _n('00:59:40', 26),
      _sp(12),
      wBtn('Continua'),
    ]),
  ),
  WatchFace(
    caption: '9 · Extra oltre l\'obiettivo',
    child: _col([
      wt('EXTRA', ls: 3),
      _sp(4),
      wBig('+0.48', 'km', 60),
      wt('REGISTRATI 11.02 KM', size: 12, ls: 1.6),
      _sp(10),
      _n('01:02:14', 30),
    ]),
  ),
  WatchFace(
    caption: '10 · Riepilogo finale',
    child: _col([
      wt('RIEPILOGO', ls: 3),
      _sp(4),
      wBig('11.02', 'km', 52),
      wt('+0.48 extra · non conteggiati', size: 12, ls: .4),
      _sp(10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_stat('59:40', 'DURATA'), _stat("5'25\"", 'RITMO')],
      ),
      _sp(4),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_stat('160', 'FC MEDIA'), _stat('829', 'KCAL')],
      ),
      _sp(8),
      wBtn('Salva'),
    ]),
  ),
];

// ------------------------------------------------------------ MOVIMENTO
List<Widget> movimentoWatch() => [
  WatchFace(
    ring: .78,
    caption: '1 · Movimento',
    child: _col([
      wt('MOVIMENTO · OGGI', ls: 2.6),
      _sp(6),
      _n('7.842', 56),
      wt('/ 10.000 PASSI', size: 12, ls: 1.6),
      _sp(12),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          wBig('5.9', 'KM', 26),
          const SizedBox(width: 20),
          wBig('74', 'MIN', 26),
        ],
      ),
    ]),
  ),
  WatchFace(
    caption: '2 · Camminata rilevata (automatica)',
    child: _col([
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(wGreen),
          const SizedBox(width: 8),
          wt('CAMMINATA · AUTO', color: wGreen, ls: 2),
        ],
      ),
      _sp(6),
      wBig('2.31', 'km', 64),
      _sp(4),
      _n('00:24:10', 28),
      _sp(10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [_stat('3.120', 'PASSI'), _stat('104', 'FC')],
      ),
    ]),
  ),
  WatchFace(
    caption: '3 · Menu a 5 sezioni',
    child: _col([
      wt('MENU', ls: 3),
      _sp(10),
      for (final (i, t, v) in [
        (Icons.directions_run, 'Sport', '6.02'),
        (Icons.directions_walk, 'Movim.', '7.842'),
        (Icons.restaurant, 'Cibo', '318'),
        (Icons.monitor_weight_outlined, 'Peso', '72.4'),
        (Icons.sentiment_satisfied_alt, 'Benessere', 'Sereno'),
      ])
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: SizedBox(
            width: 200,
            child: Row(
              children: [
                Icon(i, size: 18, color: wInk),
                const SizedBox(width: 10),
                Text(t, style: outfit(13, color: wInk)),
                const Spacer(),
                Text(v, style: ndot(15, color: wInk)),
              ],
            ),
          ),
        ),
    ]),
  ),
];

// ------------------------------------------------------------ QUADRANTI, NOTIFICHE, TILE
List<Widget> quadrantiWatch() => [
  WatchFace(
    ring: .78,
    caption: '1 · Quadrante principale',
    child: _col([
      wt('LUN 9 NOV', ls: 3),
      _sp(4),
      _n('12:20', 72),
      _sp(6),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _stat('7.842', 'PASSI'),
          const SizedBox(width: 26),
          _stat('6.02', 'KM'),
        ],
      ),
    ]),
  ),
  WatchFace(
    ring: .78,
    caption: '2 · Quadrante minimale (anello passi)',
    child: _col([
      wt('LUN 9 NOV', ls: 3),
      _sp(4),
      _n('12:20', 72),
      _sp(4),
      wt('7.842 / 10.000', size: 12, ls: 1.4),
    ]),
  ),
  WatchFace(
    caption: '3 · Notifica: nessun cibo',
    child: _col([
      const Icon(Icons.restaurant, size: 30, color: wInk),
      _sp(8),
      Text(
        'Nessun pasto\nregistrato',
        textAlign: TextAlign.center,
        style: outfit(24, w: FontWeight.w300, color: wInk, h: 1.1),
      ),
      _sp(6),
      wt('SONO LE 20:30', size: 11, ls: 2),
      _sp(12),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          wBtn('Registra'),
          const SizedBox(width: 8),
          _btnGhost('Dopo'),
        ],
      ),
    ]),
  ),
  WatchFace(
    caption: '4 · Notifica: poco movimento',
    child: _col([
      const Icon(Icons.directions_walk, size: 30, color: wInk),
      _sp(6),
      _n('1.240', 48),
      wt('PASSI · OBIETTIVO 10.000', size: 11, ls: 1.2),
      _sp(10),
      Text('Fai una camminata', style: outfit(16, color: wInk)),
      _sp(10),
      wBtn('Ok'),
    ]),
  ),
  WatchFace(
    ring: .78,
    caption: '1 · Tile passi',
    child: _col([
      wt('PASSI', ls: 3),
      _sp(4),
      _n('7.842', 56),
      wt('OBIETTIVO 10.000', size: 12, ls: 1.6),
      _sp(6),
      Text('6.02 km oggi', style: outfit(12, color: wMute)),
    ]),
  ),
  WatchFace(
    caption: '2 · Tile corsa',
    child: _col([
      wt('CORSA', ls: 3),
      _sp(4),
      wBig('11.02', 'km', 56),
      wt('ULTIMA · MAR 3 NOV', size: 11, ls: 1.6),
      _sp(10),
      wBtn('Avvia'),
    ]),
  ),
];

Widget _gallery(String title, String sub, List<Widget> faces) =>
    SubPage('OROLOGIO', 'ANTEPRIMA', [
      subTitle(title, top: 18),
      Padding(
        padding: const EdgeInsets.only(top: 6, bottom: 22),
        child: Text(sub, style: outfit(12, color: C.mute, h: 1.4)),
      ),
      for (final w in faces)
        Center(
          child: FittedBox(fit: BoxFit.scaleDown, child: w),
        ),
    ], dock: false);

class OrologioCorsaPage extends StatelessWidget {
  const OrologioCorsaPage({super.key});
  @override
  Widget build(BuildContext context) => _gallery(
    'Corsa a obiettivo',
    'OnePlus Watch 3 · obiettivo km → corsa → extra → riepilogo',
    corsaObiettivoWatch(),
  );
}

class OrologioMovimentoPage extends StatelessWidget {
  const OrologioMovimentoPage({super.key});
  @override
  Widget build(BuildContext context) => _gallery(
    'Movimento',
    'Passi, camminata e menu a 5 sezioni',
    movimentoWatch(),
  );
}

class OrologioQuadrantiPage extends StatelessWidget {
  const OrologioQuadrantiPage({super.key});
  @override
  Widget build(BuildContext context) => _gallery(
    'Quadranti e tile',
    'Quadranti, notifiche e tile: scorri dal quadrante',
    quadrantiWatch(),
  );
}
