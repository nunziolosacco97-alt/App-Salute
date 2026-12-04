# Cosa provare sul telefono (da PC A)

Tutto questo è scritto ma **non è mai stato compilato né provato**: il container non ha Android.
Compila con `flutter run` (telefono in debug USB) e segui l'elenco. Segna cosa non va.

## Prima della build
- Copia i font Ndot in `assets/fonts/ndot/` (vedi README).
- Se la build si ferma su Health Connect: serve `compileSdk` 37 e AGP 9.1+ (il progetto ha già AGP 9.3.1, Gradle 9.5).
- `minSdk` è 28; il core library desugaring è già attivo (serve alle notifiche).

## Elenco prove
1. **Avvio e permessi**: all'apertura chiede notifiche e Health Connect. Concedi tutto.
2. **Passi**: dopo la sincronizzazione i passi di oggi compaiono su Movimento e Benessere. I dati di esempio spariscono al primo collegamento riuscito.
3. **Peso Mi Scale 2**: pesati; il peso deve comparire in Peso → Storico con fonte «Mi Scale 2» (la bilancia deve scrivere su Health Connect, da Zepp Life / Mi Fit).
4. **Corse dell'orologio**: fai una corsa registrata dall'orologio; in Sport → Storico deve comparire con distanza, durata, battito. Se la distanza manca, annota cosa mostra Health Connect.
5. **Corsa col telefono**: Inizia corsa → cammina 200 m → bandierina. Controlla distanza/ritmo, pausa/riprendi, e che continui a schermo spento (notifica «Corsa in registrazione»).
6. **Scanner**: Cibo → pasto → Scansiona il codice; inquadra un prodotto con codice a barre, scegli i grammi.
7. **Cerca alimento**: scrivi «yogurt»; devono comparire prodotti (serve internet).
8. **Promemoria**: Impostazioni → Notifiche → imposta un orario tra 2 minuti → Salva → chiudi l'app. Deve arrivare l'avviso (solo se non hai già registrato).
9. **Backup**: Dati → Esegui backup ora → condividi su Drive; poi Ripristina da backup scegliendo il file.

## Limiti noti
- Composizione corporea ed Età del corpo restano grafiche (la Mi Scale 2 non le passa a Health Connect).
- Gli avvisi dei promemoria si riprogrammano a ogni apertura (3 giorni avanti).
- Una corsa fatta con telefono **e** orologio può comparire due volte.
- Niente app sull'orologio (Wear OS): si usa quella già presente, i dati arrivano da Health Connect.
