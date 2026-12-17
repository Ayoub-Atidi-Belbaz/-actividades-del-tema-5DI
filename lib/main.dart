import 'package:flutter/widgets.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app.dart';
import 'data/asset_sales_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Datos de fechas en español antes de usar DateFormat con es_ES.
  Intl.defaultLocale = 'es_ES';
  await initializeDateFormatting('es_ES');

  // Para usar una API real bastaría con pasar aquí otra implementación
  // de SalesRepository (por ejemplo HttpSalesRepository).
  runApp(InformesApp(salesRepository: AssetSalesRepository()));
}
