import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/models/sale.dart';

void main() {
  group('Sale.fromJson', () {
    test('lee el formato de ventas.json', () {
      final sale = Sale.fromJson({
        'id': 'V-0001',
        'fecha': '2027-01-31T18:30:00',
        'cliente': 'IES Vega del Segura',
        'producto': 'Chromebook Lenovo 11"',
        'categoria': 'Portátiles',
        'unidades': 2,
        'precioUnitario': 205.79,
      });
      expect(sale.date, DateTime(2027, 1, 31, 18, 30));
      expect(sale.units, 2);
      expect(sale.amount, closeTo(411.58, 0.001));
    });

    test('acepta claves en inglés, números como texto y fechas dd/MM/yyyy', () {
      final sale = Sale.fromJson({
        'date': '15/01/2027 09:05',
        'customer': 'Ana',
        'product': 'Ratón',
        'category': 'Periféricos',
        'quantity': '3',
        'price': '1.234,50',
      });
      expect(sale.date, DateTime(2027, 1, 15, 9, 5));
      expect(sale.units, 3);
      expect(sale.unitPrice, 1234.50);
    });

    test('lanza FormatException si falta un campo obligatorio', () {
      expect(
        () => Sale.fromJson({'fecha': '2027-01-01', 'producto': 'X', 'unidades': 1, 'precio': 2}),
        throwsFormatException,
      );
    });

    test('listFromJson acepta una lista o un objeto con "ventas"', () {
      final item = {'fecha': '2027-01-01', 'producto': 'X', 'categoria': 'A', 'unidades': 1, 'precio': 2};
      expect(Sale.listFromJson([item]), hasLength(1));
      expect(Sale.listFromJson({'ventas': [item, item]}), hasLength(2));
      expect(() => Sale.listFromJson({'otra': 1}), throwsFormatException);
    });
  });
}
