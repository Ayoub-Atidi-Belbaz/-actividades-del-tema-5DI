import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

/// Fuentes que usa la plantilla de informes.
///
/// Las fuentes estándar del PDF (Helvetica) no garantizan tildes, eñes ni el
/// símbolo €, por eso se incrusta Roboto desde assets/fonts/.
class ReportFonts {
  const ReportFonts({required this.regular, required this.bold});

  /// Crea las fuentes a partir de los bytes de dos archivos .ttf.
  factory ReportFonts.fromBytes(ByteData regular, ByteData bold) =>
      ReportFonts(regular: pw.Font.ttf(regular), bold: pw.Font.ttf(bold));

  /// Último recurso si no se encuentran las fuentes (sin garantía de €).
  factory ReportFonts.standard() =>
      ReportFonts(regular: pw.Font.helvetica(), bold: pw.Font.helveticaBold());

  final pw.Font regular;
  final pw.Font bold;
}
