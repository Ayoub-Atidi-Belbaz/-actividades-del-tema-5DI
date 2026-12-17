import 'package:flutter/material.dart';

import '../data/sales_repository.dart';
import 'inventory_report_screen.dart';
import 'sales_report_screen.dart';

/// Menú de informes: punto de entrada a los dos informes.
class ReportsMenuScreen extends StatelessWidget {
  const ReportsMenuScreen({super.key, required this.salesRepository});

  final SalesRepository salesRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Informes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Elige un informe para verlo, imprimirlo o guardarlo en PDF.',
              style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          _ReportTile(
            icon: Icons.inventory_2_outlined,
            title: 'Informe de inventario',
            subtitle: 'Productos por categoría, stock bajo y valor del almacén',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const InventoryReportScreen()),
            ),
          ),
          const SizedBox(height: 12),
          _ReportTile(
            icon: Icons.bar_chart,
            title: 'Informe de ventas por categoría',
            subtitle: 'Ventas de un periodo agrupadas, con gráfico y totales con IVA',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => SalesReportScreen(repository: salesRepository)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const _ReportTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minVerticalPadding: 16,
        leading: Icon(icon, size: 32),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
