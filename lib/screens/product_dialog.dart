import 'package:flutter/material.dart';

import '../data/store.dart';
import '../platform/open_food_facts.dart';

/// Chiede i grammi e aggiunge il prodotto al pasto. Ritorna true se aggiunto.
Future<bool> confirmAddProduct(
  BuildContext context,
  Product p,
  String slot,
) async {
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
          child: Text('Aggiungi a $slot'),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  final g = double.tryParse(grams.text.replaceAll(',', '.')) ?? 100;
  store.addMeal(p.toMeal(slot, grams: g));
  return true;
}
