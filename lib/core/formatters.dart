import 'package:intl/intl.dart';

/// Formatos en español (es_ES) que comparten la app y los informes.
///
/// Antes de usar [date] o [dateTime] hay que llamar a
/// `initializeDateFormatting('es_ES')` (se hace en `main()` y en las pruebas).
class Fmt {
  Fmt._();

  static const String locale = 'es_ES';

  static final NumberFormat _currency =
      NumberFormat.currency(locale: locale, symbol: '€', decimalDigits: 2);
  static final NumberFormat _integer = NumberFormat.decimalPattern(locale);
  static final NumberFormat _compactCurrency =
      NumberFormat.currency(locale: locale, symbol: '€', decimalDigits: 0);

  /// 1234.5 -> "1.234,50 €"
  static String currency(num value) => _currency.format(value);

  /// 1234.5 -> "1.235 €" (para etiquetas del gráfico)
  static String currencyNoDecimals(num value) => _compactCurrency.format(value);

  /// 1234 -> "1.234"
  static String integer(num value) => _integer.format(value);

  /// 31/01/2027
  static String date(DateTime value) =>
      DateFormat('dd/MM/yyyy', locale).format(value);

  /// 31/01/2027 18:30
  static String dateTime(DateTime value) =>
      DateFormat('dd/MM/yyyy HH:mm', locale).format(value);
}
