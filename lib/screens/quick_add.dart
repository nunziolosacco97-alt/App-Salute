import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme.dart';
import 'cibo.dart';
import 'scanner_live.dart';

/// Foglio per aggiungere a mano un alimento a un pasto.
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
  final name = TextEditingController();
  final kcal = TextEditingController();
  final carbs = TextEditingController();
  final prot = TextEditingController();
  final fat = TextEditingController();

  double _n(TextEditingController c) =>
      double.tryParse(c.text.replaceAll(',', '.')) ?? 0;

  Widget _field(String l, TextEditingController c, {bool text = false}) =>
      Container(
        margin: const EdgeInsets.only(top: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.line),
        ),
        child: TextField(
          controller: c,
          keyboardType: text
              ? TextInputType.text
              : const TextInputType.numberWithOptions(decimal: true),
          style: outfit(15),
          decoration: InputDecoration(
            border: InputBorder.none,
            labelText: l,
            labelStyle: outfit(12, color: C.mute),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
    child: Container(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
      decoration: const BoxDecoration(
        color: C.top,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          label('AGGIUNGI · ${widget.slot.toUpperCase()}', ls: 1.8),
          _field('Alimento', name, text: true),
          _field('Kcal', kcal),
          Row(
            children: [
              Expanded(child: _field('Carboidrati g', carbs)),
              const SizedBox(width: 8),
              Expanded(child: _field('Proteine g', prot)),
              const SizedBox(width: 8),
              Expanded(child: _field('Grassi g', fat)),
            ],
          ),
          const SizedBox(height: 18),
          WideButton(
            'Aggiungi',
            Icons.check,
            onTap: () {
              if (_n(kcal) <= 0) return;
              store.addMeal(
                MealEntry(
                  DateTime.now(),
                  widget.slot,
                  name.text.trim().isEmpty ? 'Alimento' : name.text.trim(),
                  _n(kcal).round(),
                  carbs: _n(carbs),
                  protein: _n(prot),
                  fat: _n(fat),
                ),
              );
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              final nav = Navigator.of(context);
              final slot = widget.slot;
              nav.pop();
              nav.push(
                MaterialPageRoute(builder: (_) => LiveScannerPage(slot: slot)),
              );
            },
            child: Container(
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.chip,
                borderRadius: BorderRadius.circular(23),
              ),
              child: Text('Scansiona il codice', style: outfit(14)),
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CercaAlimentoPage(slot: widget.slot),
                ),
              );
            },
            child: Container(
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.chip,
                borderRadius: BorderRadius.circular(23),
              ),
              child: Text('Cerca nel database', style: outfit(14)),
            ),
          ),
        ],
      ),
    ),
  );
}
