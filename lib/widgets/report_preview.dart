import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';

/// Función que genera los bytes del PDF para un formato de página.
typedef ReportBuilder = Future<Uint8List> Function(PdfPageFormat format);

/// Vista previa incrustada del informe con botones accesibles.
///
/// Usa [PdfPreview] del paquete printing para dibujar las páginas, pero en
/// lugar de su barra de iconos (sin texto) muestra botones con etiqueta
/// visible y de al menos 48 px de alto: «Imprimir» y «Guardar o compartir».
class ReportPreview extends StatelessWidget {
  const ReportPreview({
    super.key,
    required this.buildPdf,
    required this.fileName,
    required this.reportName,
  });

  final ReportBuilder buildPdf;

  /// Nombre del archivo al guardar o compartir, p. ej. informe_inventario.pdf.
  final String fileName;

  /// Nombre legible para mensajes y lector de pantalla.
  final String reportName;

  Future<void> _print(BuildContext context) async {
    try {
      await Printing.layoutPdf(onLayout: buildPdf, name: fileName, format: PdfPageFormat.a4);
    } catch (error) {
      if (context.mounted) _showError(context, 'No se pudo imprimir: $error');
    }
  }

  /// En Windows, macOS y Linux abre «Guardar como» con el nombre [fileName];
  /// en la web descarga el archivo; en Android e iOS abre el menú de
  /// compartir del sistema, que incluye «Guardar en Archivos».
  Future<void> _saveOrShare(BuildContext context) async {
    try {
      final bytes = await buildPdf(PdfPageFormat.a4);
      await Printing.sharePdf(bytes: bytes, filename: fileName, subject: reportName);
    } catch (error) {
      if (context.mounted) _showError(context, 'No se pudo guardar el PDF: $error');
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ButtonStyle(minimumSize: WidgetStateProperty.all(const Size(48, 48)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              FilledButton.icon(
                style: buttonStyle,
                onPressed: () => _print(context),
                icon: const Icon(Icons.print),
                label: const Text('Imprimir'),
              ),
              OutlinedButton.icon(
                style: buttonStyle,
                onPressed: () => _saveOrShare(context),
                icon: const Icon(Icons.save_alt),
                label: Text('Guardar o compartir ($fileName)'),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Semantics(
            label: 'Vista previa del $reportName en PDF',
            child: PdfPreview(
              build: buildPdf,
              pdfFileName: fileName,
              useActions: false,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              initialPageFormat: PdfPageFormat.a4,
              loadingWidget: const _LoadingPdf(),
              onError: (context, error) => _PdfError(error: error),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingPdf extends StatelessWidget {
  const _LoadingPdf();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      label: 'Generando el informe',
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 12),
          Text('Generando el informe…'),
        ],
      ),
    );
  }
}

class _PdfError extends StatelessWidget {
  const _PdfError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: color, size: 40),
            const SizedBox(height: 8),
            Text('No se pudo generar el PDF.\n$error', textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
