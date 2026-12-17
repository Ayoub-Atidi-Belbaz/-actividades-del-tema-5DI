import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import 'report_fonts.dart';

ReportFonts? _cache;

/// Carga Roboto desde assets/fonts/. Si las fuentes no están, prueba a
/// descargarlas con PdfGoogleFonts (necesita conexión) y, si tampoco puede,
/// usa Helvetica para que el informe se genere igualmente.
Future<ReportFonts> loadReportFonts() async {
  if (_cache != null) return _cache!;
  try {
    _cache = ReportFonts.fromBytes(
      await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
      await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
    );
  } catch (error) {
    debugPrint('No se encontró Roboto en assets/fonts ($error). Uso PdfGoogleFonts.');
    try {
      _cache = ReportFonts(
        regular: await PdfGoogleFonts.robotoRegular(),
        bold: await PdfGoogleFonts.robotoBold(),
      );
    } catch (error) {
      debugPrint('Tampoco se pudo descargar Roboto ($error). Uso Helvetica.');
      _cache = ReportFonts.standard();
    }
  }
  return _cache!;
}
