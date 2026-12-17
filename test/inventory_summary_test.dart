import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/data/sample_products.dart';
import 'package:informes_ut5/logic/inventory_summary.dart';
import 'package:informes_ut5/models/product.dart';

void main() {
  const productos = [
    Product(code: 'A1', name: 'Uno', category: 'A', stock: 2, unitPrice: 10.0, minStock: 5),
    Product(code: 'A2', name: 'Dos', category: 'A', stock: 10, unitPrice: 1.5, minStock: 5),
    Product(code: 'B1', name: 'Tres', category: 'B', stock: 0, unitPrice: 99.99, minStock: 1),
  ];

  test('la fuente de datos tiene al menos 10 productos de 3 categorías', () {
    expect(kSampleProducts.length, greaterThanOrEqualTo(10));
    expect(categoriesOf(kSampleProducts).length, greaterThanOrEqualTo(3));
  });

  test('sin filtros calcula los cuatro datos del resumen', () {
    final s = InventorySummary.from(productos, const InventoryFilter());
    expect(s.productCount, 3);
    expect(s.totalUnits, 12);
    expect(s.lowStockCount, 2);
    expect(s.totalValue, 35.0); // 20 + 15 + 0
  });

  test('los filtros de categoría y stock bajo se combinan', () {
    final s = InventorySummary.from(productos, const InventoryFilter(category: 'A', onlyLowStock: true));
    expect(s.products.map((p) => p.code), ['A1']);
    expect(const InventoryFilter(category: 'A', onlyLowStock: true).description,
        'Categoría: A · Solo stock bajo: Sí');
  });

  test('si nada cumple el filtro el resumen queda vacío', () {
    final s = InventorySummary.from(productos, const InventoryFilter(category: 'Z'));
    expect(s.isEmpty, isTrue);
    expect(s.totalValue, 0);
  });
}
