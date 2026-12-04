import 'dart:convert';

import 'package:http/http.dart' as http;

import '../data/store.dart';

/// Prodotto trovato su Open Food Facts (valori per 100 g).
class Product {
  final String barcode, name;
  final double kcal, carbs, protein, fat;
  final int? nova;
  final String? brand;
  const Product(
    this.barcode,
    this.name,
    this.kcal,
    this.carbs,
    this.protein,
    this.fat,
    this.nova, {
    this.brand,
  });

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

Product? _parse(String code, Map<String, dynamic> p) {
  final n = (p['nutriments'] as Map?) ?? {};
  double d(String k) => (n[k] as num?)?.toDouble() ?? 0;
  final name = (p['product_name'] as String?)?.trim() ?? '';
  if (name.isEmpty) return null;
  final brand = (p['brands'] as String?)?.split(',').first.trim();
  return Product(
    code,
    name,
    d('energy-kcal_100g'),
    d('carbohydrates_100g'),
    d('proteins_100g'),
    d('fat_100g'),
    (p['nova_group'] as num?)?.toInt(),
    brand: brand,
  );
}

const _ua = {'User-Agent': 'AppSalute/1.0 (uso personale)'};

/// Cerca un codice a barre. Ritorna null se non trovato o se manca la rete.
/// DA PROVARE SUL TELEFONO (serve internet).
Future<Product?> lookupBarcode(String code) async {
  try {
    final r = await http
        .get(
          Uri.parse(
            'https://world.openfoodfacts.org/api/v2/product/$code.json'
            '?fields=product_name,brands,nutriments,nova_group',
          ),
          headers: _ua,
        )
        .timeout(const Duration(seconds: 10));
    if (r.statusCode != 200) return null;
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    if (j['status'] != 1) return null;
    final p = _parse(code, j['product'] as Map<String, dynamic>);
    return p ?? Product(code, 'Prodotto $code', 0, 0, 0, 0, null);
  } catch (_) {
    return null;
  }
}

/// Ricerca per nome. Lancia se manca la rete (la pagina mostra l'errore).
Future<List<Product>> searchProducts(String query) async {
  final r = await http
      .get(
        Uri.https('world.openfoodfacts.org', '/cgi/search.pl', {
          'search_terms': query,
          'search_simple': '1',
          'action': 'process',
          'json': '1',
          'page_size': '20',
          'lc': 'it',
          'fields': 'code,product_name,brands,nutriments,nova_group',
        }),
        headers: _ua,
      )
      .timeout(const Duration(seconds: 12));
  if (r.statusCode != 200) throw Exception('Errore ${r.statusCode}');
  final j = jsonDecode(r.body) as Map<String, dynamic>;
  return [
    for (final e in (j['products'] as List? ?? []))
      if (_parse('${e['code'] ?? ''}', e as Map<String, dynamic>) case final p?)
        if (p.kcal > 0) p,
  ];
}
