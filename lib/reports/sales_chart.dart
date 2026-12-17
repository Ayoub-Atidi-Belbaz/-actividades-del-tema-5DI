import 'dart:math' as math;

import 'package:pdf/widgets.dart' as pw;

import '../core/formatters.dart';
import '../logic/nice_scale.dart';
import '../logic/sales_summary.dart';
import 'report_styles.dart';

/// Gráfico de barras del PDF con el importe (sin IVA) de cada categoría.
///
/// El eje Y usa valores redondos calculados con [niceTicks] (0, 2.000 €,
/// 4.000 €…) y el eje X lleva el nombre de cada categoría. Encima de cada
/// barra se escribe su importe.
pw.Widget buildCategoryBarChart(List<CategoryGroup> groups) {
  final maxAmount = groups.map((g) => g.amount).fold<double>(0, math.max);
  final ticks = niceTicks(maxAmount);
  final barWidth = math.min(46.0, 260.0 / math.max(groups.length, 1));
  const axisStyle = pw.TextStyle(fontSize: 8);

  return pw.Container(
    height: 220,
    padding: const pw.EdgeInsets.only(top: 6, right: 6),
    child: pw.Chart(
      grid: pw.CartesianGrid(
        xAxis: _categoryAxis(groups, axisStyle),
        yAxis: pw.FixedAxis<double>(
          ticks,
          format: (v) => Fmt.currencyNoDecimals(v),
          divisions: true,
          divisionsColor: ReportColors.border,
          divisionsWidth: 0.4,
          textStyle: axisStyle,
        ),
      ),
      datasets: [
        pw.BarDataSet(
          color: ReportColors.primary,
          width: barWidth,
          legend: 'Importe sin IVA',
          data: [
            for (var i = 0; i < groups.length; i++) pw.PointChartValue(i.toDouble(), groups[i].amount),
          ],
          valuePosition: pw.ValuePosition.top,
          buildValue: (context, value) => pw.Text(
            Fmt.currencyNoDecimals(value.y),
            style: const pw.TextStyle(fontSize: 7),
          ),
        ),
      ],
    ),
  );
}

/// Eje X con el nombre de cada categoría.
///
/// Con una sola categoría el eje tendría un único valor (mínimo = máximo) y
/// el paquete pdf dividiría entre cero; en ese caso se añaden dos posiciones
/// vacías a los lados para que la barra quede centrada.
pw.FixedAxis<int> _categoryAxis(List<CategoryGroup> groups, pw.TextStyle style) {
  if (groups.length == 1) {
    return pw.FixedAxis<int>(
      const [-1, 0, 1],
      format: (v) => v == 0 ? groups.first.category : '',
      textStyle: style,
    );
  }
  return pw.FixedAxis.fromStrings(
    [for (final g in groups) g.category],
    marginStart: 30,
    marginEnd: 30,
    ticks: true,
    textStyle: style,
  );
}
