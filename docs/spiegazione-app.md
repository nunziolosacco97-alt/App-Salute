# App benessere: documento esplicativo

Dec 4, 2026 · @Nunzio

## Obiettivo

È il mockup di un'app personale che unisce corsa, camminata, cibo, peso e benessere, pensata per Nothing Phone 2a e OnePlus Watch 3. Il lavoro riguarda solo il design delle schermate: nessuno sviluppo.

Tutte le schermate vivono su un canvas Design. Le richieste sono arrivate come commenti sul canvas, una modifica alla volta.

## Come abbiamo lavorato

Ogni commento ha seguito lo stesso ciclo, e sono state fatte solo le modifiche richieste.

1. Leggo il commento e la parte del canvas a cui è agganciato.
2. Modifico solo quella schermata, partendo dalla copia pubblicata.
3. Controllo le misure delle schermate con un test di geometria.
4. Pubblico una nuova versione del canvas.
5. Rispondo nel thread del commento, senza chiuderlo: lo chiudi tu.

## Struttura del canvas

Il canvas è diviso per macro categoria: una riga per la home e una per ciascuna delle cinque sezioni.

| Sezione | Schermate |
| --- | --- |
| Home e palette | Home (6 schermate), palette unica |
| Sport · corsa | Gara, piano, storico, totali; corsa dal vivo; watch |
| Movimento · camminata | Camminata; Quanti passi al giorno |
| Cibo | Diario, ricerca, Recenti, scanner, scheda prodotto, Aggiungi al pranzo, Analisi, Andamento |
| Peso | Home Peso, IMC, composizione corporea, età del corpo, storico, nuova misurazione, peso ideale |
| Benessere | Giorno, Obiettivi, calendario e ricordi, impostazioni di sistema |

## Regole di design

Valgono per tutte le schermate, nello stato finale dopo le ultime correzioni.

- **Sfondo:** gradiente lavanda, chiaro (#f7f7fe) fino al 35% e lavanda più profonda (#d2c6f5) in basso. Prima il fondo era #e0d8f8.
- **Caratteri:** Ndot57 solo per i numeri grandi, Outfit per tutto il resto. Decimali e migliaia con il punto.
- **Pill e dock:** la pill d'azione e la dock a 5 icone stanno sulle pagine. Nei popup e nelle funzioni (scanner, Quanti passi al giorno, Registra giornata, corsa dal vivo, impostazioni, errori) non ci sono, perché il tasto riporta alla pagina precedente.
- **Scorrimento:** nelle pagine che scorrono il fondo sfuma verso lo sfondo. La sfumatura è passata da 24 a 36 e ora a 56 px.
- **Bottoni grandi:** etichetta e simbolo centrati insieme.
- **Allineamenti:** elementi equidistanti, titoli alla stessa altezza tra schermate affiancate, niente elementi attaccati alla dock.

## Schermate e modifiche per sezione

### Generale

- Palette unita in una sola schermata, con il nero in alto più scuro; schermate vecchie aggiornate.
- Dock con le categorie inserita in ogni pagina dove serve, esclusi popup e funzioni.
- Canvas riorganizzato per macro categoria.
- Gradiente di sfondo più contrastato e sfumatura di scorrimento a 56 px.

### Home

- Home di Peso e di Benessere di nuovo visibili in riga, dopo aver tolto un tag in eccesso che spezzava la riga.
- Home Cibo con elementi equidistanti: Merenda non è più attaccata ai tasti inferiori.

### Corsa e camminata

- Cerchio della camminata ingrandito e allineato alla pagina a sinistra.
- Titolo di destra abbassato alla stessa altezza di quello di sinistra, con sottotitolo e rettangoli sotto.
- Totali corsa: selettore Settimana/Mese spostato sotto il numero e la riga delle uscite, sopra "Ultime 8 settimane".

### Cibo

- Scanner del codice con linea animata, e la stessa animazione nella sezione "Inquadra il codice".
- Scheda prodotto con nome, marchio accanto alla porzione, kcal per 100 g e giudizio complessivo ("Poco sano"). Descrizione tolta, perché c'è già il Nova.
- Nuova schermata "Aggiungi al pranzo": quantità (porzione o monodose, con i grammi), riepilogo delle caratteristiche, ingredienti e proprietà buone e meno buone.
- Punti di forza e debolezza in verticale, come "Ottimo per" e "Pessimo per".
- Ricerca, Recenti divisi per data, "I miei" rinominato in "Ricette".
- Pagine con elenco scrollabile, con distanza dal tasto di conferma.
- Andamento: legenda completa e centrata (nel tetto, cheat day, oltre il massimo, tetto).

### Peso

- Home Peso con dati coerenti: 110.5 kg attuali, 85.0 ideale.
- IMC con grafico a fasce: blu sottopeso, verde peso forma, arancione sovrappeso, rosso obeso. Altezza aggiunta tra i dati.
- Composizione corporea con i dati di Mi Scale (grasso viscerale, liquidi, muscoli e altri) e riepilogo dell'età del corpo.
- Con Mi Scale attiva il peso non si imposta a mano.
- Nuova misurazione e Peso ideale (altezza 185 cm, IMC 24.8).
- "Ideale" tolto dai grafici di Home Peso e Storico: resta solo il peso attuale.

### Benessere

- Obiettivi: schermata di dettaglio scrollabile, con Modifica/Elimina fissi in basso e staccati dalla dock.
- Calendario: titolo del mese abbassato e tutto traslato in basso; etichette dell'umore staccate dalle righe sopra.
- Riepilogo del mese: "Movimento" rinominato "Corsa" per non confonderlo con "Passi"; righe rosse "non rispettati" anche su Corsa, Passi e Obiettivi. I numeri sono d'esempi.

## Punti aperti

- [ ] Icone: tutte da sostituire, manca la scelta dello stile (linea sottile o a punti).
- [ ] Blocco "Registra giornata" nella home di Benessere da rivedere.
- [ ] Schermata di modifica del piano settimanale di corsa, ancora assente.
- [ ] Decidere se aggiungere lo stato "A mano" a Nuova misurazione.
- [ ] Il documento riassuntivo creato in precedenza è obsoleto: sostituirlo con questo.
