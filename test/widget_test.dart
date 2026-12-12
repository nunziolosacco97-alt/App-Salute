import 'package:app_salute/main.dart';
import 'package:app_salute/screens/benessere.dart';
import 'package:app_salute/screens/camminata.dart';
import 'package:app_salute/screens/cibo.dart';
import 'package:app_salute/screens/corsa.dart';
import 'package:app_salute/screens/corsa_plus.dart';
import 'package:app_salute/data/records.dart';
import 'package:app_salute/screens/esercizi.dart';
import 'package:app_salute/screens/home.dart';
import 'package:app_salute/screens/quick_add.dart';
import 'package:app_salute/theme.dart';
import 'package:app_salute/screens/sistema.dart';
import 'package:app_salute/screens/peso.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_salute/data/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Nei test il font di riserva (Ahem) è molto più largo di quello reale:
  // gli overflow di layout che ne derivano non sono errori dell'app.
  void ignoreOverflow() {
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (d.exceptionAsString().contains('overflowed')) return;
      prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
  }

  testWidgets('la home mostra Sport con la corsa', (t) async {
    ignoreOverflow();
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const AppSalute());
    await t.pump();
    expect(find.text('Corsa'), findsOneWidget);
    expect(find.text('Avvia corsa'), findsOneWidget);
  });

  test('lo store salva e ricarica pesi, pasti e umore', () async {
    SharedPreferences.setMockInitialValues({});
    store.clearAll();
    store.addWeight(80.4);
    store.addMeal(
      MealEntry(
        DateTime.now(),
        'Pranzo',
        'Pasta',
        600,
        carbs: 90,
        protein: 20,
        fat: 10,
      ),
    );
    store.setMood(MoodEntry(DateTime.now(), 3, ['Grato']));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(store.weightNow, 80.4);
    expect(store.kcalOn(DateTime.now(), 'Pranzo'), 600);
    expect(fmtInt(1800), '1.800');

    store.clearAll();
    expect(store.weights, isEmpty);
    await store.load(); // rilegge dal salvataggio: ora vuoto
    expect(store.meals, isEmpty);
  });

  test('esporta e ripristina un backup JSON', () {
    store.clearAll();
    store.addWeight(81.2);
    store.addMeal(MealEntry(DateTime.now(), 'Cena', 'Pizza', 900, nova: 4));
    final json = store.exportJson();
    expect(store.exportCsv(), contains('Cena: Pizza'));
    store.clearAll();
    expect(store.meals, isEmpty);
    store.importJson(json, save: false);
    expect(store.weightNow, 81.2);
    expect(store.hasNova4(DateTime.now()), true);
  });

  test('stato della dieta per giorno', () {
    store.clearAll();
    final d = DateTime.now();
    expect(store.dietState(d), isNull);
    store.addMeal(MealEntry(d, 'Pranzo', 'x', 1700));
    expect(store.dietState(d), 0);
    store.addMeal(MealEntry(d, 'Cena', 'y', 300));
    expect(store.dietState(d), 1);
    store.addMeal(MealEntry(d, 'Cena', 'z', 500));
    expect(store.dietState(d), 2);
  });

  test('obiettivi: manuale, automatico e backup', () {
    store.clearAll();
    final d = DateTime.now();
    final manual = Goal('a', 'Leggere', '', 'Altro', 6, 3, false);
    final steps = Goal('b', 'Passi', '', 'Movimento', 3, 7, true);
    store.saveGoal(manual);
    store.saveGoal(steps);
    expect(store.goalDoneOn(manual, d), false);
    store.toggleGoalDay(manual, d);
    expect(store.goalDoneOn(manual, d), true);
    expect(store.goalStreak(manual), 1);
    expect(store.goalDoneOn(steps, d), false);
    store.steps[dayKey(d)] = 12000;
    expect(store.goalDoneOn(steps, d), true);
    final json = store.exportJson();
    store.clearAll();
    expect(store.goals, isEmpty);
    store.importJson(json, save: false);
    expect(store.goals.length, 2);
    expect(store.goalWeekDone(store.goals.first, d), 1);
    store.deleteGoal(store.goals.first);
    expect(store.goals.length, 1);
  });

  test('umore medio e sentimenti più frequenti', () {
    store.clearAll();
    final d = DateTime.now();
    store.setMood(MoodEntry(d, 4, ['Grato', 'Calmo']));
    store.setMood(MoodEntry(d.subtract(const Duration(days: 1)), 2, ['Grato']));
    expect(store.avgMood([d, d.subtract(const Duration(days: 1))]), 3);
    expect(
      store.topFeelings([d, d.subtract(const Duration(days: 1))]).first.key,
      'Grato',
    );
  });

  for (final full in [false, true])
    for (final (name, page) in <(String, Widget)>[
      ('Prospetto', const ProspettoPage()),
      ('Calendario', const CalendarioPage()),
      ('Riepilogo settimana', const RiepilogoSettimanaPage()),
      ('Riepilogo mese', const RiepilogoMesePage()),
      ('Storico corse', const StoricoPage()),
      ('Movimento', const MovimentoPage()),
      ('Camminata rilevata', const CamminataRilevataPage()),
      ('Riepilogo camminata', const RiepilogoCamminataPage()),
      ('Dati e backup', const DatiPage()),
      ('Promemoria', const PromemoriaPage()),
      ('Cerca alimento', const CercaAlimentoPage()),
      ('Cerca recenti', const CercaAlimentoPage(recenti: true)),
      ('Benessere oggi', const BenesserePage()),
      ('IMC', const ImcPage()),
      ('Andamento peso', const AndamentoPesoPage()),
      ('Riepilogo corsa', const RiepilogoPage()),
      ('Record', const RecordPage()),
      ('Zone', const ZonePage()),
      ('Nuova zona', const NuovaZonaPage()),
      ('Gare', const GarePage()),
      ('Nuova gara', const NuovaGaraPage()),
      ('Riepilogo andamento', const RiepilogoCorsaPage()),
      ('Obiettivi', const ObiettiviPage()),
      ('Nuovo obiettivo', const NuovoObiettivoPage()),
      ('Dettaglio obiettivo', const ObiettivoDettaglioPage(goalId: 'g2')),
    ]) {
      testWidgets('$name si disegna ${full ? 'con dati' : 'vuota'}', (t) async {
        ignoreOverflow();
        store.clearAll();
        if (full) seedFixture();
        t.view.physicalSize = const Size(390, 1000);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.reset);
        if (name == 'Dettaglio obiettivo') {
          store.saveGoal(Goal('g2', 'Dieta', '', 'Cibo', 1, 5, true));
        }
        await t.pumpWidget(MaterialApp(home: page));
        await t.pump();
        expect(noException(t), true);
      });
    }

  test('record: finestra migliore, zone, gare e riepiloghi', () {
    // 3 m/s costanti: 1 km in 333 s; ultimi 2 km più veloci (4 m/s).
    final tr = [
      for (var s = 0; s <= 1000; s += 10)
        TrackPoint(45 + s * 3 / 111320, 7, s * 3.0, s),
    ];
    final last = tr.last;
    for (var k = 1; k <= 500; k++) {
      tr.add(TrackPoint(last.lat, 7, last.meters + k * 4.0, last.sec + k));
    }
    final best = bestWindow(tr, 1000)!;
    expect(best, closeTo(250, 3));
    expect(bestWindow(tr, 10000), isNull);

    store.clearAll();
    final run = RunEntry(
      DateTime.now(),
      tr.last.meters / 1000,
      tr.last.sec,
      null,
      'GPS telefono',
      track: tr,
    );
    store.addRun(run);
    store.saveZone(Zone('z1', 'Piazza', 45.0, 7.0, 200));
    store.saveZone(Zone('z2', 'Lontano', 46.0, 8.0, 200));
    final z1 = store.zones.first, z2 = store.zones.last;
    expect(topEfforts(store.runs, 1000, zone: z1).length, 1);
    expect(topEfforts(store.runs, 1000, zone: z2), isEmpty);
    expect(runsInZone(store.runs, z1), 1);

    // senza tracciato: conta solo se lunga quanto la distanza
    store.addRun(
      RunEntry(
        DateTime.now().subtract(const Duration(days: 2)),
        5.02,
        1500,
        null,
        'x',
      ),
    );
    expect(topEfforts(store.runs, 5000).length, 2);
    expect(topEfforts(store.runs, 10000), isEmpty);

    // gare
    final soon = DateTime.now().add(const Duration(days: 5));
    store.saveRace(Race('g1', 'Mezza', soon, 21.1));
    expect(store.nextRace?.id, 'g1');
    store.saveRace(store.races.first.withResult(7000, 40, 500));
    expect(store.races.first.hasResult, true);

    // salvataggio e reimport (tracciato incluso)
    final json = store.exportJson();
    store.clearAll();
    store.importJson(json, save: false);
    expect(store.zones.length, 2);
    expect(store.races.length, 1);
    expect(
      store.runs.firstWhere((r) => r.track != null).track!.length,
      tr.length,
    );

    // riepilogo
    final sm = summarize(store.runs);
    expect(sm.runs, 2);
    expect(sm.km, closeTo(run.km + 5.02, .01));
    expect(parseTime('1:45:00'), 6300);
    expect(parseTime('45'), 2700);
    expect(parseTime('x'), isNull);
  });

  test('le corse si salvano, si reimportano e non si duplicano', () {
    store.clearAll();
    final r = RunEntry(DateTime(2026, 11, 9, 7, 30), 6.02, 1934, 158, 'x');
    expect(store.addRun(r), true);
    expect(store.addRun(r), false);
    final json = store.exportJson();
    store.clearAll();
    store.importJson(json, save: false);
    expect(store.runs.length, 1);
    expect(store.runs.first.avgHr, 158);
    expect(fmtPace(store.runs.first.paceMinKm), "5'21\"");
  });

  test('le camminate si salvano, si reimportano e non si duplicano', () {
    store.clearAll();
    final w = WalkEntry(
      DateTime(2026, 11, 9, 17, 42),
      3.84,
      2300,
      steps: 5140,
      avgHr: 108,
      kcal: 196,
    );
    expect(store.addWalk(w), true);
    expect(store.addWalk(w), false);
    final json = store.exportJson();
    store.clearAll();
    store.importJson(json, save: false);
    expect(store.walks.length, 1);
    expect(store.walks.first.steps, 5140);
  });

  testWidgets('il cambio scheda anima e arriva alla sezione scelta', (t) async {
    ignoreOverflow();
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    currentSection.value = Section.sport;
    await t.pumpWidget(const AppSalute());
    await t.pump();
    expect(find.byType(SportPage), findsOneWidget);
    await t.tap(find.byIcon(Icons.restaurant).first);
    await t.pump(const Duration(milliseconds: 120));
    // a metà transizione le due sezioni sono insieme sullo schermo
    expect(find.byType(CiboPage), findsOneWidget);
    expect(find.byType(SportPage), findsOneWidget);
    await t.pumpAndSettle();
    expect(find.byType(SportPage), findsNothing);
    expect(find.byType(CiboPage), findsOneWidget);
    currentSection.value = Section.sport;
  });

  testWidgets('Aggiungi cibo: personalizzato calcola in base ai grammi', (
    t,
  ) async {
    ignoreOverflow();
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    store.clearAll();
    late BuildContext ctx;
    await t.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (c) {
            ctx = c;
            return const Scaffold();
          },
        ),
      ),
    );
    showQuickAdd(ctx, 'Pranzo');
    await t.pumpAndSettle();
    expect(find.text('Cerca nel database'), findsOneWidget);
    expect(find.text('Scansiona il codice'), findsOneWidget);
    await t.tap(find.text('Personalizzato'));
    await t.pumpAndSettle();
    await t.enterText(find.widgetWithText(TextField, 'Alimento'), 'Pasta');
    await t.enterText(find.widgetWithText(TextField, 'Grammi mangiati'), '200');
    await t.enterText(find.widgetWithText(TextField, 'Kcal per 100 g'), '350');
    await t.enterText(find.widgetWithText(TextField, 'Carboidrati'), '70');
    await t.enterText(find.widgetWithText(TextField, 'Proteine'), '12');
    await t.enterText(find.widgetWithText(TextField, 'Grassi'), '1.5');
    await t.pump();
    expect(find.textContaining('700 kcal'), findsOneWidget);
    await t.tap(find.text('Aggiungi'));
    await t.pumpAndSettle();
    expect(store.meals.length, 1);
    final m = store.meals.first;
    expect(m.kcal, 700);
    expect(m.carbs, 140);
    expect(m.protein, 24);
    expect(m.fat, 3);
  });

  test('gli esercizi salvano sessioni, record e modifiche', () {
    store.clearAll();
    final plank = store.exerciseById('plank')!;
    expect(store.recordFor('plank'), 0);
    store.addSession(
      ExerciseSession(DateTime.now(), 'plank', 'Plank', true, [
        90,
        90,
        105,
      ], 400),
    );
    expect(store.recordFor('plank'), 105);
    expect(store.exerciseSecondsOn(DateTime.now()), 285);
    store.saveExercise(
      ExerciseDef('x1', 'Laterale', timed: true, target: 45, sets: 2, rest: 20),
    );
    final json = store.exportJson();
    store.clearAll();
    store.deleteExercise('x1');
    store.importJson(json);
    expect(store.sessions.length, 1);
    expect(store.exerciseById('x1')?.name, 'Laterale');
    expect(plank.planLabel, '3 × 1:30');
  });

  testWidgets('esercizi: elenco, serie a ripetizioni e riepilogo', (t) async {
    ignoreOverflow();
    store.clearAll();
    t.view.physicalSize = const Size(390, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: EserciziPage()));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.text('Plank'), findsOneWidget);
    expect(find.text('Addominali'), findsOneWidget);
    await t.tap(find.text('Addominali'));
    await t.pumpAndSettle();
    await t.tap(find.text('Inizia'));
    await t.pump(const Duration(seconds: 4)); // conto alla rovescia
    expect(find.text('Serie finita'), findsOneWidget);
    // tocca il cerchio tre volte e chiudi la serie
    for (var i = 0; i < 3; i++) {
      await t.tap(find.byType(DotRing));
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.text('3'), findsWidgets);
    await t.tap(find.text('Serie finita'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('RIPOSO'), findsWidgets);
    await t.tap(find.text('Termina'));
    await t.pump(const Duration(milliseconds: 400));
    await t.tap(find.text('Termina').last);
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(find.text('RIEPILOGO'), findsOneWidget);
    await t.tap(find.text('Salva'));
    await t.pump(const Duration(milliseconds: 800));
    expect(store.sessions.length, 1);
    expect(store.sessions.first.sets, [3]);
  });

  testWidgets('esercizi: nuovo esercizio e progressi si disegnano', (t) async {
    ignoreOverflow();
    t.view.physicalSize = const Size(390, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: NuovoEsercizioPage()));
    await t.pump(const Duration(milliseconds: 600));
    await t.enterText(find.byType(TextField), 'Plank laterale');
    await t.tap(find.text('Salva esercizio'));
    await t.pump(const Duration(milliseconds: 300));
    expect(store.exercises.any((e) => e.name == 'Plank laterale'), true);
    await t.pumpWidget(
      MaterialApp(key: UniqueKey(), home: const ProgressiEserciziPage()),
    );
    await t.pumpAndSettle();
    expect(find.text('RECORD PER ESERCIZIO'), findsOneWidget);
  });
}

bool noException(WidgetTester t) => t.takeException() == null;

/// Dati di prova solo per i test (l'app parte vuota).
void seedFixture() {
  final now = DateTime.now();
  final d0 = DateTime(now.year, now.month, now.day);
  const series = [
    114.8,
    114.6,
    114.4,
    114.1,
    113.8,
    113.0,
    112.8,
    112.0,
    111.5,
    110.8,
  ];
  for (var i = 0; i < series.length; i++) {
    store.weights.add(
      WeightEntry(
        d0
            .subtract(Duration(days: 7 * (series.length - i) + 2))
            .add(const Duration(hours: 7)),
        series[i],
        'Mi Scale 2',
      ),
    );
  }
  store.weights.add(
    WeightEntry(
      d0.subtract(const Duration(days: 4, hours: -7)),
      110.8,
      'Mi Scale 2',
    ),
  );
  store.weights.add(
    WeightEntry(
      d0.subtract(const Duration(days: 2, hours: -7)),
      110.7,
      'Mi Scale 2',
    ),
  );
  store.weights.add(
    WeightEntry(
      d0.add(const Duration(hours: 7, minutes: 12)),
      110.5,
      'Mi Scale 2',
    ),
  );
  store.weights.sort((a, b) => a.at.compareTo(b.at));
  store.meals.addAll([
    MealEntry(
      d0.add(const Duration(hours: 8)),
      'Colazione',
      'Yogurt e cereali',
      342,
      carbs: 48,
      protein: 14,
      fat: 9,
      nova: 3,
    ),
    MealEntry(
      d0.add(const Duration(hours: 13)),
      'Pranzo',
      'Pollo e riso',
      570,
      carbs: 52,
      protein: 40,
      fat: 16,
      nova: 1,
    ),
    MealEntry(
      d0.add(const Duration(hours: 17)),
      'Merenda',
      'Mela',
      60,
      carbs: 8,
      protein: 4,
      fat: 4,
      nova: 1,
    ),
  ]);
  const past = [1718, 1790, 1760, 2100, 1780, 1700];
  for (var i = 0; i < past.length; i++) {
    store.meals.add(
      MealEntry(
        d0.subtract(Duration(days: i + 1)).add(const Duration(hours: 13)),
        'Pranzo',
        'Giornata di esempio',
        past[i],
        carbs: past[i] * .11,
        protein: past[i] * .057,
        fat: past[i] * .031,
      ),
    );
  }
  const pm = [3, 2, 2, 1, 2, 3];
  const ps = [10200, 9300, 12000, 6400, 10500, 8800];
  const pf = [
    ['Motivato', 'Grato'],
    ['Grato'],
    ['Motivato'],
    ['Stanco'],
    ['Motivato', 'Calmo'],
    ['Grato'],
  ];
  for (var i = 0; i < pm.length; i++) {
    final d = d0.subtract(Duration(days: i + 1));
    store.moods.add(MoodEntry(d, pm[i], List<String>.from(pf[i])));
    store.steps[dayKey(d)] = ps[i];
  }
  store.moods.add(MoodEntry(d0, 2, ['Motivato', 'Grato']));
  store.goals.addAll([
    Goal(
      'g1',
      'Corsa',
      '3 uscite a settimana verso la mezza',
      'Sport',
      0,
      3,
      false,
      {
        dayKey(d0.subtract(const Duration(days: 2))),
        dayKey(d0.subtract(const Duration(days: 4))),
      },
    ),
    Goal(
      'g2',
      'Dieta nel tetto',
      'Tetto kcal e niente NOVA 4',
      'Cibo',
      1,
      5,
      true,
    ),
    Goal(
      'g3',
      '10.000 passi',
      'Obiettivo giornaliero',
      'Movimento',
      3,
      7,
      true,
    ),
  ]);
  store.steps[dayKey(d0)] = 7842;
  store.walks
    ..add(
      WalkEntry(
        DateTime(d0.year, d0.month, d0.day, 17, 42),
        3.84,
        2300,
        steps: 5140,
        avgHr: 108,
        kcal: 196,
      ),
    )
    ..add(
      WalkEntry(
        DateTime(d0.year, d0.month, d0.day - 1, 12, 10),
        2.31,
        1450,
        steps: 3120,
        avgHr: 104,
        kcal: 120,
      ),
    );
  for (final (daysAgo, km, sec, hr) in [
    (2, 6.02, 1934, 158),
    (8, 11.02, 3580, 162),
    (10, 8.40, 2770, 155),
    (13, 5.10, 1625, 160),
    (17, 14.20, 4780, 157),
  ]) {
    store.runs.add(
      RunEntry(
        DateTime(d0.year, d0.month, d0.day - daysAgo, 7, 30),
        km,
        sec,
        hr,
        'OnePlus Watch 3',
      ),
    );
  }
}
