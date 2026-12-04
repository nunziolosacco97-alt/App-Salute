# App Salute

App personale che unisce corsa, camminata, cibo, peso e benessere, pensata per
Nothing Phone 2a (e OnePlus Watch 3 in una fase successiva). Flutter: Android +
Windows/Linux dallo stesso codice.

Il progetto di design è in [`docs/spiegazione-app.md`](docs/spiegazione-app.md).

## Stato

Portate in Flutter, con dati di esempio (nessun dato reale collegato ancora):
Sport, Cibo, Movimento, Peso, Benessere, Umore, e per la Corsa Gara, Piano,
Storico, Totali, In corso, Riepilogo. Mancano le altre schermate del mockup
(Cibo: scanner, ricerca, scheda prodotto, ecc.; Peso: IMC, composizione corporea;
Benessere: obiettivi, calendario; widget e quadranti).

Il font **Ndot57** di Nothing ha una licenza che ne vieta la redistribuzione:
per ora i numeri grandi usano DotGothic16 (libero). Outfit viene scaricato da
Google Fonts al primo avvio (serve rete).

## Compilare sul PC A

Servono Flutter SDK, Android Studio (Android SDK + JDK) e Git.

```bash
git clone https://github.com/nunziolosacco97-alt/App-Salute.git
cd App-Salute
git checkout nunzio/eloquent-thompson-4fq2b0
flutter pub get
flutter run                 # telefono collegato via USB, debug abilitato
flutter build apk --release # APK in build/app/outputs/flutter-apk/
flutter build windows       # versione PC (solo su Windows)
```

## Font Ndot 57 (Nothing)

I numeri grandi usano Ndot 57. I file `.otf` sono per uso personale e **non sono nel repository**
(`assets/fonts/ndot/` è in `.gitignore`). Su ogni PC dove compili, copia lì:

- `Ndot-57.otf`
- `Ndot-57-Aligned.otf`
- `NDot57Caps.otf`

Senza questi file `flutter build` si ferma con "asset not found".
