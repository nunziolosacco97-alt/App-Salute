import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/store.dart';
import '../platform/backup_file.dart';
import '../platform/reminders.dart';
import '../theme.dart';
import 'cibo.dart';

const _badRing = Color(0xFFE2655C);

Widget _sec(String t, {double top = 18}) => Padding(
  padding: EdgeInsets.only(top: top, bottom: 8),
  child: label(t, ls: 1.5),
);

Widget _note(String t, {double top = 8}) => Padding(
  padding: EdgeInsets.only(top: top),
  child: Text(t, style: outfit(12, color: C.mute, h: 1.4)),
);

Widget _circle(
  IconData i, {
  Color bg = C.chip,
  Color fg = C.accent,
  double s = 40,
}) => Container(
  width: s,
  height: s,
  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
  child: Icon(i, size: s / 2, color: fg),
);

class _Switch extends StatelessWidget {
  final bool on;
  const _Switch(this.on);
  @override
  Widget build(BuildContext context) => Container(
    width: 46,
    height: 28,
    decoration: BoxDecoration(
      color: on ? C.accent : const Color(0xFFC9CCE0),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Align(
      alignment: on ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.all(3),
        width: 22,
        height: 22,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    ),
  );
}

Widget _row(
  IconData i,
  String t,
  String d, {
  Widget? trailing,
  bool chevron = false,
  VoidCallback? onTap,
  Color? color,
}) => Padding(
  padding: const EdgeInsets.only(top: 10),
  child: GestureDetector(
    onTap: onTap,
    child: Glass(
      child: Row(
        children: [
          _circle(i),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: outfit(14, color: color ?? C.ink)),
                const SizedBox(height: 2),
                Text(d, style: outfit(11, color: C.mute)),
              ],
            ),
          ),
          if (trailing != null) trailing,
          if (chevron) const Icon(Icons.chevron_right, size: 18, color: C.mute),
        ],
      ),
    ),
  ),
);

Widget _timeChip(String t) => Container(
  margin: const EdgeInsets.only(right: 10),
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  decoration: BoxDecoration(
    color: C.chip,
    borderRadius: BorderRadius.circular(12),
  ),
  child: Text(t, style: outfit(12)),
);

Widget _stepper(String lbl, String value, String unit) => Padding(
  padding: const EdgeInsets.only(top: 10),
  child: Glass(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label(lbl, size: 11, ls: 1.3),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: value, style: ndot(40, ls: 1.6)),
                    TextSpan(text: '  $unit', style: outfit(15)),
                  ],
                ),
              ),
            ],
          ),
        ),
        for (final s in ['−', '+']) ...[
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
      ],
    ),
  ),
);

Widget _method(IconData i, String t, String d) => Expanded(
  child: Container(
    margin: const EdgeInsets.symmetric(horizontal: 4),
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .55),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: C.line),
    ),
    child: Column(
      children: [
        Icon(i, size: 20, color: C.accent),
        const SizedBox(height: 6),
        Text(t, style: outfit(12)),
        const SizedBox(height: 2),
        Text(
          d,
          textAlign: TextAlign.center,
          style: outfit(10, color: C.mute, h: 1.3),
        ),
      ],
    ),
  ),
);

// ------------------------------------------------------------ PRIMO AVVIO
class PrimoAvvioPage extends StatelessWidget {
  final int step; // 1..3
  const PrimoAvvioPage({super.key, this.step = 1});

  void _next(BuildContext c) {
    if (step < 3) {
      Navigator.push(
        c,
        MaterialPageRoute(builder: (_) => PrimoAvvioPage(step: step + 1)),
      );
    } else {
      Navigator.of(c).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final kids = switch (step) {
      1 => <Widget>[
        subTitle('Iniziamo\nda te', size: 44, top: 24),
        _note(
          'Dati del tuo dietista e del tuo peso. Li potrai cambiare dal Peso e dal Cibo.',
        ),
        _stepper('TETTO KCAL AL GIORNO', '1.800', 'kcal'),
        _stepper('PESO ATTUALE', '72.4', 'kg'),
        _stepper('PESO IDEALE', '70.0', 'kg'),
        _note('Il tetto è quello fissato dal dietista.', top: 14),
      ],
      2 => <Widget>[
        subTitle('Collega i tuoi\ndispositivi', size: 40, top: 24),
        _note(
          'Puoi aggiungerne quanti vuoi, anche più avanti da Impostazioni.',
        ),
        _sec('COLLEGATI', top: 16),
        _row(
          Icons.watch_outlined,
          'OnePlus Watch 3',
          'Passi, corsa, frequenza cardiaca',
          trailing: const Tag('Collegato'),
        ),
        _row(
          Icons.monitor_weight_outlined,
          'Xiaomi Mi Scale 2',
          'Peso · tramite Health Connect',
          trailing: const Tag('Collegato'),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFAAB1E8), width: 1.5),
            ),
            child: Row(
              children: [
                _circle(Icons.add, bg: C.dark, fg: Colors.white, s: 42),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Aggiungi dispositivo', style: outfit(14)),
                    const SizedBox(height: 2),
                    Text(
                      'Orologio, bilancia, fascia, altro',
                      style: outfit(11, color: C.mute),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        _sec('COME SI COLLEGA'),
        Row(
          children: [
            _method(
              Icons.favorite_border,
              'Health Connect',
              'App salute del telefono',
            ),
            _method(Icons.bluetooth, 'Bluetooth', 'Ricerca vicino a te'),
            _method(Icons.person_outline, 'Account', 'Del produttore'),
          ],
        ),
        _note(
          'Se un dispositivo non si collega da solo, puoi inserire i suoi dati a mano.',
          top: 14,
        ),
      ],
      _ => <Widget>[
        subTitle('Permessi', size: 44, top: 24),
        _note(
          'Servono solo per far funzionare le sezioni. Nessun dato lascia il tuo telefono.',
        ),
        _row(
          Icons.directions_walk,
          'Salute e movimento',
          'Passi, frequenza, peso',
          trailing: const _Switch(true),
        ),
        _row(
          Icons.place_outlined,
          'Posizione',
          'GPS durante la corsa',
          trailing: const _Switch(true),
        ),
        _row(
          Icons.notifications_none,
          'Notifiche',
          'Promemoria cibo e movimento',
          trailing: const _Switch(true),
        ),
        _row(
          Icons.photo_camera_outlined,
          'Fotocamera',
          'Foto della cena, scanner',
          trailing: const _Switch(true),
        ),
        _row(
          Icons.mic_none,
          'Microfono',
          'Clip vocale nel Benessere',
          trailing: const _Switch(false),
        ),
      ],
    };
    return SubPage(
      'PRIMO AVVIO',
      '$step / 3',
      kids,
      dock: false,
      bottom: WideButton(
        step == 3 ? 'Fine' : 'Avanti',
        step == 3 ? Icons.check : Icons.arrow_forward,
        onTap: () => _next(context),
      ),
    );
  }
}

// ------------------------------------------------------------ PROMEMORIA
class PromemoriaPage extends StatefulWidget {
  const PromemoriaPage({super.key});
  @override
  State<PromemoriaPage> createState() => _PromemoriaPageState();
}

class _PromemoriaPageState extends State<PromemoriaPage> {
  static const _icons = {
    1: Icons.restaurant,
    2: Icons.directions_walk,
    3: Icons.sentiment_satisfied_alt,
  };
  static const _sub = {
    1: "Se a quell'ora non hai inserito niente",
    2: "Meno di 5.000 passi a quell'ora",
    3: 'Umore e note della sera',
  };

  Widget _live(Reminder r) => _row(
    _icons[r.id]!,
    r.title,
    _sub[r.id]!,
    trailing: Row(
      children: [
        GestureDetector(
          onTap: () async {
            final t = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: r.hour, minute: r.minute),
            );
            if (t != null) {
              setState(() {
                r.hour = t.hour;
                r.minute = t.minute;
              });
            }
          },
          child: _timeChip(r.time),
        ),
        GestureDetector(
          onTap: () => setState(() => r.on = !r.on),
          child: _Switch(r.on),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => SubPage(
    'IMPOSTAZIONI',
    'NOTIFICHE',
    [
      subTitle('Promemoria', size: 44, top: 24),
      _note(
        'Solo quando serve: se per oggi hai già registrato, l\'avviso di oggi salta. '
        'Gli avvisi si aggiornano ogni volta che apri l\'app.',
      ),
      for (final r in reminders.items) _live(r),
      _sec('NON DISTURBARE'),
      Glass(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Silenzioso dalle', style: outfit(14)),
            Text('23:00 – 07:00', style: outfit(14)),
          ],
        ),
      ),
    ],
    dock: false,
    bottom: WideButton(
      'Salva',
      Icons.check,
      onTap: () async {
        await reminders.save();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              reminders.supported
                  ? 'Promemoria salvati'
                  : 'Salvati (le notifiche funzionano solo sul telefono)',
            ),
          ),
        );
      },
    ),
  );
}

// ------------------------------------------------------------ IMPOSTAZIONI
class ImpostazioniPage extends StatelessWidget {
  const ImpostazioniPage({super.key});
  Widget _seg(List<String> items, int active) => Container(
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

  @override
  Widget build(BuildContext context) => SubPage(
    'IMPOSTAZIONI',
    'BENESSERE',
    [
      subTitle('Impostazioni', size: 40, top: 18),
      _sec('UNITÀ'),
      Text('Distanza', style: outfit(12)),
      _seg(['Chilometri', 'Miglia'], 0),
      const SizedBox(height: 10),
      Text('Peso', style: outfit(12)),
      _seg(['Kg', 'Lb'], 0),
      _sec('TEMA'),
      _seg(['Chiaro', 'Scuro'], 0),
      _note(
        'I colori cambiano in automatico ogni giorno, in base ai preset della settimana.',
      ),
      _sec('COLLEGAMENTI'),
      _row(
        Icons.watch_outlined,
        'Dispositivi',
        'OnePlus Watch 3 · Xiaomi Mi Scale 2',
        chevron: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PrimoAvvioPage(step: 2)),
        ),
      ),
      _row(Icons.adjust, 'Obiettivi', 'Gestisci da qui', chevron: true),
      _row(
        Icons.notifications_none,
        'Notifiche',
        'Orari e promemoria',
        chevron: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PromemoriaPage()),
        ),
      ),
      _row(
        Icons.file_download_outlined,
        'Dati e backup',
        'Esporta, salva, ripristina',
        chevron: true,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DatiPage()),
        ),
      ),
    ],
    section: Section.benessere,
    dockLabel: 'Benessere',
  );
}

// ------------------------------------------------------------ DATI E BACKUP
class DatiPage extends StatefulWidget {
  const DatiPage({super.key});
  @override
  State<DatiPage> createState() => _DatiPageState();
}

class _DatiPageState extends State<DatiPage> {
  String format = 'CSV';
  void _say(BuildContext c, String t) =>
      ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));
  DateTime? last;

  @override
  void initState() {
    super.initState();
    lastBackup().then((d) {
      if (mounted) setState(() => last = d);
    });
  }

  Future<void> _export(BuildContext c) async {
    if (format == 'PDF') {
      return _say(c, 'PDF non ancora disponibile: usa CSV o JSON');
    }
    try {
      final ok = await exportToFile(format == 'CSV');
      if (c.mounted && ok) _say(c, '$format esportato');
    } catch (_) {
      await Clipboard.setData(
        ClipboardData(
          text: format == 'CSV' ? store.exportCsv() : store.exportJson(),
        ),
      );
      if (c.mounted) _say(c, '$format copiato negli appunti');
    }
  }

  Future<void> _backup(BuildContext c) async {
    try {
      final ok = await backupToFile();
      if (ok) {
        final d = await lastBackup();
        if (mounted) setState(() => last = d);
        if (c.mounted) _say(c, 'Backup salvato');
      }
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: store.exportJson()));
      if (c.mounted) {
        _say(
          c,
          'Backup copiato negli appunti: incollalo in un file o in una nota',
        );
      }
    }
  }

  Future<void> _restore(BuildContext c) async {
    String? t;
    try {
      t = await pickBackupText();
    } catch (_) {
      t = (await Clipboard.getData('text/plain'))?.text;
    }
    if (t == null) return;
    try {
      store.importJson(t);
      if (c.mounted) _say(c, 'Dati ripristinati');
    } catch (_) {
      if (c.mounted) _say(c, 'Quel file non è un backup valido');
    }
  }

  void _confirmDelete(BuildContext context) => showDialog(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Eliminare tutti i dati?'),
      content: const Text(
        'Pasti, peso e umore verranno cancellati. Non si può annullare.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Annulla'),
        ),
        TextButton(
          onPressed: () {
            store.clearAll();
            Navigator.pop(c);
          },
          child: const Text('Elimina', style: TextStyle(color: C.bad)),
        ),
      ],
    ),
  );
  Widget _btn(String t, VoidCallback f) => GestureDetector(
    onTap: f,
    child: Container(
      height: 46,
      margin: const EdgeInsets.only(top: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: C.chip,
        borderRadius: BorderRadius.circular(23),
      ),
      child: Text(t, style: outfit(14)),
    ),
  );
  Widget _kv(String k, String v, {double top = 0}) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: outfit(13, color: C.mute)),
        Text(v, style: outfit(13)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'IMPOSTAZIONI',
    'DATI',
    [
      subTitle('Dati e\nbackup', size: 40, top: 18),
      _sec('ESPORTA'),
      _row(
        Icons.file_download_outlined,
        'Esporta tutto',
        'Cibo, peso, passi, corse e umore · come file',
        chevron: true,
        onTap: () => _export(context),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Wrap(
          spacing: 8,
          children: [
            for (final t in ['CSV', 'PDF', 'JSON'])
              GestureDetector(
                onTap: () => setState(() => format = t),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: t == format ? C.dark : C.chip,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Text(
                    t,
                    style: outfit(
                      13,
                      color: t == format ? Colors.white : C.ink,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      _sec('BACKUP'),
      Glass(
        child: Column(
          children: [
            _kv('Destinazione', 'File: Drive, e-mail, ...'),
            _kv('Ultimo backup', last == null ? 'Mai' : fmtWhen(last!), top: 8),
            _kv(
              'Dimensione',
              '${(store.exportJson().length / 1024).toStringAsFixed(1)} KB',
              top: 8,
            ),
          ],
        ),
      ),
      _btn('Esegui backup ora', () => _backup(context)),
      _btn('Ripristina da backup', () => _restore(context)),
      _sec('ZONA DI PERICOLO'),
      GestureDetector(
        onTap: () => _confirmDelete(context),
        child: Glass(
          child: Row(
            children: [
              _circle(Icons.delete_outline, bg: C.badBg, fg: C.bad),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Elimina tutti i dati',
                      style: outfit(14, color: C.bad),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Chiede conferma. Non si può annullare',
                      style: outfit(11, color: C.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
    section: Section.benessere,
    dockLabel: 'Benessere',
  );
}

// ------------------------------------------------------------ STATI DI ERRORE
class _ErrorPage extends StatelessWidget {
  final String title, right, headline, text;
  final Color rightColor;
  final IconData icon;
  final List<Widget> middle;
  final Widget bottom;
  const _ErrorPage(
    this.title,
    this.right,
    this.rightColor,
    this.icon,
    this.headline,
    this.text,
    this.middle,
    this.bottom,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: PhonePage(
      title: title,
      right: right,
      action: bottom,
      body: LayoutBuilder(
        builder: (_, c) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: c.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _circle(icon, s: 96),
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    headline,
                    textAlign: TextAlign.center,
                    style: outfit(36, w: FontWeight.w300, ls: -.4, h: 1.1),
                  ),
                ),
                _note(text),
                ...middle,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Wide extends StatelessWidget {
  final String primary, secondary;
  final IconData? icon;
  const _Wide(this.primary, this.secondary, this.icon);
  @override
  Widget build(BuildContext context) => Column(
    children: [
      WideButton(primary, icon ?? Icons.arrow_forward),
      Container(
        height: 46,
        margin: const EdgeInsets.only(top: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: C.chip,
          borderRadius: BorderRadius.circular(23),
        ),
        child: Center(child: Text(secondary, style: outfit(14))),
      ),
    ],
  );
}

class OrologioNonCollegatoPage extends StatelessWidget {
  const OrologioNonCollegatoPage({super.key});
  @override
  Widget build(BuildContext context) => _ErrorPage(
    'OROLOGIO',
    'NON COLLEGATO',
    C.bad,
    Icons.watch_outlined,
    'Orologio\nnon trovato',
    "Ultima sincronizzazione ieri alle 22:41. Corsa, cibo e passi dell'orologio non arrivano sul telefono finché non si ricollega.",
    [
      _sec('PROVA COSÌ'),
      Glass(
        child: Text(
          '1 · Bluetooth acceso sul telefono\n2 · Orologio vicino e sbloccato\n3 · App Wear OS aperta',
          style: outfit(13, h: 2),
        ),
      ),
    ],
    const _Wide('Riprova', 'Prendi i passi da Google Health', null),
  );
}

class PermessiMancantiPage extends StatelessWidget {
  const PermessiMancantiPage({super.key});
  Widget _perm(String t, String d, bool ok) => Container(
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.fromLTRB(24, 10, 12, 10),
    decoration: BoxDecoration(
      color: C.glass,
      borderRadius: BorderRadius.circular(40),
      border: Border.all(color: C.line),
    ),
    child: Row(
      children: [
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
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: ok ? C.chip : C.badBg,
            shape: BoxShape.circle,
            border: ok ? null : Border.all(color: _badRing),
          ),
          child: Icon(
            ok ? Icons.check : Icons.close,
            size: 16,
            color: ok ? C.accent : C.bad,
          ),
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => SubPage(
    'PERMESSI',
    'MANCANTI',
    [
      subTitle('Serve ancora\nun permesso', top: 20),
      _note(
        'Senza questi permessi alcune funzioni restano spente. Puoi sempre inserire i dati a mano.',
      ),
      _sec('HEALTH CONNECT'),
      _perm('Passi', 'Contapassi automatico', true),
      _perm('Posizione', 'Percorso e ritmo della corsa', false),
      _perm('Frequenza cardiaca', 'Zone e media della corsa', false),
      _perm('Peso', 'Pesate dalla bilancia', true),
      _sec('FOTOCAMERA'),
      _perm('Fotocamera', 'Scanner e foto del piatto', false),
    ],
    dock: false,
    bottom: const _Wide('Apri impostazioni', 'Più tardi', null),
  );
}

class OfflinePage extends StatelessWidget {
  const OfflinePage({super.key});
  Widget _ok(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        _circle(Icons.check, s: 24),
        const SizedBox(width: 10),
        Text(t, style: outfit(13)),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) => _ErrorPage(
    'CIBO',
    'OFFLINE',
    C.mute,
    Icons.wifi_off,
    'Sei offline',
    'Scanner e analisi del piatto hanno bisogno di internet. Tutto il resto funziona e si sincronizza appena torni online.',
    [
      _sec('FUNZIONA ANCHE OFFLINE'),
      Glass(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _ok('Alimenti recenti e preferiti'),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: _ok('Corsa, passi e peso'),
            ),
            Align(alignment: Alignment.centerLeft, child: _ok('Umore e note')),
          ],
        ),
      ),
      const SizedBox(height: 8),
      Glass(
        child: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: C.line),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Scanner codice a barre\ne analisi del piatto',
              style: outfit(13, color: C.mute),
            ),
          ],
        ),
      ),
    ],
    const _Wide('Registra a mano', 'Riprova', Icons.add),
  );
}
