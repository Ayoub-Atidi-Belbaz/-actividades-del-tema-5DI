import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/app.dart';
import 'package:informes_ut5/data/sales_repository.dart';
import 'package:informes_ut5/models/sale.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('es_ES'));

  final repo = InMemorySalesRepository([
    Sale(id: '1', date: DateTime(2027, 1, 31, 18, 30), customer: 'Ana', product: 'Ratón',
        category: 'Periféricos', units: 2, unitPrice: 10),
  ]);

  testWidgets('el menú lleva a los dos informes', (tester) async {
    await tester.pumpWidget(InformesApp(salesRepository: repo));
    expect(find.text('Informe de inventario'), findsOneWidget);
    expect(find.text('Informe de ventas por categoría'), findsOneWidget);
  });

  testWidgets('el texto accesible cuenta los productos y cambia con el filtro', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(InformesApp(salesRepository: repo));
    await tester.tap(find.text('Informe de inventario'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('El informe muestra 42 productos (8 con stock bajo)'), findsOneWidget);

    await tester.tap(find.text('Solo stock bajo'));
    await tester.pump();
    expect(find.text('El informe muestra 8 productos (8 con stock bajo)'), findsOneWidget);
  });

  testWidgets('la pantalla de ventas carga el repositorio y permite quitar el filtro', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(InformesApp(salesRepository: repo));
    await tester.tap(find.text('Informe de ventas por categoría'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Periodo: todas las ventas'), findsOneWidget);
    expect(find.textContaining('1 línea de venta de 1 categoría'), findsOneWidget);
    final quitar = tester.widget<TextButton>(find.ancestor(of: find.text('Quitar filtro'), matching: find.byWidgetPredicate((w) => w is TextButton)));
    expect(quitar.onPressed, isNull); // sin periodo no hay filtro que quitar
  });
}
