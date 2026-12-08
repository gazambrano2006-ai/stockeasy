import 'package:drift/drift.dart';

/// Base SQLite de StockEasy abierta mediante Drift.
///
/// El esquema se escribe en SQL para expresar con `CHECK` las mismas reglas
/// del modelo. Así la base rechaza datos inválidos aunque algún código se
/// salte las validaciones de Dart. Todas las consultas del repositorio pasan
/// los valores como variables de Drift, nunca concatenados en el SQL.
///
/// En Chrome el ejecutor proviene de `abrirConexion()` (SQLite WebAssembly y
/// worker de Drift). En las pruebas se usa `NativeDatabase.memory()`.
class StockEasyDatabase extends GeneratedDatabase {
  StockEasyDatabase(super.executor);

  /// Sentencias que crean la versión 1 del esquema.
  static const esquema = [
    '''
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
    )''',
    '''
    CREATE TABLE movimientos (
      id INTEGER PRIMARY KEY,
      producto_id INTEGER NOT NULL
        REFERENCES productos (id) ON DELETE RESTRICT,
      tipo TEXT NOT NULL CHECK (tipo IN ('entrada', 'salida')),
      cantidad INTEGER NOT NULL
        CHECK (typeof(cantidad) = 'integer' AND cantidad > 0),
      fecha_hora TEXT NOT NULL CHECK (typeof(fecha_hora) = 'text')
    )''',
    'CREATE INDEX movimientos_producto ON movimientos (producto_id)',
  ];

  @override
  Iterable<TableInfo<Table, dynamic>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      for (final sentencia in esquema) {
        await customStatement(sentencia);
      }
    },
    // SQLite desactiva las claves foráneas por defecto en cada conexión.
    beforeOpen: (detalles) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
