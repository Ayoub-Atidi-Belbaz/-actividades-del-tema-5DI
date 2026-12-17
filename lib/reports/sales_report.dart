import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/formatters.dart';
import '../logic/sales_summary.dart';
import '../models/sale.dart';
import 'report_styles.dart';
import 'report_template.dart';
import 'sales_chart.dart';

/// Informe de ventas agrupado por categoría (actividad 2).
///
/// Solo aporta título, subtítulo (el periodo) y contenido; fuentes, márgenes,
/// cabecera y pie los pone [ReportTemplate].
class SalesReport extends ReportTemplate {
  SalesReport({
    required super.fonts,
    required List<Sale> sales,
    this.period,
    double vatRate = 0.21,
    super.generatedAt,
  }) : summary = SalesSummary.from(sales, period: period, vatRate: vatRate);

  final DatePeriod? period;
  final SalesSummary summary;

  @override
  String get title => 'Informe de ventas por categoría';

  @override
  String get subtitle => 'Periodo: ${describePeriod(period)}';

  /// Texto del periodo: «01/01/2027 – 31/01/2027 (ambos incluidos)».
  static String describePeriod(DatePeriod? period) => period == null
      ? 'todas las ventas'
      : '${Fmt.date(period.start)} – ${Fmt.date(period.end)} (ambos incluidos)';

  String get _vatLabel => 'IVA (${Fmt.integer((summary.vatRate * 100).round())} %)';

  @override
  List<pw.Widget> buildContent(pw.Context context) {
    if (summary.isEmpty) {
      return [messageBox('No hay ventas en el periodo seleccionado (${describePeriod(period)}).')];
    }
    return [
      sectionTitle('Importe por categoría (sin IVA)'),
      buildCategoryBarChart(summary.groups),
      pw.SizedBox(height: 10),
      sectionTitle('Detalle por categoría'),
      for (final group in summary.groups) ..._buildGroup(context, group),
      pw.SizedBox(height: 8),
      pw.Align(
        alignment: pw.Alignment.centerRight,
        child: summaryBox('Totales', [
          ('Categorías', Fmt.integer(summary.categoryCount)),
          ('Líneas de venta', Fmt.integer(summary.lineCount)),
          ('Unidades', Fmt.integer(summary.units)),
          ('Base imponible', Fmt.currency(summary.taxableBase)),
          (_vatLabel, Fmt.currency(summary.vat)),
          ('Total', Fmt.currency(summary.total)),
        ], highlightLast: true),
      ),
    ];
  }

  /// Cabecera del grupo + tabla de detalle + línea de subtotal.
  List<pw.Widget> _buildGroup(pw.Context context, CategoryGroup group) {
    const right = pw.Alignment.centerRight;
    const left = pw.Alignment.centerLeft;
    return [
      // Cabecera del grupo
      pw.Container(
        margin: const pw.EdgeInsets.only(top: 6),
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        color: ReportColors.primaryLight,
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(group.category, style: pw.TextStyle(fontSize: 10.5, fontWeight: pw.FontWeight.bold, color: ReportColors.primary)),
            pw.Text(Fmt.currency(group.amount), style: const pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
          ],
        ),
      ),
      // Detalle
      pw.TableHelper.fromTextArray(
        context: context,
        headers: const ['Fecha', 'Cliente', 'Producto', 'Uds.', 'Precio', 'Importe'],
        data: [
          for (final s in group.sales)
            [
              Fmt.dateTime(s.date),
              s.customer,
              s.product,
              Fmt.integer(s.units),
              Fmt.currency(s.unitPrice),
              Fmt.currency(s.amount),
            ],
        ],
        headerStyle: const pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
        headerDecoration: pw.BoxDecoration(color: ReportColors.subtotal),
        cellStyle: const pw.TextStyle(fontSize: 8),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 2.5),
        headerAlignments: const {0: left, 1: left, 2: left, 3: right, 4: right, 5: right},
        cellAlignments: const {0: left, 1: left, 2: left, 3: right, 4: right, 5: right},
        columnWidths: const {
          0: pw.FixedColumnWidth(80),
          1: pw.FlexColumnWidth(2),
          2: pw.FlexColumnWidth(2.6),
          3: pw.FixedColumnWidth(30),
          4: pw.FixedColumnWidth(58),
          5: pw.FixedColumnWidth(64),
        },
        oddRowDecoration: pw.BoxDecoration(color: ReportColors.zebra),
        border: pw.TableBorder(
          bottom: pw.BorderSide(color: ReportColors.border, width: 0.5),
          horizontalInside: pw.BorderSide(color: ReportColors.border, width: 0.3),
        ),
      ),
      // Subtotal
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: pw.BoxDecoration(
          border: pw.Border(top: pw.BorderSide(color: ReportColors.primary, width: 0.8)),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Text('Subtotal ${group.category}',
                  style: const pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold)),
            ),
            pw.Text(
              '${Fmt.integer(group.lineCount)} ${group.lineCount == 1 ? 'línea' : 'líneas'}'
              '  ·  ${Fmt.integer(group.units)} ${group.units == 1 ? 'unidad' : 'unidades'}'
              '  ·  ',
              style: const pw.TextStyle(fontSize: 8.5),
            ),
            pw.Text(Fmt.currency(group.amount),
                style: const pw.TextStyle(fontSize: 8.5, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
          ],
        ),
      ),
    ];
  }
}
