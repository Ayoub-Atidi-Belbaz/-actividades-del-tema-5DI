---
title: "Memoria · Actividad 2. Informe de ventas agrupado con gráfico"
subtitle: "Desarrollo de interfaces (0488) · UT5 Informes · 2.º DAM"
author: "Ayoub Atidi Belbaz"
---

> Borrador. Revisa cada apartado, cambia lo que no hayas hecho igual y añade tus capturas.

# 1. Estructura del informe

El informe de ventas por categoría tiene estas partes, en este orden:

1. **Cabecera** (en todas las páginas): título, periodo aplicado («Periodo: 01/01/2027 – 31/01/2027 (ambos incluidos)» o «todas las ventas») y fecha y hora de generación.
2. **Gráfico de barras** con el importe sin IVA de cada categoría. El eje Y usa valores redondos (0, 2.000 €, 4.000 €…) que calcula `niceTicks`, el eje X lleva el nombre de cada categoría y encima de cada barra aparece su importe.
3. **Grupos por categoría**, ordenados de mayor a menor importe. Cada grupo tiene una cabecera con la categoría y su importe, una tabla de detalle (fecha, cliente, producto, unidades, precio e importe) y una línea de subtotal con el número de líneas, las unidades y el importe. Si una tabla salta de página, su fila de títulos se repite.
4. **Cuadro de totales**: número de categorías, líneas, unidades, base imponible, IVA (21 %) y total.
5. **Pie** con «Página X de Y».

Si no hay ventas en el periodo elegido, el informe muestra un mensaje en lugar del gráfico y las tablas.

Con los datos de ejemplo, el informe de enero de 2027 da 5 categorías, 30 líneas, 113 unidades, 10.351,70 € de base, 2.173,86 € de IVA y 12.525,56 € de total.

[Captura 1: pantalla con un periodo elegido]

[Captura 2: PDF en la vista previa]

# 2. Fuente de datos desacoplada

- `Sale.fromJson` crea cada venta desde el JSON. Es tolerante con el formato: acepta claves en español o en inglés, números escritos como texto («12,50») y fechas ISO o `dd/MM/yyyy`. Si falta un campo obligatorio lanza una `FormatException` que dice qué campo falla.
- `SalesRepository` es una clase abstracta con un único método, `Future<List<Sale>> fetchSales()`.
- `AssetSalesRepository` la implementa leyendo `assets/data/ventas.json`, que simula la respuesta de la API.
- La pantalla `SalesReportScreen` recibe el repositorio en el constructor y el informe recibe la lista de ventas. Ninguno de los dos sabe de dónde vienen los datos.

# 3. Cómo funciona la plantilla

`ReportTemplate` es una clase abstracta que aplica el patrón «método plantilla». Su método `build()` hace siempre lo mismo: crea el `pw.Document` con las fuentes Roboto, fija el formato A4 y los márgenes, y añade un `pw.MultiPage` con la cabecera (título, subtítulo y fecha de generación) y el pie con la numeración. Para el contenido llama a tres miembros abstractos que cada informe concreto rellena:

- `title`: el título del informe.
- `subtitle`: el filtro o el periodo aplicado.
- `buildContent(context)`: la lista de widgets del cuerpo.

La plantilla también ofrece piezas comunes: título de sección, cuadro de mensaje y cuadro de resumen. Así los dos informes tienen el mismo aspecto sin repetir código.

**Refactorización del informe de la actividad 1.** *(Ajusta este párrafo a lo que muestre tu historial de commits.)* Antes `InventoryReport` montaba su propio documento con su cabecera y su pie. Ahora hereda de `ReportTemplate` y solo aporta el título, el subtítulo con el filtro y el contenido (tabla y resumen). Las fuentes, los márgenes, la cabecera y el pie salen de la plantilla, igual que en `SalesReport`.

# 4. Lógica de cálculo y pruebas

Toda la lógica está en Dart puro, en `sales_summary.dart`, sin depender de Flutter ni del PDF:

- `DatePeriod` representa un periodo por días completos. Para que sea inclusivo compara con el inicio del día siguiente al final: una venta del 31/01/2027 a las 18:30 entra en enero y una del 01/02/2027 a las 00:00 no.
- `SalesSummary.from()` filtra por periodo, agrupa por categoría, ordena los grupos y calcula los totales. Los importes se suman en céntimos (números enteros) para no acumular errores de coma flotante, y el IVA se redondea al céntimo.

Las pruebas con `flutter_test` cubren la agrupación y el orden, la base, el IVA y el total, el redondeo del IVA y el filtro en los dos extremos del periodo. Hay más pruebas para `Sale.fromJson`, los filtros del inventario, la escala del gráfico, la generación de los PDF y las pantallas: 21 en total, todas en verde.

[Captura 3: resultado de flutter test]

# 5. Cómo cambiaría a una API real

Solo habría que crear otra implementación del repositorio y pasarla en `main()`:

```dart
class HttpSalesRepository implements SalesRepository {
  HttpSalesRepository(this.baseUrl, {http.Client? client})
      : _client = client ?? http.Client();
  final String baseUrl;
  final http.Client _client;

  @override
  Future<List<Sale>> fetchSales() async {
    final res = await _client.get(Uri.parse('$baseUrl/ventas'));
    if (res.statusCode != 200) {
      throw Exception('Error ${res.statusCode} al pedir las ventas');
    }
    return Sale.listFromJson(jsonDecode(utf8.decode(res.bodyBytes)));
  }
}

// main.dart
runApp(InformesApp(salesRepository: HttpSalesRepository('https://mi-api.es')));
```

El informe, la plantilla y `SalesSummary` no cambian. Si la API pidiera el periodo como parámetro, añadiría un método `fetchSales({DatePeriod? period})` al contrato. La pantalla ya muestra un estado de carga y otro de error con un botón «Reintentar», que es lo que hace falta cuando los datos llegan por red.

# 6. Decisiones de accesibilidad

- **Etiquetas visibles.** «Elegir periodo», «Quitar filtro», «Imprimir» y «Guardar o compartir» son botones con texto, no solo iconos. Por eso desactivé la barra de iconos de PdfPreview (`useActions: false`) y puse mis propios botones.
- **Tamaño de toque.** Todos los botones tienen al menos 48 × 48 px (`minimumSize`), y los interruptores son `SwitchListTile`, que ocupan toda la fila.
- **Lector de pantalla.** Un texto con `Semantics(liveRegion: true)` anuncia el número de líneas y el total cada vez que cambia el periodo. Los estados de carga y de error también usan `liveRegion` y la vista previa tiene una etiqueta que dice qué informe es.
- **Idioma.** La app usa `Locale('es', 'ES')` con los delegados de `flutter_localizations`, así que el selector de fechas está en español.
- **Estado del filtro.** El periodo elegido se ve en un chip y en la cabecera del PDF. «Quitar filtro» queda desactivado cuando no hay filtro.
- **En el PDF.** Las cifras van alineadas a la derecha, los subtotales en negrita y el stock bajo del informe 1 se marca con color y con una leyenda, no solo con color. El documento lleva título y autor en sus metadatos.

# 7. Problemas encontrados

- **Gráfico con una sola categoría.** Si el periodo solo tenía ventas de una categoría, el eje X tenía un único valor y el paquete `pdf` dividía entre cero. Lo detecté con una prueba y lo resolví añadiendo dos posiciones vacías a los lados del eje.
- **Último día del periodo.** `showDateRangePicker` devuelve el final a las 00:00, por eso se perdían las ventas de ese día. Lo resolví comparando con el día siguiente.
- **Datos del profesor.** Como no tenía el `ventas.json` definitivo, hice uno de ejemplo y un `fromJson` que acepta varios nombres de campo.

# 8. Entregables

- Repositorio con la etiqueta `ut5-informes`: [enlace]
- PDF con todas las ventas: `informe_ventas.pdf`
- PDF de enero de 2027: `informe_ventas_enero_2027.pdf`
