# Data Warehouse ClassicModels · Proyecto Final de Data Warehousing

Data warehouse de **ventas y cobranzas** de ClassicModels, construido con la **metodología Kimball**.

- **Fuente:** base OLTP `classicmodels` (MySQL / MariaDB en XAMPP), con datos de 2003 a 2005.
- **Data warehouse:** `dw_classicmodels`, modelo estrella con 2 tablas de hecho y 6 dimensiones.
- **ETL:** Talend Open Studio for Data Integration 8 (proyecto `DW_CLASSICMODELS`).
- **Herramienta de exploración:** Power BI Desktop (4 páginas que responden 9 preguntas del negocio).

**Integrantes:** [Jhosep Dilan Rocabado Peña]

## Contenido del repositorio

| Archivo | Contenido |
| --- | --- |
| `dw_classicmodels.sql` | Script DDL del modelo físico (crea la base `dw_classicmodels` y sus 8 tablas) |
| `DW_CLASSICMODELS.zip` | Proyecto de Talend exportado (metadata y 8 jobs) |
| `tiempo.csv` | Archivo fuente de la dimensión Tiempo (1.096 días, 2003-2005) |
| `Herramienta de Exploracion.pbix` | Tablero de Power BI |
| `Informe_Final.pdf` | Documento del proyecto |
| `Presentacion.pdf` | Diapositivas de la exposición |

## Modelo

| Tipo | Tablas |
| --- | --- |
| Hechos | `fact_venta` (grano: línea de pedido), `fact_pago` (grano: un pago) |
| Dimensiones | `dim_tiempo`, `dim_cliente`, `dim_producto`, `dim_empleado`, `dim_oficina`, `dim_estado_pedido` |

Las dimensiones Tiempo, Cliente, Empleado y Oficina son **conformadas**: las comparten los dos hechos.

## Cómo reproducir el proyecto

1. **Fuente:** en XAMPP, encender MySQL. Descargar el script `mysqlsampledatabase.sql` desde [MySQLTutorial.org](https://www.mysqltutorial.org/getting-started-with-mysql/mysql-sample-database/) y ejecutarlo en MySQL Workbench. Se crea la base `classicmodels`.
2. **Data warehouse:** ejecutar `dw_classicmodels.sql` en MySQL Workbench. Se crea `dw_classicmodels` vacía.
3. **ETL:** en Talend, importar `DW_CLASSICMODELS.zip` (Importar proyecto existente). Revisar en la metadata las conexiones `fuente` y `datamart` (localhost:3306, usuario `root`) y la ruta de `tiempo.csv`. Ejecutar los jobs en este orden:
   1. DIM_TIEMPO
   2. DIM_CLIENTE
   3. DIM_PRODUCTO
   4. DIM_EMPLEADO
   5. DIM_OFICINA
   6. DIM_ESTADO_PEDIDO
   7. FAC_VENTA
   8. FAC_PAGO
4. **Validación:** en Workbench, las filas y los totales del DW deben coincidir con la fuente.

   | Hecho | Filas | Total |
   | --- | --- | --- |
   | fact_venta | 2.996 | $9.604.190,61 |
   | fact_pago | 273 | $8.853.839,23 |

5. **Power BI:** abrir `Herramienta de Exploracion.pbix`. Requiere **MySQL Connector/NET 8.0.28** para conectarse a MySQL. Si pide actualizar, usar servidor `localhost`, base `dw_classicmodels` y usuario `root`.

## Preguntas que responde el tablero

| Página | Preguntas |
| --- | --- |
| 1. Resumen | P1 ventas por periodo · P7 cobros por periodo |
| 2. Productos y Pedidos | P2 productos y líneas más vendidos · P5 margen · P6 pedidos cancelados o en disputa |
| 3. Clientes y Países | P3 clientes y países que más compran · P8 clientes y países que más pagan |
| 4. Fuerza de Ventas | P4 vendedores y oficinas que más venden · P9 cobros por vendedor y oficina |
