import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:informes_ut5/data/sample_products.dart';
import 'package:informes_ut5/logic/inventory_summary.dart';
import 'package:informes_ut5/logic/sales_summary.dart';
import 'package:informes_ut5/models/sale.dart';
import 'package:informes_ut5/reports/inventory_report.dart';
import 'package:informes_ut5/reports/report_fonts.dart';
import 'package:informes_ut5/reports/sales_report.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Genera los informes completos con los datos reales del proyecto.
/// Con la variable de entorno GUARDAR_PDF=1 deja los PDF en build/pdf_ejemplo/.
void main() {
  late ReportFonts fonts;
  late List<Sale> ventas;

  ByteData leer(String path) => ByteData.sublistView(File(path).readAsBytesSync());

  setUpAll(() async {
    await initializeDateFormatting('es_ES');
    fonts = ReportFonts.fromBytes(
      leer('assets/fonts/Roboto-Regular.ttf'),
      leer('assets/fonts/Roboto-Bold.ttf'),
    );
    ventas = Sale.listFromJson(jsonDecode(File('assets/data/ventas.json').readAsStringSync()));
  });

  Future<void> comprobar(String nombre, Future<Uint8List> pdf) async {
    final bytes = await pdf;
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    if (Platform.environment['GUARDAR_PDF'] == '1') {
      final file = File('build/pdf_ejemplo/$nombre')..createSync(recursive: true);
      file.writeAsBytesSync(bytes);
    }
  }

  test('assets/data/ventas.json se lee completo', () {
    expect(ventas, isNotEmpty);
  });

  test('genera los PDF del inventario', () async {
    await comprobar('informe_inventario.pdf',
        InventoryReport(fonts: fonts, products: kSampleProducts, filter: const InventoryFilter()).build());
    await comprobar('informe_inventario_stock_bajo.pdf',
        InventoryReport(fonts: fonts, products: kSampleProducts, filter: const InventoryFilter(onlyLowStock: true)).build());
    await comprobar('informe_inventario_tabla_base.pdf',
        InventoryReport(fonts: fonts, products: kSampleProducts, filter: const InventoryFilter(), useBaseTable: true).build());
    await comprobar('informe_inventario_vacio.pdf',
        InventoryReport(fonts: fonts, products: kSampleProducts, filter: const InventoryFilter(category: 'Monitores', onlyLowStock: true)).build());
  });

  test('genera el PDF de ventas con una sola categoría o sin ventas', () async {
    final unaCategoria = ventas.where((v) => v.category == 'Monitores').toList();
    await comprobar('informe_ventas_una_categoria.pdf', SalesReport(fonts: fonts, sales: unaCategoria).build());
    await comprobar(
      'informe_ventas_sin_datos.pdf',
      SalesReport(
        fonts: fonts,
        sales: ventas,
        period: DatePeriod(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 31)),
      ).build(),
    );
  });

  test('genera los PDF de ventas', () async {
    await comprobar('informe_ventas.pdf', SalesReport(fonts: fonts, sales: ventas).build());
    await comprobar(
      'informe_ventas_enero_2027.pdf',
      SalesReport(
        fonts: fonts,
        sales: ventas,
        period: DatePeriod(start: DateTime(2027, 1, 1), end: DateTime(2027, 1, 31)),
      ).build(),
    );
  });
}
