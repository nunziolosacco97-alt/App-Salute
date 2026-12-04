import 'package:app_salute/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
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
    store.addMeal(MealEntry(DateTime.now(), 'Pranzo', 'Pasta', 600, carbs: 90, protein: 20, fat: 10));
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
}
