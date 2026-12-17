import 'package:pdf/pdf.dart';

/// Colores comunes de los informes.
class ReportColors {
  ReportColors._();

  static final PdfColor primary = PdfColor.fromHex('#1F4E79');
  static final PdfColor primaryLight = PdfColor.fromHex('#DCE6F1');
  static final PdfColor zebra = PdfColor.fromHex('#F5F8FC');
  static final PdfColor lowStock = PdfColor.fromHex('#FDE0E0'); // rojo claro
  static final PdfColor subtotal = PdfColor.fromHex('#EEF2F7');
  static final PdfColor border = PdfColor.fromHex('#B7C3D0');
  static final PdfColor muted = PdfColor.fromHex('#5F6B7A');
}
