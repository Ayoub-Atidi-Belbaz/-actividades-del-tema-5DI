import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/formatters.dart';
import 'report_fonts.dart';
import 'report_styles.dart';

/// Plantilla común de los informes (patrón «método plantilla»).
///
/// Fija lo que comparten todos los informes: fuentes, márgenes, cabecera
/// (título, subtítulo y fecha de generación) y pie con «Página X de Y».
/// Cada informe concreto solo aporta [title], [subtitle] y [buildContent].
abstract class ReportTemplate {
  ReportTemplate({required this.fonts, DateTime? generatedAt})
      : generatedAt = generatedAt ?? DateTime.now();

  /// Márgenes de página comunes (en puntos: 72 pt = 2,54 cm).
  static const pw.EdgeInsets pageMargin = pw.EdgeInsets.fromLTRB(36, 30, 36, 28);

  /// Nombre que aparece en el pie y en los metadatos del PDF.
  static const String appName = 'InfoDAM · Tienda de material informático';

  final ReportFonts fonts;
  final DateTime generatedAt;

  /// Título del informe (cabecera de cada página).
  String get title;

  /// Subtítulo: filtro o periodo aplicado (cabecera de cada página).
  String get subtitle;

  /// Cuerpo del informe. MultiPage lo reparte entre las páginas que hagan falta.
  List<pw.Widget> buildContent(pw.Context context);

  /// Genera el PDF. [format] llega desde PdfPreview o desde la impresión.
  Future<Uint8List> build([PdfPageFormat format = PdfPageFormat.a4]) {
    final document = pw.Document(
      title: title,
      subject: subtitle,
      author: appName,
      creator: 'Módulo de informes (UT5)',
      theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
    );
    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: pageMargin,
        header: buildHeader,
        footer: buildFooter,
        build: buildContent,
      ),
    );
    return document.save();
  }

  /// Cabecera repetida en todas las páginas.
  pw.Widget buildHeader(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: ReportColors.primary, width: 1.5)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: ReportColors.primary),
                ),
                pw.SizedBox(height: 2),
                pw.Text(subtitle, style: const pw.TextStyle(fontSize: 9.5)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Generado el', style: pw.TextStyle(fontSize: 8, color: ReportColors.muted)),
              pw.Text(Fmt.dateTime(generatedAt), style: const pw.TextStyle(fontSize: 9.5)),
            ],
          ),
        ],
      ),
    );
  }

  /// Pie con numeración «Página X de Y».
  pw.Widget buildFooter(pw.Context context) {
    final style = pw.TextStyle(fontSize: 8, color: ReportColors.muted);
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 4),
      decoration: pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: ReportColors.border, width: 0.5))),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(appName, style: style),
          pw.Text('Página ${context.pageNumber} de ${context.pagesCount}', style: style),
        ],
      ),
    );
  }

  // ---- Piezas reutilizables por los informes concretos ----

  /// Título de sección dentro del cuerpo.
  pw.Widget sectionTitle(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 4, bottom: 6),
        child: pw.Text(text, style: pw.TextStyle(fontSize: 11.5, fontWeight: pw.FontWeight.bold, color: ReportColors.primary)),
      );

  /// Mensaje destacado (por ejemplo, cuando ningún dato cumple el filtro).
  pw.Widget messageBox(String text) => pw.Container(
        width: double.infinity,
        padding: const pw.EdgeInsets.all(14),
        decoration: pw.BoxDecoration(
          color: ReportColors.primaryLight,
          border: pw.Border.all(color: ReportColors.border),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
        ),
        child: pw.Text(text, style: const pw.TextStyle(fontSize: 11)),
      );

  /// Cuadro de resumen con pares etiqueta/valor. La última fila puede ir
  /// resaltada (por ejemplo, el total).
  pw.Widget summaryBox(String heading, List<(String, String)> rows, {bool highlightLast = false}) {
    return pw.Container(
      width: 260,
      decoration: pw.BoxDecoration(border: pw.Border.all(color: ReportColors.primary, width: 1)),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(
            color: ReportColors.primary,
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: pw.Text(heading, style: const pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10)),
          ),
          for (var i = 0; i < rows.length; i++)
            pw.Container(
              color: highlightLast && i == rows.length - 1 ? ReportColors.primaryLight : null,
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(rows[i].$1, style: const pw.TextStyle(fontSize: 9.5)),
                  pw.Text(
                    rows[i].$2,
                    style: pw.TextStyle(
                      fontSize: highlightLast && i == rows.length - 1 ? 11 : 9.5,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
