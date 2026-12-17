// Lógica de cálculo del informe de ventas en Dart puro (sin Flutter), para
// poder probarla con flutter_test sin pantallas ni PDF.
import '../models/sale.dart';

/// Periodo de fechas inclusivo por días completos.
///
/// `DatePeriod(start: 1/1/2027, end: 31/1/2027)` incluye una venta del
/// 31/01/2027 a las 18:30 o a las 23:59:59: se compara con el inicio del día
/// siguiente al final, no con la medianoche del último día.
class DatePeriod {
  DatePeriod({required DateTime start, required DateTime end})
      : start = DateTime(start.year, start.month, start.day),
        end = DateTime(end.year, end.month, end.day) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('El final del periodo es anterior al inicio');
    }
  }

  final DateTime start;
  final DateTime end;

  /// Primer instante que ya queda fuera del periodo.
  DateTime get _endExclusive => DateTime(end.year, end.month, end.day + 1);

  bool contains(DateTime date) => !date.isBefore(start) && date.isBefore(_endExclusive);

  @override
  bool operator ==(Object other) => other is DatePeriod && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Grupo de ventas de una categoría con su subtotal.
class CategoryGroup {
  CategoryGroup(this.category, List<Sale> sales)
      : sales = List.unmodifiable(
          [...sales]..sort((a, b) {
              final byDate = a.date.compareTo(b.date);
              return byDate != 0 ? byDate : a.id.compareTo(b.id);
            }),
        ),
        amountCents = sales.fold(0, (sum, s) => sum + _cents(s.amount)),
        units = sales.fold(0, (sum, s) => sum + s.units);

  final String category;

  /// Líneas del grupo ordenadas por fecha.
  final List<Sale> sales;

  /// Importe en céntimos (entero) para no acumular errores de coma flotante.
  final int amountCents;
  final int units;

  int get lineCount => sales.length;
  double get amount => amountCents / 100;
}

/// Resumen del informe de ventas: filtro, agrupación y totales con IVA.
class SalesSummary {
  SalesSummary._({required this.groups, required this.vatRate, this.period});

  /// Filtra por [period] (si no es null), agrupa por categoría y ordena los
  /// grupos de mayor a menor importe (a igual importe, por nombre).
  factory SalesSummary.from(List<Sale> sales, {DatePeriod? period, double vatRate = 0.21}) {
    final byCategory = <String, List<Sale>>{};
    for (final sale in filterByPeriod(sales, period)) {
      byCategory.putIfAbsent(sale.category, () => []).add(sale);
    }
    final groups = [
      for (final entry in byCategory.entries) CategoryGroup(entry.key, entry.value),
    ]..sort((a, b) {
        final byAmount = b.amountCents.compareTo(a.amountCents);
        return byAmount != 0 ? byAmount : a.category.compareTo(b.category);
      });
    return SalesSummary._(groups: List.unmodifiable(groups), vatRate: vatRate, period: period);
  }

  /// Devuelve las ventas que entran en el periodo (todas si es null).
  static List<Sale> filterByPeriod(List<Sale> sales, DatePeriod? period) =>
      period == null ? List.of(sales) : sales.where((s) => period.contains(s.date)).toList();

  final List<CategoryGroup> groups;
  final double vatRate;
  final DatePeriod? period;

  bool get isEmpty => groups.isEmpty;
  int get categoryCount => groups.length;
  int get lineCount => groups.fold(0, (sum, g) => sum + g.lineCount);
  int get units => groups.fold(0, (sum, g) => sum + g.units);

  int get _baseCents => groups.fold(0, (sum, g) => sum + g.amountCents);
  int get _vatCents => (_baseCents * vatRate).round();

  /// Base imponible (suma de importes sin IVA).
  double get taxableBase => _baseCents / 100;

  /// Cuota de IVA redondeada al céntimo.
  double get vat => _vatCents / 100;

  /// Total con IVA.
  double get total => (_baseCents + _vatCents) / 100;
}

int _cents(double value) => (value * 100).round();
