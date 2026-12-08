# StockEasy — Contrato de datos

StockEasy **no tiene backend ni API REST**. La estructura del repositorio que pide el documento de indicaciones del proyecto final incluye `docs/api.md` «o esquema de datos», y este documento cubre ese caso. Describe la interfaz que separa la presentación de los datos (el contrato `InventarioRepository`) y el esquema SQLite que la implementa en Chrome. Todas las operaciones son asíncronas (`Future`) y se ejecutan en el navegador.

## 1. Contrato `InventarioRepository`

Definido en [`lib/repositories/inventario_repository.dart`](../lib/repositories/inventario_repository.dart). La aplicación usa [`SqliteInventarioRepository`](../lib/repositories/sqlite_inventario_repository.dart). Las pruebas de ViewModels y vistas usan [`RepositorioEnMemoria`](../test/support/repositorio_en_memoria.dart), que aplica las mismas reglas.

| Operación | Entrada | Resultado | Rechazos (`InventarioException.motivo`) | Requisitos |
| --- | --- | --- | --- | --- |
| `productosActivos()` | — | `List<Producto>` sin archivados, ordenada por nombre sin distinguir mayúsculas. | — | RF-04, RN-15 |
| `registrarProducto(producto)` | `Producto` creado con `Producto.registrar`, ya validado. | El producto guardado con `id`, stock 0 y activo. | — | RF-01, RN-01, RN-02, RN-05, RN-06 |
| `actualizarProducto(producto)` | `Producto` obtenido con `editar`. | El producto guardado. **El stock no se modifica** aunque el objeto traiga otro valor. | `productoNoEncontrado`, `productoArchivado` | RF-02, RN-03 |
| `archivarProducto(id)` | `int` | — | `stockPositivo`, `productoArchivado`, `productoNoEncontrado` | RF-03, RN-10 |
| `registrarMovimiento(productoId, tipo, cantidad)` | `int`, `TipoMovimiento` (`entrada` o `salida`), `int` mayor que 0. | El `Movimiento` guardado con fecha y hora UTC. | `CantidadInvalida`, `productoNoEncontrado`, `productoArchivado`, `stockInsuficiente`, `excedeRango`, `conflicto` | RF-07, RF-08, RN-04, RN-07, RN-12, RN-13, RN-16 |
| `historial({productoId})` | `int?` opcional | `List<Movimiento>` del más reciente al más antiguo. **Incluye productos archivados.** | — | RF-09, RN-11 |

Cada `MotivoRechazo` lleva el mensaje que muestra la interfaz, por ejemplo `stockInsuficiente` → «Stock insuficiente para registrar la salida.» (RNF-03).

### Modelos

| Modelo | Campos | Validación al construir desde texto |
| --- | --- | --- |
| [`Producto`](../lib/models/producto.dart) | `id?`, `nombre`, `categoria`, `costoCentavos`, `stockMinimo`, `stockActual`, `archivado`. Derivados: `tieneStockBajo` y `valorCentavos` (`BigInt`). | Recorta los extremos del nombre y la categoría y los exige. El costo debe ser mayor o igual a 0 con hasta dos decimales, con coma o punto. El mínimo debe ser un entero mayor o igual a 0. Los enteros no deben superar 2⁵³ − 1. `Producto.validar` informa todos los campos inválidos a la vez. |
| [`Movimiento`](../lib/models/movimiento.dart) | `id`, `productoId`, `productoNombre`, `productoArchivado`, `tipo`, `cantidad`, `fechaHora` (UTC). | `Movimiento.leerCantidad` exige un entero positivo que no supere 2⁵³ − 1. |

Los importes se guardan y se suman en **centavos enteros**. El valor total usa `BigInt` y se muestra con [`formatearUsd`](../lib/utils/formato.dart), por ejemplo `USD 1.234,56`.

## 2. Esquema SQLite (versión 1)

Lo crea [`StockEasyDatabase`](../lib/services/sqlite_service.dart) con Drift. Las restricciones repiten las reglas del modelo, así que la base rechaza datos inválidos aunque algún código se salte las validaciones de Dart. Las pruebas de integración lo comprueban con inserciones directas.

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY,
  nombre TEXT NOT NULL
    CHECK (typeof(nombre) = 'text' AND nombre <> '' AND nombre = trim(nombre)),
  categoria TEXT NOT NULL
    CHECK (typeof(categoria) = 'text' AND categoria <> '' AND categoria = trim(categoria)),
  costo_centavos INTEGER NOT NULL
    CHECK (typeof(costo_centavos) = 'integer' AND costo_centavos >= 0),
  stock_actual INTEGER NOT NULL DEFAULT 0
    CHECK (typeof(stock_actual) = 'integer' AND stock_actual >= 0),
  stock_minimo INTEGER NOT NULL
    CHECK (typeof(stock_minimo) = 'integer' AND stock_minimo >= 0),
  archivado INTEGER NOT NULL DEFAULT 0
    CHECK (typeof(archivado) = 'integer' AND archivado IN (0, 1)),
  CHECK (archivado = 0 OR stock_actual = 0)
);

CREATE TABLE movimientos (
  id INTEGER PRIMARY KEY,
  producto_id INTEGER NOT NULL REFERENCES productos (id) ON DELETE RESTRICT,
  tipo TEXT NOT NULL CHECK (tipo IN ('entrada', 'salida')),
  cantidad INTEGER NOT NULL CHECK (typeof(cantidad) = 'integer' AND cantidad > 0),
  fecha_hora TEXT NOT NULL CHECK (typeof(fecha_hora) = 'text')
);

CREATE INDEX movimientos_producto ON movimientos (producto_id);
```

`PRAGMA foreign_keys = ON` se ejecuta al abrir cada conexión. `fecha_hora` usa ISO 8601 en UTC, por ejemplo `2026-12-07T15:30:00.000Z`, y la vista la muestra en hora local con el formato `dd/MM/aaaa HH:mm`.

> Una prueba nos enseñó un detalle de SQLite. Con la afinidad `INTEGER`, el texto `'5'` se convierte al entero 5 **antes** de evaluar el `CHECK`, así que se guarda como entero. El `typeof` rechaza `1.5` y textos no numéricos como `'cinco'`. Ver la [bitácora](bitacora_ia.md), caso 4.

## 3. Consultas y transacciones

Todas las consultas pasan los valores como `Variable` de Drift (parámetros `?`). Ningún texto del usuario se concatena en el SQL.

**Registrar un movimiento** (una transacción):

1. `SELECT * FROM productos WHERE id = ?`. Si no existe se rechaza con `productoNoEncontrado`, y si está archivado con `productoArchivado`.
2. Si es una salida mayor que el stock se rechaza con `stockInsuficiente`. Si es una entrada que superaría 2⁵³ − 1 se rechaza con `excedeRango`.
3. `UPDATE productos SET stock_actual = ? WHERE id = ? AND archivado = 0 AND stock_actual = ?`. Si no cambió exactamente una fila se rechaza con `conflicto`.
4. `INSERT INTO movimientos (producto_id, tipo, cantidad, fecha_hora) VALUES (?, ?, ?, ?)`.

Cualquier excepción revierte la transacción completa (RN-13). Una prueba lo verifica con un trigger que hace fallar el `INSERT` y comprueba que el stock no cambió.

**Archivar:** `UPDATE productos SET archivado = 1 WHERE id = ? AND archivado = 0 AND stock_actual = 0`. Si no cambia ninguna fila, se consulta el producto para informar el motivo.

**Historial:** `movimientos JOIN productos` sin filtrar por `archivado`, ordenado por `fecha_hora DESC, id DESC`.

## 4. Almacenamiento en el navegador

[`abrirConexion()`](../lib/services/conexion_web.dart) abre la base `stockeasy` con `WasmDatabase.open`, usando `sqlite3.wasm` y `drift_worker.js` servidos desde el mismo origen. Drift elige el mejor mecanismo disponible y la app lo muestra al pie del inventario. En Chrome, con un servidor estático sin cabeceras COOP/COEP, Drift eligió **IndexedDB (`sharedIndexedDb`)**. Si solo pudiera usar memoria, la app muestra un aviso de que los datos no se conservarán.
