import 'package:pdf/widgets.dart' as pw;

import '../models/product.dart';

/// VERSIÓN BASE de la tabla del inventario (requisito 5 de la actividad 1).
///
/// Es la tabla tal como aparece en la documentación del paquete pdf:
/// `pw.TableHelper.fromTextArray` con la primera fila de `data` como títulos.
/// Se deja en el proyecto para poder compararla con la versión modificada
/// (`buildInventoryTable` en inventory_report.dart) y se puede ver en la app
/// con el interruptor «Ver tabla base».
///
/// Limitaciones que se corrigen en la versión modificada:
///  - los números salen sin formato (549.0 en lugar de 549,00 €);
///  - todo está alineado igual, también las columnas numéricas;
///  - no se distinguen las filas con stock bajo.
pw.Widget buildInventoryTableBase(pw.Context context, List<Product> products) {
  return pw.TableHelper.fromTextArray(
    context: context,
    data: <List<String>>[
      <String>['Código', 'Producto', 'Categoría', 'Stock', 'Mín.', 'Precio', 'Valor'],
      for (final p in products)
        <String>[
          p.code,
          p.name,
          p.category,
          '${p.stock}',
          '${p.minStock}',
          '${p.unitPrice}',
          '${p.stockValue}',
        ],
    ],
  );
}
