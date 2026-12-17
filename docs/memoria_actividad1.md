---
title: "Memoria · Actividad 1. Informe de inventario con filtros y totales"
subtitle: "Desarrollo de interfaces (0488) · UT5 Informes · 2.º DAM"
author: "Ayoub Atidi Belbaz"
---

> Borrador. Revisa cada apartado, cambia lo que no hayas hecho igual y añade tus capturas.

# 1. Qué se ha hecho

He añadido a la aplicación un informe de inventario en PDF para una tienda de material informático. La pantalla tiene arriba los filtros (categoría y «Solo stock bajo») y debajo la vista previa del PDF, que se regenera cada vez que cambia un filtro. Desde ahí se puede imprimir y guardar o compartir el archivo como `informe_inventario.pdf`.

La fuente de datos es una lista en memoria de 42 productos (modelo `Product`: código, nombre, categoría, stock, precio unitario y stock mínimo) repartidos en 5 categorías. El informe no tiene ningún dato escrito a mano: todo sale de la lista y de la clase `InventorySummary`, que aplica el filtro y calcula los totales.

[Captura 1: pantalla con un filtro aplicado]

[Captura 2: PDF en la vista previa]

# 2. Decisiones de diseño del informe

- **Estructura.** Cabecera con título, línea del filtro aplicado y fecha y hora de generación; tabla de detalle; cuadro de resumen al final; pie con «Página X de Y». La cabecera y el pie los dibuja `pw.MultiPage` en todas las páginas. He puesto la línea del filtro dentro de la cabecera para que se vea en cada página.
- **Títulos repetidos.** Con todos los productos la tabla ocupa dos páginas. La fila de títulos se pasa en `headers`, y el paquete la marca como repetible, así que vuelve a salir arriba en la página 2.
- **Orden.** Los productos salen ordenados por categoría y código para que el listado sea estable y fácil de buscar.
- **Stock bajo.** Un producto tiene stock bajo cuando `stock < stockMínimo`. Esas filas van en rojo claro y debajo de la tabla hay una leyenda que lo explica, para no depender solo del color.
- **Sin datos.** Si ningún producto cumple el filtro (por ejemplo, *Monitores + Solo stock bajo*), el PDF muestra un mensaje en lugar de una tabla vacía.
- **Formato.** Los importes usan `NumberFormat.currency(locale: 'es_ES', symbol: '€')` (1.234,50 €) y las unidades llevan separador de miles. He incrustado la fuente Roboto porque las fuentes estándar del PDF no garantizan tildes, eñes ni el símbolo €.
- **Resumen.** Número de productos, unidades totales, productos con stock bajo y valor total del inventario. Con todos los productos sale 42 productos, 586 unidades, 8 con stock bajo y 69.143,87 €.

# 3. Cambios en el código del informe (requisito 5)

Partí de la tabla tal como viene en la documentación del paquete `pdf`, que está en `inventory_table_base.dart`: `pw.TableHelper.fromTextArray` con la primera fila de `data` como títulos y los números convertidos con `toString()`. En la app se puede ver con el interruptor «Ver tabla base».

Al generarla vi tres problemas: los importes salían como `1874.7499999999998` por los decimales en coma flotante, todas las columnas estaban alineadas a la izquierda y no había forma de ver qué productos estaban bajo mínimos.

En la versión modificada (`buildInventoryTable` en `inventory_report.dart`) cambié:

1. **Formato de moneda.** Precio y valor pasan por `Fmt.currency`, que redondea a dos decimales y pone el formato español. Stock y mínimo usan separador de miles.
2. **Alineación.** Con `cellAlignments` y `headerAlignments` las columnas numéricas (stock, mínimo, precio y valor) van a la derecha, para que las cifras se comparen bien en vertical.
3. **Resaltado.** Con `cellDecoration` las celdas de los productos con stock bajo llevan fondo rojo claro. Ese callback recibe `rowNum`, que empieza en 1 porque la fila 0 es la de títulos, por eso uso `products[rowNum - 1]`.
4. **Legibilidad.** Títulos en `headers` con fondo azul y letra blanca, filas alternas en gris muy claro, bordes finos y anchos de columna fijos para los números y flexibles para el nombre.

# 4. Problemas encontrados

- **Decimales.** La tabla base mostraba errores de coma flotante. Lo resolví formateando al mostrar y calculando el valor total redondeado a céntimos.
- **Versión de intl.** Al añadir `flutter_localizations` puede chocar la versión de `intl`. Dejé `intl: any` en el `pubspec.yaml` para que pub use la que pide Flutter.
- **Fechas en español.** `DateFormat` con `es_ES` falla si no se llama antes a `initializeDateFormatting('es_ES')`; lo hago en `main()`.
- **Comprobar la repetición de títulos.** Con pocos productos la tabla cabía en una página y no se veía si los títulos se repetían. Amplié la lista hasta 42 productos para que pase a una segunda página.
- **Accesibilidad.** Los iconos de la barra de PdfPreview no tienen texto, así que la oculté (`useActions: false`) y puse botones con etiqueta visible («Imprimir» y «Guardar o compartir») de al menos 48 px de alto. Un texto con `Semantics(liveRegion: true)` anuncia al lector de pantalla cuántos productos aparecen.

# 5. Entregables

- Repositorio: [enlace]
- PDF sin filtros: `informe_inventario.pdf`
- PDF con «Solo stock bajo»: `informe_inventario_stock_bajo.pdf` (8 productos, 6.298,69 €)
