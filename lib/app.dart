import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/sales_repository.dart';
import 'screens/reports_menu_screen.dart';

class InformesApp extends StatelessWidget {
  const InformesApp({super.key, required this.salesRepository});

  /// Fuente de ventas que se inyecta en la pantalla del informe de ventas.
  final SalesRepository salesRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Informes UT5',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F4E79)),
        useMaterial3: true,
      ),
      // Español para textos de Material y para el selector de fechas.
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: ReportsMenuScreen(salesRepository: salesRepository),
    );
  }
}
