import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cibo.dart';
import 'scanner_live.dart';

/// Foglio "Aggiungi" di un pasto: cerca nel database, scansiona il codice
/// oppure inserisci un alimento personalizzato (valori per 100 g).
Future<void> showQuickAdd(BuildContext context, String slot) =>
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _QuickAdd(slot),
    );

class _QuickAdd extends StatefulWidget {
  final String slot;
  const _QuickAdd(this.slot);
  @override
  State<_QuickAdd> createState() => _QuickAddState();
}

class _QuickAddState extends State<_QuickAdd> {
  bool custom = false;
  final name = TextEditingController();
  final grams = TextEditingController(text: '100');
  final kcal = TextEditingController();
  final carbs = TextEditingController();
  final prot = TextEditingController();
  final fat = TextEditingController();

  @override
  void dispose() {
    for (final c in [name, grams, kcal, carbs, prot, fat]) {
      c.dispose();
    }
    super.dispose();
  }

  double _n(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  Widget _field(
    String l,
    TextEditingController c, {
    bool text = false,
    String? suffix,
  }) => Container(
    margin: const EdgeInsets.only(top: 10),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: C.line),
    ),
    child: TextField(
      controller: c,
      onChanged: (_) => setState(() {}),
      keyboardType: text
          ? TextInputType.text
          : const TextInputType.numberWithOptions(decimal: true),
      style: outfit(15),
      decoration: InputDecoration(
        border: InputBorder.none,
        labelText: l,
        suffixText: suffix,
        labelStyle: outfit(12, color: C.mute),
      ),
    ),
  );

  Widget _option(IconData icon, String title, String sub, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .7),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: C.line),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: C.chip,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 21, color: C.accent),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: outfit(15)),
                    Text(sub, style: outfit(11, color: C.mute)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 20, color: C.mute),
            ],
          ),
        ),
      );

  void _go(Widget page) {
    final nav = Navigator.of(context);
    nav.pop();
    nav.push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _menu() => Column(
    key: const ValueKey('menu'),
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      label('AGGIUNGI · ${widget.slot.toUpperCase()}', ls: 1.8),
      _option(
        Icons.search,
        'Cerca nel database',
        'Open Food Facts · per nome',
        () => _go(CercaAlimentoPage(slot: widget.slot)),
      ),
      _option(
        Icons.qr_code_scanner,
        'Scansiona il codice',
        'Codice a barre del prodotto',
        () => _go(LiveScannerPage(slot: widget.slot)),
      ),
      _option(
        Icons.edit_outlined,
        'Personalizzato',
        'Scrivi tu i valori per 100 g',
        () => setState(() => custom = true),
      ),
    ],
  );

  Widget _form() {
    final g = _n(grams);
    final f = g / 100;
    return Column(
      key: const ValueKey('custom'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => setState(() => custom = false),
              child: const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(Icons.arrow_back, size: 20),
              ),
            ),
            label('PERSONALIZZATO · ${widget.slot.toUpperCase()}', ls: 1.8),
          ],
        ),
        _field('Alimento', name, text: true),
        _field('Grammi mangiati', grams, suffix: 'g'),
        _field('Kcal per 100 g', kcal, suffix: 'kcal'),
        Row(
          children: [
            Expanded(child: _field('Carboidrati', carbs, suffix: 'g')),
            const SizedBox(width: 8),
            Expanded(child: _field('Proteine', prot, suffix: 'g')),
            const SizedBox(width: 8),
            Expanded(child: _field('Grassi', fat, suffix: 'g')),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 6, left: 4),
          child: Text(
            'Carboidrati, proteine e grassi per 100 g',
            style: outfit(11, color: C.mute),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: C.chip,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            'Registro: ${(_n(kcal) * f).round()} kcal · '
            'C ${(_n(carbs) * f).round()} · '
            'P ${(_n(prot) * f).round()} · '
            'G ${(_n(fat) * f).round()}'
            ' per ${g.round()} g',
            style: outfit(13),
          ),
        ),
        const SizedBox(height: 14),
        WideButton(
          'Aggiungi',
          Icons.check,
          onTap: () {
            if (_n(kcal) <= 0 || g <= 0) return;
            store.addMeal(
              MealEntry(
                DateTime.now(),
                widget.slot,
                name.text.trim().isEmpty ? 'Alimento' : name.text.trim(),
                (_n(kcal) * f).round(),
                carbs: _n(carbs) * f,
                protein: _n(prot) * f,
                fat: _n(fat) * f,
              ),
            );
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      decoration: const BoxDecoration(
        color: C.top,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: custom ? _form() : _menu(),
        ),
      ),
    ),
  );
}
