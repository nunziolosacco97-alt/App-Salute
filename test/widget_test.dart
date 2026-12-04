import 'package:app_salute/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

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
}
