import 'package:flutter/material.dart';

import '../theme.dart';
import 'cibo.dart';

Widget _sec(String t, {double top = 18}) => Padding(
  padding: EdgeInsets.only(top: top, bottom: 8),
  child: label(t, ls: 1.5),
);

Widget _circle(Widget child, {Color bg = C.chip, double s = 40}) => Container(
  width: s,
  height: s,
  alignment: Alignment.center,
  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
  child: child,
);

Widget _big(String v, String unit, double size, {Color color = C.ink}) =>
    Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: v,
            style: ndot(size, color: color, ls: 3),
          ),
          if (unit.isNotEmpty)
            TextSpan(
              text: ' $unit',
              style: outfit(size / 4, color: color),
            ),
        ],
      ),
    );

Widget _stat(String l, String v) => Expanded(
  child: Column(
    children: [
      label(l, size: 11, ls: 1.3),
      const SizedBox(height: 4),
      Text(v, style: ndot(26, ls: 1)),
    ],
  ),
);

// ------------------------------------------------------------ OBIETTIVO PASSI
class ObiettivoPassiPage extends StatelessWidget {
  const ObiettivoPassiPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage(
    'OBIETTIVO PASSI',
    'MOVIMENTO',
    [
      subTitle('Quanti passi\nal giorno?', size: 40, top: 18),
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          'Lo imposti tu · puoi cambiarlo quando vuoi',
          style: outfit(12, color: C.mute),
        ),
      ),
      const SizedBox(height: 22),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _circle(Text('−', style: outfit(26, w: FontWeight.w300)), s: 56),
          const SizedBox(width: 20),
          Text('10.000', style: ndot(52, ls: 2)),
          const SizedBox(width: 20),
          _circle(Text('+', style: outfit(26, w: FontWeight.w300)), s: 56),
        ],
      ),
      const SizedBox(height: 8),
      Center(child: label('PASSI AL GIORNO · CIRCA 7.6 KM', ls: 1.4)),
      _sec('SUGGERITI', top: 22),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (i, t) in [
            '6.000',
            '8.000',
            '10.000',
            '12.000',
            '+ altro',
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
      _sec('DOVE COMPARE'),
      for (final (i, t) in [
        (Icons.directions_walk, 'Movimento · anello e settimana'),
        (Icons.sentiment_satisfied_alt, 'Benessere · riepilogo giornata'),
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Glass(
            child: Row(
              children: [
                _circle(Icon(i, size: 18, color: C.accent), s: 36),
                const SizedBox(width: 12),
                Text(t, style: outfit(13)),
              ],
            ),
          ),
        ),
    ],
    dock: false,
    bottom: const WideButton('Salva obiettivo', Icons.check),
  );
}

// ------------------------------------------------------------ CAMMINATA RILEVATA
class CamminataRilevataPage extends StatelessWidget {
  const CamminataRilevataPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage(
    'CAMMINATA · RILEVATA',
    '● GPS',
    [
      const SizedBox(height: 18),
      Center(child: label('TEMPO', ls: 1.8)),
      Center(child: Text('00:24:10', style: ndot(64, ls: 3))),
      const SizedBox(height: 6),
      Center(child: _big('2.31', 'km', 72)),
      const SizedBox(height: 6),
      Center(
        child: Text(
          'LUNEDÌ 9 NOVEMBRE · OnePlus Watch 3',
          style: outfit(11, color: C.mute, ls: 1.2),
        ),
      ),
      const SizedBox(height: 20),
      Glass(
        child: Row(
          children: [
            _stat('Passi', '3.120'),
            _stat('Ritmo', "10'28\""),
            _stat('FC', '104'),
          ],
        ),
      ),
      _sec('PASSI OGGI · OBIETTIVO 10.000'),
      const Bar(1, height: 8),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('10.962 / 10.000', style: outfit(13)),
          Text(
            'OBIETTIVO RAGGIUNTO ✓',
            style: outfit(11, color: C.accent, ls: 1.1),
          ),
        ],
      ),
      const SizedBox(height: 18),
      Glass(
        child: Row(
          children: [
            _circle(
              const Icon(Icons.watch_outlined, size: 20, color: C.accent),
              s: 42,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Registrata automaticamente', style: outfit(14)),
                  const SizedBox(height: 2),
                  Text(
                    "Dall'orologio · non si avvia né si annulla",
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
    section: Section.movimento,
    dockLabel: 'Storico',
  );
}

// ------------------------------------------------------------ RIEPILOGO CAMMINATA
class RiepilogoCamminataPage extends StatelessWidget {
  const RiepilogoCamminataPage({super.key});
  @override
  Widget build(BuildContext context) => SubPage(
    'RIEPILOGO',
    'CAMMINATA',
    [
      const SizedBox(height: 18),
      Center(child: _big('3.84', 'km', 80)),
      const SizedBox(height: 4),
      Center(
        child: Text(
          'LUNEDÌ 9 NOVEMBRE · 17:42 · OnePlus Watch 3',
          style: outfit(11, color: C.mute, ls: 1.1),
        ),
      ),
      const SizedBox(height: 18),
      Glass(
        child: Row(
          children: [
            _stat('Durata', '38:20'),
            _stat('Passi', '5.140'),
            _stat('FC media', '108'),
            _stat('Kcal', '196'),
          ],
        ),
      ),
      _sec('RITMO PER KM'),
      Glass(
        child: Column(
          children: [
            for (final (i, f, t) in [
              (1, .8, "10'02\""),
              (2, .86, "9'48\""),
              (3, .74, "10'20\""),
              (4, .5, "10'34\""),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 18,
                      child: Text('$i', style: outfit(12, color: C.mute)),
                    ),
                    Expanded(child: Bar(f, height: 8)),
                    const SizedBox(width: 10),
                    Text(t, style: outfit(12)),
                  ],
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      Glass(
        child: Row(
          children: [
            _circle(const Icon(Icons.check, size: 18, color: C.accent), s: 38),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Obiettivo passi raggiunto', style: outfit(14)),
                  const SizedBox(height: 2),
                  Text(
                    '10.962 / 10.000 oggi',
                    style: outfit(11, color: C.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
    section: Section.movimento,
    dockLabel: 'Fatto',
    bottom: null,
  );
}

// ------------------------------------------------------------ FONTE PASSI
class FontePassiPage extends StatelessWidget {
  const FontePassiPage({super.key});
  Widget _src(String t, String d, bool on, {String? badge}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Glass(
      ring: on ? C.accent : null,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(t, style: outfit(15)),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      Tag(badge),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(d, style: outfit(11, color: C.mute, h: 1.3)),
              ],
            ),
          ),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? C.accent : null,
              border: on ? null : Border.all(color: C.line, width: 1.5),
            ),
            child: on
                ? const Icon(Icons.check, size: 14, color: Colors.white)
                : null,
          ),
        ],
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'IMPOSTAZIONI',
    'MOVIMENTO',
    [
      subTitle('Da dove arrivano\ni tuoi passi?', size: 36, top: 18),
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 16),
        child: Text(
          'I passi si registrano sempre, da soli. Scegli solo la fonte.',
          style: outfit(12, color: C.mute, h: 1.4),
        ),
      ),
      _src(
        'Google Health',
        'Health Connect sul telefono · include altre app',
        false,
      ),
      _src(
        'OnePlus Watch 3',
        'Direttamente dall\'orologio · più preciso al polso',
        true,
        badge: 'consigliato',
      ),
      _src(
        'Automatico',
        'Orologio se connesso, altrimenti Google Health',
        false,
      ),
      _sec('EVITA I DOPPI CONTEGGI'),
      for (final t in [
        'Usa una sola fonte alla volta',
        'Quella non scelta viene ignorata',
      ])
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            children: [
              const Icon(Icons.check, size: 16, color: C.accent),
              const SizedBox(width: 10),
              Text(t, style: outfit(13)),
            ],
          ),
        ),
      const SizedBox(height: 10),
      Text(
        'La camminata non si avvia né si annulla: viene rilevata e registrata in automatico.',
        style: outfit(12, color: C.mute, h: 1.4),
      ),
    ],
    dock: false,
    bottom: const WideButton('Salva', Icons.check),
  );
}
