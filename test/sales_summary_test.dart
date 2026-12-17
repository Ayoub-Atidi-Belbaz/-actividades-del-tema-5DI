import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/logic/sales_summary.dart';
import 'package:informes_ut5/models/sale.dart';

Sale venta(String id, DateTime date, String category, int units, double price) => Sale(
      id: id,
      date: date,
      customer: 'Cliente $id',
      product: 'Producto $id',
      category: category,
      units: units,
      unitPrice: price,
    );

void main() {
  final ventas = [
    venta('1', DateTime(2027, 1, 10, 10), 'Periféricos', 4, 12.50), // 50,00
    venta('2', DateTime(2027, 1, 12, 11), 'Portátiles', 1, 500.00), // 500,00
    venta('3', DateTime(2027, 1, 15, 12), 'Periféricos', 2, 30.00), // 60,00
    venta('4', DateTime(2027, 1, 20, 13), 'Monitores', 2, 120.00), // 240,00
    venta('5', DateTime(2027, 1, 22, 9), 'Portátiles', 1, 450.00), // 450,00
  ];

  group('SalesSummary', () {
    test('agrupa por categoría y ordena los grupos de mayor a menor importe', () {
      final summary = SalesSummary.from(ventas);

      expect(summary.groups.map((g) => g.category), ['Portátiles', 'Monitores', 'Periféricos']);
      expect(summary.groups.map((g) => g.amount), [950.0, 240.0, 110.0]);

      final perifericos = summary.groups.last;
      expect(perifericos.lineCount, 2);
      expect(perifericos.units, 6);
      // El detalle de cada grupo va ordenado por fecha.
      expect(perifericos.sales.map((s) => s.id), ['1', '3']);
    });

    test('calcula base imponible, IVA del 21 % y total', () {
      final summary = SalesSummary.from(ventas);

      expect(summary.categoryCount, 3);
      expect(summary.lineCount, 5);
      expect(summary.units, 10);
      expect(summary.taxableBase, 1300.00);
      expect(summary.vat, 273.00);
      expect(summary.total, 1573.00);
    });

    test('redondea el IVA al céntimo sin errores de coma flotante', () {
      final summary = SalesSummary.from([
        venta('a', DateTime(2027, 1, 1), 'X', 3, 0.10), // 0,30
        venta('b', DateTime(2027, 1, 1), 'X', 1, 19.99),
      ]);
      expect(summary.taxableBase, 20.29);
      expect(summary.vat, 4.26); // 20,29 × 0,21 = 4,2609
      expect(summary.total, 24.55);
    });

    test('el filtro de fechas es inclusivo en los dos extremos', () {
      final limite = [
        venta('antes', DateTime(2026, 12, 31, 23, 59, 59), 'A', 1, 10),
        venta('primer-dia', DateTime(2027, 1, 1), 'A', 1, 10),
        venta('ultimo-dia', DateTime(2027, 1, 31, 18, 30), 'A', 1, 10),
        venta('ultimo-segundo', DateTime(2027, 1, 31, 23, 59, 59), 'A', 1, 10),
        venta('despues', DateTime(2027, 2, 1), 'A', 1, 10),
      ];
      // Como showDateRangePicker, el final llega con la hora 00:00.
      final enero = DatePeriod(start: DateTime(2027, 1, 1), end: DateTime(2027, 1, 31));

      final filtradas = SalesSummary.filterByPeriod(limite, enero);

      expect(filtradas.map((s) => s.id), ['primer-dia', 'ultimo-dia', 'ultimo-segundo']);
      expect(SalesSummary.from(limite, period: enero).lineCount, 3);
    });

    test('sin periodo incluye todas las ventas y un periodo sin ventas queda vacío', () {
      expect(SalesSummary.from(ventas).lineCount, 5);

      final vacio = SalesSummary.from(
        ventas,
        period: DatePeriod(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 31)),
      );
      expect(vacio.isEmpty, isTrue);
      expect(vacio.total, 0);
    });
  });
}
