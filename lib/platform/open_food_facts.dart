import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/store.dart';

/// Prodotto trovato su Open Food Facts (valori per 100 g).
class Product {
  final String barcode, name;
  final double kcal, carbs, protein, fat;
  final int? nova;
  const Product(
    this.barcode,
    this.name,
    this.kcal,
    this.carbs,
    this.protein,
    this.fat,
    this.nova,
  );

  MealEntry toMeal(String slot, {double grams = 100}) {
    final f = grams / 100;
    return MealEntry(
      DateTime.now(),
      slot,
      name,
      (kcal * f).round(),
      carbs: carbs * f,
      protein: protein * f,
      fat: fat * f,
      nova: nova ?? 1,
    );
  }
}

/// Cerca un codice a barre. Ritorna null se non trovato o se manca la rete.
/// DA PROVARE SUL TELEFONO (serve internet).
Future<Product?> lookupBarcode(String code) async {
  try {
    final r = await http
        .get(
          Uri.parse(
            'https://world.openfoodfacts.org/api/v2/product/$code.json'
            '?fields=product_name,nutriments,nova_group',
          ),
          headers: {'User-Agent': 'AppSalute/1.0 (uso personale)'},
        )
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if (j['status'] != 1) return null;
    final p = j['product'] as Map<String, dynamic>;
    final n = (p['nutriments'] as Map?) ?? {};
    double d(String k) => (n[k] as num?)?.toDouble() ?? 0;
    return Product(
      code,
      (p['product_name'] as String?)?.trim().isNotEmpty == true
          ? p['product_name'] as String
          : 'Prodotto $code',
      d('energy-kcal_100g'),
      d('carbohydrates_100g'),
      d('proteins_100g'),
      d('fat_100g'),
      (p['nova_group'] as num?)?.toInt(),
    );
  } catch (_) {
    return null;
  }
}
