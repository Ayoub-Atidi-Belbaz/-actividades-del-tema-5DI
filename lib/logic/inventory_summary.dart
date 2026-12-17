import '../models/product.dart';

/// Filtro del informe de inventario: categoría (null = «Todas») y
/// «Solo stock bajo». Los dos filtros se combinan.
class InventoryFilter {
  const InventoryFilter({this.category, this.onlyLowStock = false});

  /// Categoría elegida, o null para «Todas».
  final String? category;
  final bool onlyLowStock;

  bool matches(Product p) =>
      (category == null || p.category == category) &&
      (!onlyLowStock || p.isLowStock);

  /// Texto que se imprime en el PDF para indicar el filtro aplicado.
  String get description =>
      'Categoría: ${category ?? 'Todas'} · Solo stock bajo: ${onlyLowStock ? 'Sí' : 'No'}';

  InventoryFilter copyWith({String? category, bool clearCategory = false, bool? onlyLowStock}) =>
      InventoryFilter(
        category: clearCategory ? null : (category ?? this.category),
        onlyLowStock: onlyLowStock ?? this.onlyLowStock,
      );

  @override
  bool operator ==(Object other) =>
      other is InventoryFilter && other.category == category && other.onlyLowStock == onlyLowStock;

  @override
  int get hashCode => Object.hash(category, onlyLowStock);
}

/// Cálculos del informe de inventario (Dart puro, se puede probar sin UI).
class InventorySummary {
  InventorySummary._(this.products);

  /// Aplica el filtro y calcula los totales. El orden es por categoría y
  /// después por código, para que el listado sea estable.
  factory InventorySummary.from(List<Product> all, InventoryFilter filter) {
    final filtered = all.where(filter.matches).toList()
      ..sort((a, b) {
        final byCategory = a.category.compareTo(b.category);
        return byCategory != 0 ? byCategory : a.code.compareTo(b.code);
      });
    return InventorySummary._(List.unmodifiable(filtered));
  }

  /// Productos que cumplen el filtro.
  final List<Product> products;

  bool get isEmpty => products.isEmpty;

  /// Número de productos.
  int get productCount => products.length;

  /// Unidades totales en almacén.
  int get totalUnits => products.fold(0, (sum, p) => sum + p.stock);

  /// Número de productos con stock bajo.
  int get lowStockCount => products.where((p) => p.isLowStock).length;

  /// Valor total del inventario (suma de stock × precio), redondeado a
  /// céntimos para evitar errores de coma flotante.
  double get totalValue =>
      (products.fold<double>(0, (sum, p) => sum + p.stockValue) * 100).round() / 100;
}
