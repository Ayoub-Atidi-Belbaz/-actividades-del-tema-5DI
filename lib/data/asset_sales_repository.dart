import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/sale.dart';
import 'sales_repository.dart';

/// Lee las ventas de `assets/data/ventas.json`, que simula la respuesta de la
/// API mientras el servicio no está disponible.
class AssetSalesRepository implements SalesRepository {
  AssetSalesRepository({
    this.assetPath = 'assets/data/ventas.json',
    AssetBundle? bundle,
  }) : _bundle = bundle ?? rootBundle;

  final String assetPath;
  final AssetBundle _bundle;

  @override
  Future<List<Sale>> fetchSales() async {
    final text = await _bundle.loadString(assetPath);
    return Sale.listFromJson(jsonDecode(text));
  }
}
