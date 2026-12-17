import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/formatters.dart';
import '../logic/inventory_summary.dart';
import '../models/product.dart';
import 'inventory_table_base.dart';
import 'report_styles.dart';
import 'report_template.dart';

/// Informe de inventario (actividad 1), construido sobre [ReportTemplate].
class InventoryReport extends ReportTemplate {
  InventoryReport({
    required super.fonts,
    required List<Product> products,
    required this.filter,
    this.useBaseTable = false,
    super.generatedAt,
  }) : summary = InventorySummary.from(products, filter);

  final InventoryFilter filter;
  final InventorySummary summary;

  /// Si es true se dibuja la tabla base (sin modificar) para compararla.
  final bool useBaseTable;

  @override
  String get title => 'Informe de inventario';

  @override
  String get subtitle => 'Filtro aplicado: ${filter.description}';

  @override
  List<pw.Widget> buildContent(pw.Context context) {
    if (summary.isEmpty) {
      return [
        messageBox(
          'Ningún producto cumple el filtro seleccionado '
          '(${filter.description}). Prueba con otra categoría o desactiva «Solo stock bajo».',
        ),
      ];
    }
    return [
      sectionTitle('Detalle de productos (${Fmt.integer(summary.productCount)})'),
      useBaseTable
          ? buildInventoryTableBase(context, summary.products)
          : buildInventoryTable(context, summary.products),
      if (!useBaseTable) _legend(),
      pw.SizedBox(height: 14),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: summaryBox('Resumen del inventario', [
          ('Número de productos', Fmt.integer(summary.productCount)),
          ('Unidades totales', Fmt.integer(summary.totalUnits)),
          ('Productos con stock bajo', Fmt.integer(summary.lowStockCount)),
          ('Valor total del inventario', Fmt.currency(summary.totalValue)),
        ], highlightLast: true),
      ),
    ];
  }

  pw.Widget _legend() => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 5),
        child: pw.Row(children: [
          pw.Container(
            width: 10,
            height: 10,
            decoration: pw.BoxDecoration(color: ReportColors.lowStock, border: pw.Border.all(color: ReportColors.border, width: 0.5)),
          ),
          pw.SizedBox(width: 5),
          pw.Text('Fila en rojo claro: stock por debajo del mínimo.',
              style: pw.TextStyle(fontSize: 8, color: ReportColors.muted)),
        ]),
      );
}

/// VERSIÓN MODIFICADA de la tabla (requisito 5). Parte de la versión base
/// (inventory_table_base.dart) y cambia:
///  1. `headers` aparte de `data`: la fila de títulos se marca como repetible
///     y se repite si la tabla salta de página.
///  2. `cellDecoration`: fondo rojo claro en las filas con stock bajo.
///  3. `cellAlignments`/`headerAlignments`: columnas numéricas a la derecha.
///  4. Importes con formato de moneda en español (1.234,50 €) y enteros con
///     separador de miles, en lugar de `toString()`.
///  5. Anchos de columna, colores de cabecera, filas alternas y bordes finos
///     para que se lea mejor.
pw.Widget buildInventoryTable(pw.Context context, List<Product> products) {
  const right = pw.Alignment.centerRight;
  const left = pw.Alignment.centerLeft;
  return pw.TableHelper.fromTextArray(
    context: context,
    headers: const ['Código', 'Producto', 'Categoría', 'Stock', 'Mín.', 'Precio unit.', 'Valor stock'],
    data: [
      for (final p in products)
        [
          p.code,
          p.name,
          p.category,
          Fmt.integer(p.stock),
          Fmt.integer(p.minStock),
          Fmt.currency(p.unitPrice),
          Fmt.currency(p.stockValue),
        ],
    ],
    headerStyle: const pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
    headerDecoration: pw.BoxDecoration(color: ReportColors.primary),
    cellStyle: const pw.TextStyle(fontSize: 8.5),
    cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 4),
    headerAlignments: const {0: left, 1: left, 2: left, 3: right, 4: right, 5: right, 6: right},
    cellAlignments: const {0: left, 1: left, 2: left, 3: right, 4: right, 5: right, 6: right},
    columnWidths: const {
      0: pw.FixedColumnWidth(50),
      1: pw.FlexColumnWidth(3.2),
      2: pw.FlexColumnWidth(1.6),
      3: pw.FixedColumnWidth(34),
      4: pw.FixedColumnWidth(30),
      5: pw.FixedColumnWidth(62),
      6: pw.FixedColumnWidth(68),
    },
    oddRowDecoration: pw.BoxDecoration(color: ReportColors.zebra),
    // rowNum empieza en 1 porque la fila 0 es la de títulos (headers).
    cellDecoration: (index, data, rowNum) => products[rowNum - 1].isLowStock
        ? pw.BoxDecoration(color: ReportColors.lowStock)
        : const pw.BoxDecoration(),
    border: pw.TableBorder.all(color: ReportColors.border, width: 0.5),
  );
}
