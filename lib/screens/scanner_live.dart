import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../data/store.dart';
import '../platform/open_food_facts.dart';
import '../theme.dart';

/// Scanner reale: inquadra un codice, cerca su Open Food Facts, aggiunge al pasto.
/// DA PROVARE SUL TELEFONO (fotocamera + internet).
class LiveScannerPage extends StatefulWidget {
  final String slot;
  const LiveScannerPage({super.key, this.slot = 'Pranzo'});
  @override
  State<LiveScannerPage> createState() => _LiveScannerPageState();
}

class _LiveScannerPageState extends State<LiveScannerPage> {
  late final MobileScannerController controller = MobileScannerController(
    formats: const [
      BarcodeFormat.ean13,
      BarcodeFormat.ean8,
      BarcodeFormat.upcA,
      BarcodeFormat.upcE,
    ],
  );
  final manual = TextEditingController();
  bool busy = false;
  String? msg;

  @override
  void dispose() {
    controller.dispose();
    manual.dispose();
    super.dispose();
  }

  Future<void> _lookup(String code) async {
    if (busy) return;
    setState(() {
      busy = true;
      msg = 'Cerco $code…';
    });
    final p = await lookupBarcode(code);
    if (!mounted) return;
    if (p == null) {
      setState(() {
        busy = false;
        msg = 'Non trovato ($code) o internet assente';
      });
      return;
    }
    setState(() {
      busy = false;
      msg = null;
    });
    await _confirm(p);
  }

  Future<void> _confirm(Product p) async {
    final grams = TextEditingController(text: '100');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(p.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Per 100 g: ${p.kcal.round()} kcal · C ${p.carbs.round()} · '
              'P ${p.protein.round()} · G ${p.fat.round()}'
              '${p.nova != null ? ' · NOVA ${p.nova}' : ''}',
            ),
            TextField(
              controller: grams,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Grammi mangiati'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Aggiungi a ${widget.slot}'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      final g = double.tryParse(grams.text.replaceAll(',', '.')) ?? 100;
      store.addMeal(p.toMeal(widget.slot, grams: g));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PhonePage(
        title: 'SCANNER',
        right: widget.slot.toUpperCase(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: MobileScanner(
                  controller: controller,
                  onDetect: (cap) {
                    final v = cap.barcodes.isEmpty
                        ? null
                        : cap.barcodes.first.rawValue;
                    if (v != null) _lookup(v);
                  },
                  errorBuilder: (c, e) => Container(
                    color: C.dark,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Fotocamera non disponibile.\nInserisci il codice a mano.',
                      textAlign: TextAlign.center,
                      style: outfit(15, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
            if (msg != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(msg!, style: outfit(13, color: C.mute)),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: manual,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      hintText: 'Codice a mano',
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    final c = manual.text.trim();
                    if (c.isNotEmpty) _lookup(c);
                  },
                  child: const Text('Cerca'),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
