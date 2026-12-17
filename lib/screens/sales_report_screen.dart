import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../data/sales_repository.dart';
import '../logic/sales_summary.dart';
import '../models/sale.dart';
import '../reports/report_fonts_loader.dart';
import '../reports/sales_report.dart';
import '../widgets/report_preview.dart';

/// Pantalla del informe de ventas. Recibe el repositorio, así que no sabe si
/// los datos vienen de un JSON local o de una API.
class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key, required this.repository});

  final SalesRepository repository;

  @override
  State<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  late Future<List<Sale>> _salesFuture;
  DatePeriod? _period;

  @override
  void initState() {
    super.initState();
    _salesFuture = widget.repository.fetchSales();
  }

  void _retry() => setState(() => _salesFuture = widget.repository.fetchSales());

  Future<void> _pickPeriod(List<Sale> sales) async {
    final dates = sales.map((s) => s.date).toList()..sort();
    final first = dates.isEmpty ? DateTime(2020) : DateTime(dates.first.year - 1);
    final last = dates.isEmpty ? DateTime(2035) : DateTime(dates.last.year + 1, 12, 31);
    final initial = _period == null
        ? (dates.isEmpty ? null : DateTimeRange(start: dates.first, end: dates.last))
        : DateTimeRange(start: _period!.start, end: _period!.end);

    final range = await showDateRangePicker(
      context: context,
      locale: const Locale('es', 'ES'),
      firstDate: first,
      lastDate: last,
      initialDateRange: initial,
      helpText: 'Periodo del informe',
      saveText: 'Aplicar',
    );
    if (range != null) {
      setState(() => _period = DatePeriod(start: range.start, end: range.end));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informe de ventas')),
      body: FutureBuilder<List<Sale>>(
        future: _salesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const _Loading();
          }
          if (snapshot.hasError) {
            return _LoadError(error: snapshot.error!, onRetry: _retry);
          }
          return _buildContent(context, snapshot.data!);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Sale> sales) {
    final summary = SalesSummary.from(sales, period: _period);
    final countText = summary.isEmpty
        ? 'No hay ventas en el periodo elegido'
        : 'El informe incluye ${summary.lineCount} '
            '${summary.lineCount == 1 ? 'línea' : 'líneas'} de venta de '
            '${summary.categoryCount} ${summary.categoryCount == 1 ? 'categoría' : 'categorías'}. '
            'Total con IVA: ${Fmt.currency(summary.total)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => _pickPeriod(sales),
                icon: const Icon(Icons.date_range),
                label: const Text('Elegir periodo'),
              ),
              InputChip(
                avatar: const Icon(Icons.event_note, size: 18),
                label: Text('Periodo: ${SalesReport.describePeriod(_period)}'),
                onPressed: () => _pickPeriod(sales),
              ),
              TextButton.icon(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _period == null ? null : () => setState(() => _period = null),
                icon: const Icon(Icons.filter_alt_off),
                label: const Text('Quitar filtro'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Semantics(
            liveRegion: true,
            child: Text(countText, style: Theme.of(context).textTheme.titleSmall),
          ),
        ),
        Expanded(
          child: ReportPreview(
            key: ValueKey(_period),
            fileName: 'informe_ventas.pdf',
            reportName: 'informe de ventas',
            buildPdf: (format) async => SalesReport(
              fonts: await loadReportFonts(),
              sales: sales,
              period: _period,
            ).build(format),
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        label: 'Cargando ventas',
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [CircularProgressIndicator(), SizedBox(height: 12), Text('Cargando ventas…')],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off, size: 48, color: Theme.of(context).colorScheme.error),
              const SizedBox(height: 12),
              Text('No se pudieron cargar las ventas.', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text('$error', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
