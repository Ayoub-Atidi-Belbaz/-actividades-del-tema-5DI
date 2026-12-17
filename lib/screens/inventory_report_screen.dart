import 'package:flutter/material.dart';

import '../data/sample_products.dart';
import '../logic/inventory_summary.dart';
import '../models/product.dart';
import '../reports/inventory_report.dart';
import '../reports/report_fonts_loader.dart';
import '../widgets/report_preview.dart';

/// Pantalla del informe de inventario: filtros arriba y vista previa debajo.
class InventoryReportScreen extends StatefulWidget {
  const InventoryReportScreen({super.key, this.products = kSampleProducts});

  /// Fuente de datos del informe (por defecto, la lista en memoria).
  final List<Product> products;

  @override
  State<InventoryReportScreen> createState() => _InventoryReportScreenState();
}

class _InventoryReportScreenState extends State<InventoryReportScreen> {
  static const String _all = '__todas__';

  InventoryFilter _filter = const InventoryFilter();
  bool _useBaseTable = false;

  @override
  Widget build(BuildContext context) {
    final categories = categoriesOf(widget.products);
    final summary = InventorySummary.from(widget.products, _filter);
    final countText = summary.isEmpty
        ? 'Ningún producto cumple el filtro'
        : 'El informe muestra ${summary.productCount} '
            '${summary.productCount == 1 ? 'producto' : 'productos'}'
            ' (${summary.lowStockCount} con stock bajo)';

    return Scaffold(
      appBar: AppBar(title: const Text('Informe de inventario')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Wrap(
              spacing: 16,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                DropdownMenu<String>(
                  width: 260,
                  label: const Text('Categoría'),
                  leadingIcon: const Icon(Icons.category_outlined),
                  initialSelection: _filter.category ?? _all,
                  dropdownMenuEntries: [
                    const DropdownMenuEntry(value: _all, label: 'Todas'),
                    for (final c in categories) DropdownMenuEntry(value: c, label: c),
                  ],
                  onSelected: (value) => setState(() {
                    _filter = value == null || value == _all
                        ? _filter.copyWith(clearCategory: true)
                        : _filter.copyWith(category: value);
                  }),
                ),
                SizedBox(
                  width: 260,
                  child: SwitchListTile(
                    title: const Text('Solo stock bajo'),
                    subtitle: const Text('Por debajo del mínimo'),
                    secondary: const Icon(Icons.warning_amber_outlined),
                    value: _filter.onlyLowStock,
                    onChanged: (value) => setState(() => _filter = _filter.copyWith(onlyLowStock: value)),
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: SwitchListTile(
                    title: const Text('Ver tabla base'),
                    subtitle: const Text('Versión inicial, sin modificar'),
                    secondary: const Icon(Icons.compare_outlined),
                    value: _useBaseTable,
                    onChanged: (value) => setState(() => _useBaseTable = value),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            // liveRegion: el lector de pantalla anuncia el cambio al filtrar.
            child: Semantics(
              liveRegion: true,
              child: Text(countText, style: Theme.of(context).textTheme.titleSmall),
            ),
          ),
          Expanded(
            child: ReportPreview(
              // La clave cambia con el filtro: la vista previa se regenera.
              key: ValueKey(Object.hash(_filter, _useBaseTable)),
              fileName: 'informe_inventario.pdf',
              reportName: 'informe de inventario',
              buildPdf: (format) async => InventoryReport(
                fonts: await loadReportFonts(),
                products: widget.products,
                filter: _filter,
                useBaseTable: _useBaseTable,
              ).build(format),
            ),
          ),
        ],
      ),
    );
  }
}
