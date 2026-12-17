/// Línea de venta (actividad 2). Dart puro: no depende de Flutter.
class Sale {
  const Sale({
    required this.id,
    required this.date,
    required this.customer,
    required this.product,
    required this.category,
    required this.units,
    required this.unitPrice,
  });

  final String id;
  final DateTime date;
  final String customer;
  final String product;
  final String category;
  final int units;

  /// Precio unitario sin IVA.
  final double unitPrice;

  /// Importe de la línea sin IVA (unidades × precio).
  double get amount => units * unitPrice;

  /// Crea una venta a partir del JSON de la API (o de assets/data/ventas.json).
  ///
  /// Es tolerante con el formato para no romperse si el JSON del profesor
  /// usa otros nombres: acepta claves en español o en inglés, números como
  /// texto ("12,50") y fechas ISO o dd/MM/yyyy. Si falta un dato obligatorio
  /// lanza un [FormatException] que indica qué campo falla.
  factory Sale.fromJson(Map<String, dynamic> json) {
    Object? pick(List<String> keys) {
      for (final key in keys) {
        if (json.containsKey(key) && json[key] != null) return json[key];
      }
      return null;
    }

    T required<T>(String field, List<String> keys, T? Function(Object) parse) {
      final raw = pick(keys);
      if (raw == null) {
        throw FormatException('Venta sin el campo "$field" (claves: $keys)', json);
      }
      final value = parse(raw);
      if (value == null) {
        throw FormatException('Valor no válido en "$field": $raw', json);
      }
      return value;
    }

    final date = required('fecha', const ['fecha', 'date', 'fechaVenta', 'fecha_venta'], _parseDate);
    final units = required('unidades', const ['unidades', 'cantidad', 'units', 'quantity'], _parseInt);
    final price = required('precio', const ['precioUnitario', 'precio_unitario', 'precio', 'unitPrice', 'price'], _parseDouble);
    final category = required('categoría', const ['categoria', 'categoría', 'category'], _parseText);
    final product = required('producto', const ['producto', 'product', 'articulo', 'nombre'], _parseText);
    final customer = (pick(const ['cliente', 'customer', 'client']) ?? 'Sin cliente').toString().trim();
    final id = (pick(const ['id', 'codigo', 'code']) ?? '${date.toIso8601String()}-$product').toString();

    if (units < 0 || price < 0) {
      throw FormatException('Unidades o precio negativos en la venta $id', json);
    }

    return Sale(
      id: id,
      date: date,
      customer: customer.isEmpty ? 'Sin cliente' : customer,
      product: product,
      category: category,
      units: units,
      unitPrice: price,
    );
  }

  /// Convierte una lista JSON en ventas. Acepta una lista en la raíz o un
  /// objeto con la lista en "ventas", "sales", "data" o "items".
  static List<Sale> listFromJson(Object? decoded) {
    List<dynamic>? list;
    if (decoded is List) {
      list = decoded;
    } else if (decoded is Map<String, dynamic>) {
      for (final key in const ['ventas', 'sales', 'data', 'items']) {
        if (decoded[key] is List) {
          list = decoded[key] as List<dynamic>;
          break;
        }
      }
    }
    if (list == null) {
      throw const FormatException('El JSON no contiene una lista de ventas');
    }
    return [
      for (final item in list) Sale.fromJson(Map<String, dynamic>.from(item as Map)),
    ];
  }

  static String? _parseText(Object raw) {
    final text = raw.toString().trim();
    return text.isEmpty ? null : text;
  }

  static int? _parseInt(Object raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.round();
    return int.tryParse(raw.toString().trim());
  }

  static double? _parseDouble(Object raw) {
    if (raw is num) return raw.toDouble();
    var text = raw.toString().trim().replaceAll('€', '').replaceAll(' ', '');
    // "1.234,50" -> "1234.50"; "12,5" -> "12.5"
    if (text.contains(',')) {
      text = text.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(text);
  }

  static DateTime? _parseDate(Object raw) {
    final text = raw.toString().trim();
    final iso = DateTime.tryParse(text);
    if (iso != null) return iso.isUtc ? iso.toLocal() : iso;
    // dd/MM/yyyy o dd/MM/yyyy HH:mm
    final match = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})(?:[ T](\d{1,2}):(\d{2}))?$')
        .firstMatch(text);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(3)!),
      int.parse(match.group(2)!),
      int.parse(match.group(1)!),
      int.parse(match.group(4) ?? '0'),
      int.parse(match.group(5) ?? '0'),
    );
  }

  @override
  String toString() => 'Sale($id, $date, $category, $units × $unitPrice)';
}
