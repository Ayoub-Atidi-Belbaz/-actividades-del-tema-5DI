import '../models/sale.dart';

/// Contrato de la fuente de ventas. La pantalla y el informe solo conocen
/// esta clase, así que pasar de un JSON local a una API REST real consiste en
/// crear otra implementación (por ejemplo HttpSalesRepository) y pasarla a la
/// pantalla, sin tocar el informe.
abstract class SalesRepository {
  Future<List<Sale>> fetchSales();
}

/// Implementación en memoria, útil para pruebas o demostraciones.
class InMemorySalesRepository implements SalesRepository {
  InMemorySalesRepository(this.sales);

  final List<Sale> sales;

  @override
  Future<List<Sale>> fetchSales() async => List.unmodifiable(sales);
}
