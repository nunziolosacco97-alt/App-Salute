import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cibo.dart';

const _orange = Color(0xFFD9822B);
const _orangeRing = Color(0xFFEAA95F);
const _orangeBg = Color(0xFFFFF1E0);
const _ring = Color(0xFFE2655C);
const _green = Color(0xFF2F9E63);

Widget _sec(String t, {double top = 18}) => Padding(
  padding: EdgeInsets.only(top: top, bottom: 8),
  child: label(t, ls: 1.5),
);

Widget _circle(Widget child, {Color bg = C.chip, double s = 40, Color? ring}) =>
    Container(
      width: s,
      height: s,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring),
      ),
      child: child,
    );

Widget _kv(String big, String unit, {double size = 76, Color color = C.ink}) =>
    Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: big,
            style: ndot(size, color: color, ls: 3),
          ),
          TextSpan(
            text: ' $unit',
            style: outfit(size / 4, color: color),
          ),
        ],
      ),
    );

Widget _stepperRow(String value, {String unit = ''}) => Glass(
  child: Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(text: value, style: ndot(40, ls: 1.6)),
              if (unit.isNotEmpty) TextSpan(text: '  $unit', style: outfit(15)),
            ],
          ),
        ),
      ),
      for (final s in ['−', '+'])
        Container(
          margin: const EdgeInsets.only(left: 8),
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: C.chip,
            shape: BoxShape.circle,
          ),
          child: Text(s, style: outfit(22, w: FontWeight.w300)),
        ),
    ],
  ),
);

// ------------------------------------------------------------ REGISTRA PASTO
class RegistraPastoPage extends StatelessWidget {
  const RegistraPastoPage({super.key});
  Widget _opt(BuildContext c, IconData i, String t, String d, Widget? to) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: GestureDetector(
          onTap: to == null
              ? null
              : () => Navigator.push(c, MaterialPageRoute(builder: (_) => to)),
          child: Glass(
            child: Row(
              children: [
                _circle(Icon(i, size: 20, color: C.accent), s: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t, style: outfit(14)),
                      const SizedBox(height: 2),
                      Text(d, style: outfit(11, color: C.mute)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, size: 18, color: C.mute),
              ],
            ),
          ),
        ),
      );
  @override
  Widget build(BuildContext context) => SubPage('REGISTRA PASTO', 'LUN 9', [
    subTitle('Cosa hai\nmangiato?', size: 40, top: 20),
    Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Wrap(
        spacing: 8,
        children: [
          for (final (i, t) in [
            'Colazione',
            'Pranzo',
            'Cena',
            'Spuntino',
          ].indexed)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: i == 2 ? C.dark : C.chip,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Text(
                t,
                style: outfit(13, color: i == 2 ? Colors.white : C.ink),
              ),
            ),
        ],
      ),
    ),
    _opt(
      context,
      Icons.scale_outlined,
      'Pesa con la bilancia',
      'Hoto · peso in tempo reale',
      const BilanciaHotoPage(),
    ),
    _opt(
      context,
      Icons.qr_code_scanner,
      'Scansiona il codice',
      'Open Food Facts · zuccheri e NOVA',
      const ScannerPage(),
    ),
    _opt(
      context,
      Icons.photo_camera_outlined,
      'Fotografa la cena',
      'Stima dal piatto, da confermare',
      const AnalisiPiattoPage(),
    ),
    _opt(
      context,
      Icons.search,
      'Cerca o inserisci a mano',
      'Ricette salvate incluse',
      const CercaAlimentoPage(),
    ),
    const SizedBox(height: 16),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('1.480 / 2.100 kcal', style: outfit(12)),
        Text('620 rimanenti', style: outfit(12, color: C.mute)),
      ],
    ),
    const SizedBox(height: 8),
    const Bar(.70),
  ], dockLabel: 'Registra pasto');
}

// ------------------------------------------------------------ BILANCIA HOTO
class BilanciaHotoPage extends StatelessWidget {
  const BilanciaHotoPage({super.key});
  Widget _mac(String v, String l) => Expanded(
    child: Column(
      children: [
        Text(v, style: ndot(26, ls: 1)),
        const SizedBox(height: 2),
        Text(l, style: outfit(10, color: C.mute)),
      ],
    ),
  );
  Widget _tag(String t, {bool ok = true}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ok ? C.accent : C.line,
          ),
        ),
        const SizedBox(width: 8),
        Text(t, style: outfit(13)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'BILANCIA HOTO',
    '● COLLEGATA',
    [
      const SizedBox(height: 18),
      Center(child: label('PESO RILEVATO', ls: 1.8)),
      Center(child: _kv('110.5', 'g', size: 88)),
      const SizedBox(height: 8),
      Glass(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Pollo crudo', style: outfit(16)),
                  const SizedBox(height: 2),
                  Text(
                    'Petto · USDA FoodData Central',
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      _sec('PER 110.5 G'),
      Glass(
        child: Row(
          children: [
            _mac('133', 'kcal'),
            _mac('24.9', 'g proteine'),
            _mac('0', 'g carboidrati'),
            _mac('2.9', 'g grassi'),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('PER 100 G', style: outfit(10, color: C.mute, ls: 1.3)),
          Text(
            '120 kcal · 22.5 g · 0 g · 2.6 g',
            style: outfit(11, color: C.mute),
          ),
        ],
      ),
      _sec('RICCO DI'),
      Row(
        children: [
          Expanded(child: _tag('Proteine')),
          Expanded(child: _tag('NOVA 1')),
        ],
      ),
      _sec('POVERO DI', top: 8),
      Row(
        children: [
          Expanded(child: _tag('Carboidrati', ok: false)),
          Expanded(child: _tag('Fibre', ok: false)),
        ],
      ),
      const SizedBox(height: 10),
      Center(child: const Tag('Tara')),
    ],
    dock: false,
    bottom: const WideButton('Aggiungi alla cena', Icons.add),
  );
}

// ------------------------------------------------------------ GIORNATA FUORI TETTO
class GiornataFuoriTettoPage extends StatelessWidget {
  const GiornataFuoriTettoPage({super.key});
  Widget _why(IconData i, String t, String d) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Glass(
      child: Row(
        children: [
          _circle(
            Icon(i, size: 20, color: C.bad),
            bg: C.badBg,
            ring: _ring,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: outfit(14)),
                const SizedBox(height: 2),
                Text(d, style: outfit(11, color: C.mute)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) =>
      SubPage('CIBO · OGGI', 'NON RISPETTATA', [
        subTitle('Giornata\nfuori tetto', size: 40, top: 18),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'Lunedì 9 novembre · tetto del dietista 1.800 kcal',
            style: outfit(12, color: C.mute),
          ),
        ),
        const SizedBox(height: 14),
        _kv('+340', 'kcal', size: 64, color: C.bad),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('MANGIATE 2.140', style: outfit(11, color: C.mute, ls: 1.2)),
            Text('TETTO 1.800', style: outfit(11, color: C.mute, ls: 1.2)),
          ],
        ),
        const SizedBox(height: 6),
        const Bar(1, color: _ring),
        _sec('MOTIVI'),
        _why(
          Icons.trending_up,
          'Tetto kcal superato',
          '+340 kcal rispetto al limite',
        ),
        _why(
          Icons.warning_amber_rounded,
          'Cibi NOVA 4 · 2',
          'Biscotti al cioccolato, bibita zuccherata',
        ),
        _sec('NOVEMBRE · GIORNI NON RISPETTATI', top: 8),
        Row(
          children: [
            for (final d in ['1', '2', '3', '✕', '5', '6', '✕', '8', '✕'])
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: d == '✕' ? C.badBg : C.chip,
                    shape: BoxShape.circle,
                    border: d == '✕' ? Border.all(color: _ring) : null,
                  ),
                  child: Text(
                    d,
                    style: outfit(11, color: d == '✕' ? C.bad : C.ink),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Rispettati 6/9', style: outfit(12)),
            Text('Non rispettati 3/9', style: outfit(12, color: C.bad)),
          ],
        ),
      ], bottom: const WideButton('Vedi pasti', Icons.restaurant));
}

// ------------------------------------------------------------ CHEAT DAY
class CheatDayImpostazioniPage extends StatelessWidget {
  const CheatDayImpostazioniPage({super.key});
  Widget _how(Widget badge, String t, String d) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Glass(
      child: Row(
        children: [
          badge,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: outfit(14)),
                const SizedBox(height: 2),
                Text(d, style: outfit(11, color: C.mute)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'IMPOSTAZIONI',
    'CIBO',
    [
      subTitle('Cheat day', size: 40, top: 18),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Idealmente zero. Se ne usi, la giornata resta\nviolata, ma in arancione.',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
      ),
      _sec('CHEAT DAY A SETTIMANA'),
      _stepperRow('1'),
      _sec('MASSIMO KCAL CHEAT DAY · TETTO 1.800 + 300'),
      _stepperRow('2.100', unit: 'kcal'),
      _sec('COME APPARE'),
      _how(
        _circle(
          Text('!', style: outfit(16, color: _orange)),
          bg: _orangeBg,
          ring: _orangeRing,
        ),
        'Arancione',
        'Cheat day entro la tolleranza',
      ),
      _how(
        _circle(
          const Icon(Icons.close, size: 18, color: C.bad),
          bg: C.badBg,
          ring: _ring,
        ),
        'Rosso',
        'Oltre la tolleranza, o più cheat day del concesso',
      ),
      _how(
        _circle(
          const Icon(Icons.check, size: 18, color: _green),
          bg: const Color(0xFFE6F6EE),
        ),
        'Normale',
        'Tetto e NOVA 4 rispettati',
      ),
    ],
    dock: false,
    bottom: const WideButton('Salva', Icons.check),
  );
}

class CheatDayInCorsoPage extends StatelessWidget {
  const CheatDayInCorsoPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage('CIBO · OGGI', 'CHEAT DAY', [
    subTitle('Cheat day\nin corso', size: 40, top: 18),
    Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        'Sabato 14 novembre · tetto 1.800 kcal',
        style: outfit(12, color: C.mute),
      ),
    ),
    const SizedBox(height: 14),
    _kv('+160', 'kcal', size: 64, color: _orange),
    const SizedBox(height: 4),
    Text(
      '1.960 MANGIATE · ENTRO LA TOLLERANZA',
      style: outfit(11, color: C.mute, ls: 1.2),
    ),
    const SizedBox(height: 8),
    const Bar(.93, color: _orange),
    const SizedBox(height: 4),
    Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('0', style: outfit(11, color: C.mute)),
        Text('TETTO 1.800', style: outfit(11, color: C.mute)),
        Text('ROSSO 2.100', style: outfit(11, color: C.bad)),
      ],
    ),
    _sec('QUESTA SETTIMANA'),
    Glass(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Cheat day usati', style: outfit(14)),
                const SizedBox(height: 2),
                Text('1 su 1 concessi', style: outfit(11, color: C.mute)),
              ],
            ),
          ),
          Text('1/1', style: ndot(28, color: _orange)),
        ],
      ),
    ),
    const SizedBox(height: 10),
    Glass(
      ring: _orangeRing,
      child: Row(
        children: [
          _circle(
            Text('!', style: outfit(16, color: _orange)),
            bg: _orangeBg,
            ring: _orangeRing,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Giornata violata · arancione', style: outfit(14)),
                const SizedBox(height: 2),
                Text(
                  'Se superi i 2.100 kcal diventa rossa',
                  style: outfit(11, color: C.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
    const SizedBox(height: 10),
    Text(
      'NOVA 4 oggi: 2 · tollerati nel cheat day',
      style: outfit(12, color: C.mute),
    ),
  ], bottom: const WideButton('Vedi pasti', Icons.restaurant));
}

// ------------------------------------------------------------ PROSPETTO DIETA
class ProspettoDietaPage extends StatelessWidget {
  const ProspettoDietaPage({super.key});
  Widget _day(String l, int state) => Expanded(
    child: Column(
      children: [
        Container(
          height: 44,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: state == 2
                ? _orangeBg
                : state == 1
                ? C.badBg
                : C.chip,
            border: (state == 0 || state == -1)
                ? null
                : Border.all(color: state == 2 ? _orangeRing : _ring),
          ),
          child: state == -1
              ? null
              : state == 0
              ? const Icon(Icons.check, size: 18, color: C.accent)
              : state == 1
              ? const Icon(Icons.close, size: 16, color: C.bad)
              : Text('!', style: outfit(14, color: _orange)),
        ),
        const SizedBox(height: 6),
        Text(l, style: outfit(11, color: C.mute)),
      ],
    ),
  );
  Widget _det(Widget badge, String d, String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Glass(
      child: Row(
        children: [
          badge,
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(d, style: outfit(14)),
                const SizedBox(height: 2),
                Text(t, style: outfit(11, color: C.mute)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
  Widget _n(String v, String l, Color c) => Expanded(
    child: Column(
      children: [
        Text(v, style: ndot(32, color: c)),
        Text(l, style: outfit(11, color: C.mute)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => _inner(context),
  );

  Widget _inner(BuildContext context) {
    final week = store.weekOf(store.today);
    final allowed = 1;
    var cheats = 0;
    // 0 ok, 1 cheat day, 2 rosso, -1 niente registrato
    final states = <int>[];
    for (final d in week) {
      final ds = store.dietState(d);
      if (ds == null) {
        states.add(-1);
      } else if (ds == 1) {
        cheats++;
        states.add(cheats > allowed ? 2 : 1);
      } else {
        states.add(ds);
      }
    }
    const names = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];
    const letters = ['L', 'M', 'M', 'G', 'V', 'S', 'D'];
    final details = <Widget>[];
    for (var i = 0; i < 7; i++) {
      if (states[i] < 1) continue;
      final d = week[i];
      final over = store.kcalOn(d) - store.kcalCeiling;
      final label = '${names[i]} ${d.day}';
      if (states[i] == 1) {
        details.add(
          _det(
            _circle(
              Text('!', style: outfit(14, color: _orange)),
              bg: _orangeBg,
              ring: _orangeRing,
            ),
            label,
            'Cheat day · +$over kcal',
          ),
        );
      } else {
        details.add(
          _det(
            _circle(
              const Icon(Icons.close, size: 16, color: C.bad),
              bg: C.badBg,
              ring: _ring,
            ),
            label,
            over > 300
                ? '+$over kcal · oltre la tolleranza'
                : 'Cheat day oltre la quota concessa',
          ),
        );
      }
    }
    final ok = states.where((x) => x == 0).length;
    final cheat = states.where((x) => x == 1).length;
    final red = states.where((x) => x == 2).length;
    return SubPage(
      'PROSPETTO',
      '${week.first.day} – ${fmtShort(week.last).toUpperCase()}',
      [
        subTitle('Dieta\ndella settimana', size: 40, top: 18),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '$allowed cheat day concesso · ${cheats > allowed ? cheats - allowed : 0} superato',
            style: outfit(12, color: C.mute),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              _day(
                letters[i],
                states[i] == 1 ? 2 : (states[i] == 2 ? 1 : states[i]),
              ),
          ],
        ),
        _sec('DETTAGLIO'),
        if (details.isEmpty)
          Text(
            'Nessuna giornata fuori tetto questa settimana.',
            style: outfit(13, color: C.mute),
          ),
        ...details,
        const SizedBox(height: 6),
        Row(
          children: [
            _n('$ok', 'rispettati', C.ink),
            _n('$cheat', 'cheat day', _orange),
            _n('$red', 'rossi', C.bad),
          ],
        ),
      ],
      bottom: const WideButton('Registra', Icons.add),
      dockLabel: 'Registra',
    );
  }
}
