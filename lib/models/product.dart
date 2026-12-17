/// Producto del inventario (actividad 1).
class Product {
  const Product({
    required this.code,
    required this.name,
    required this.category,
    required this.stock,
    required this.unitPrice,
    required this.minStock,
  });

  final String code;
  final String name;
  final String category;

  /// Unidades en almacén.
  final int stock;

  /// Precio unitario en euros.
  final double unitPrice;

  /// Stock mínimo: por debajo de este valor el producto tiene stock bajo.
  final int minStock;

  /// Valor calculado de la fila: stock × precio unitario.
  double get stockValue => stock * unitPrice;

  /// Un producto tiene stock bajo cuando está por debajo de su mínimo.
  bool get isLowStock => stock < minStock;

  @override
  String toString() => 'Product($code, $name, $category, stock: $stock)';
}
