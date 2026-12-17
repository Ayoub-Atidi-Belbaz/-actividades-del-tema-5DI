import '../models/product.dart';

/// Fuente de datos en memoria de la actividad 1: tienda de material
/// informático. 42 productos de 5 categorías (el enunciado pide al menos 10
/// de 3). Son suficientes para que el informe sin filtros ocupe dos páginas y
/// se vea cómo se repite la fila de títulos de la tabla.
const List<Product> kSampleProducts = [
  // Portátiles
  Product(code: 'POR-001', name: 'Portátil Lenovo IdeaPad 3 15"', category: 'Portátiles', stock: 12, unitPrice: 549.00, minStock: 5),
  Product(code: 'POR-002', name: 'Portátil HP Pavilion 14"', category: 'Portátiles', stock: 3, unitPrice: 699.90, minStock: 5),
  Product(code: 'POR-003', name: 'Portátil ASUS Vivobook 16"', category: 'Portátiles', stock: 8, unitPrice: 629.00, minStock: 4),
  Product(code: 'POR-004', name: 'Portátil Acer Aspire 5', category: 'Portátiles', stock: 2, unitPrice: 579.99, minStock: 4),
  Product(code: 'POR-005', name: 'Portátil MSI Gaming 15"', category: 'Portátiles', stock: 5, unitPrice: 1099.00, minStock: 2),
  Product(code: 'POR-006', name: 'Portátil Dell Latitude 14"', category: 'Portátiles', stock: 7, unitPrice: 899.00, minStock: 3),
  Product(code: 'POR-007', name: 'Chromebook Lenovo 11"', category: 'Portátiles', stock: 15, unitPrice: 249.00, minStock: 6),
  Product(code: 'POR-008', name: 'Portátil Apple MacBook Air 13"', category: 'Portátiles', stock: 4, unitPrice: 1199.00, minStock: 2),
  // Periféricos
  Product(code: 'PER-001', name: 'Ratón inalámbrico Logitech M185', category: 'Periféricos', stock: 48, unitPrice: 14.99, minStock: 20),
  Product(code: 'PER-002', name: 'Teclado mecánico Keychron K2', category: 'Periféricos', stock: 6, unitPrice: 89.00, minStock: 8),
  Product(code: 'PER-003', name: 'Webcam Logitech C920', category: 'Periféricos', stock: 14, unitPrice: 69.90, minStock: 6),
  Product(code: 'PER-004', name: 'Auriculares HyperX Cloud II', category: 'Periféricos', stock: 22, unitPrice: 79.99, minStock: 10),
  Product(code: 'PER-005', name: 'Alfombrilla XL gaming', category: 'Periféricos', stock: 35, unitPrice: 19.50, minStock: 15),
  Product(code: 'PER-006', name: 'Teclado y ratón Microsoft Desktop', category: 'Periféricos', stock: 9, unitPrice: 39.99, minStock: 10),
  Product(code: 'PER-007', name: 'Hub USB-C 7 en 1', category: 'Periféricos', stock: 27, unitPrice: 34.90, minStock: 12),
  Product(code: 'PER-008', name: 'Micrófono USB Blue Yeti', category: 'Periféricos', stock: 5, unitPrice: 129.00, minStock: 3),
  Product(code: 'PER-009', name: 'Impresora multifunción Epson', category: 'Periféricos', stock: 4, unitPrice: 159.00, minStock: 3),
  // Componentes
  Product(code: 'COM-001', name: 'Memoria RAM 16 GB DDR4', category: 'Componentes', stock: 40, unitPrice: 42.50, minStock: 15),
  Product(code: 'COM-002', name: 'Memoria RAM 32 GB DDR5', category: 'Componentes', stock: 11, unitPrice: 109.90, minStock: 8),
  Product(code: 'COM-003', name: 'SSD NVMe 1 TB Samsung 980', category: 'Componentes', stock: 25, unitPrice: 74.99, minStock: 10),
  Product(code: 'COM-004', name: 'Tarjeta gráfica RTX 4060', category: 'Componentes', stock: 3, unitPrice: 319.00, minStock: 4),
  Product(code: 'COM-005', name: 'Procesador AMD Ryzen 5 7600', category: 'Componentes', stock: 9, unitPrice: 199.00, minStock: 5),
  Product(code: 'COM-006', name: 'Placa base B650 ATX', category: 'Componentes', stock: 6, unitPrice: 169.90, minStock: 4),
  Product(code: 'COM-007', name: 'Fuente de alimentación 750 W', category: 'Componentes', stock: 13, unitPrice: 94.00, minStock: 6),
  Product(code: 'COM-008', name: 'Caja ATX con cristal templado', category: 'Componentes', stock: 1, unitPrice: 79.90, minStock: 3),
  Product(code: 'COM-009', name: 'Disipador por aire 120 mm', category: 'Componentes', stock: 18, unitPrice: 29.99, minStock: 8),
  // Monitores (ninguno con stock bajo: sirve para ver el mensaje de «sin datos»)
  Product(code: 'MON-001', name: 'Monitor LG 24" Full HD IPS', category: 'Monitores', stock: 16, unitPrice: 129.00, minStock: 6),
  Product(code: 'MON-002', name: 'Monitor Samsung 27" QHD', category: 'Monitores', stock: 7, unitPrice: 249.00, minStock: 5),
  Product(code: 'MON-003', name: 'Monitor gaming AOC 27" 165 Hz', category: 'Monitores', stock: 6, unitPrice: 219.90, minStock: 5),
  Product(code: 'MON-004', name: 'Monitor Dell 32" 4K', category: 'Monitores', stock: 3, unitPrice: 449.00, minStock: 2),
  Product(code: 'MON-005', name: 'Monitor portátil 15,6" USB-C', category: 'Monitores', stock: 10, unitPrice: 139.99, minStock: 4),
  Product(code: 'MON-006', name: 'Brazo de monitor doble', category: 'Monitores', stock: 12, unitPrice: 45.00, minStock: 5),
  Product(code: 'MON-007', name: 'Monitor BenQ 24" para diseño', category: 'Monitores', stock: 2, unitPrice: 329.00, minStock: 2),
  Product(code: 'MON-008', name: 'Monitor curvo MSI 34" UWQHD', category: 'Monitores', stock: 3, unitPrice: 399.00, minStock: 2),
  // Almacenamiento
  Product(code: 'ALM-001', name: 'Disco externo WD 2 TB', category: 'Almacenamiento', stock: 20, unitPrice: 69.00, minStock: 8),
  Product(code: 'ALM-002', name: 'Memoria USB 128 GB', category: 'Almacenamiento', stock: 60, unitPrice: 14.00, minStock: 25),
  Product(code: 'ALM-003', name: 'NAS Synology DS224+', category: 'Almacenamiento', stock: 2, unitPrice: 330.00, minStock: 3),
  Product(code: 'ALM-004', name: 'SSD externo Samsung T7 1 TB', category: 'Almacenamiento', stock: 11, unitPrice: 99.90, minStock: 6),
  Product(code: 'ALM-005', name: 'Disco duro interno 4 TB', category: 'Almacenamiento', stock: 9, unitPrice: 89.99, minStock: 5),
  Product(code: 'ALM-006', name: 'Tarjeta microSD 256 GB', category: 'Almacenamiento', stock: 18, unitPrice: 24.90, minStock: 20),
  Product(code: 'ALM-007', name: 'Caja externa para disco 2,5"', category: 'Almacenamiento', stock: 25, unitPrice: 12.50, minStock: 10),
  Product(code: 'ALM-008', name: 'Lector de tarjetas USB-C', category: 'Almacenamiento', stock: 30, unitPrice: 15.90, minStock: 10),
];

/// Categorías disponibles, en el orden en que aparecen en los datos.
List<String> categoriesOf(List<Product> products) {
  final seen = <String>{};
  return [for (final p in products) if (seen.add(p.category)) p.category];
}
