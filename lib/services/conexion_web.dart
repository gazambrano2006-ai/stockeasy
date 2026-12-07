import 'dart:js_interop';

import 'package:drift/wasm.dart';
import 'package:web/web.dart' as web;

import 'conexion_local.dart';

/// Abre `stockeasy` con SQLite WebAssembly y el worker de Drift.
///
/// Ambos archivos están en `web/` y se sirven desde el mismo origen que la
/// aplicación, así que no se descargan de internet. Drift elige el mejor
/// almacenamiento disponible: OPFS o IndexedDB.
Future<ConexionLocal> abrirConexion() async {
  // Pide a Chrome que no desaloje los datos del sitio por falta de espacio.
  // Si lo niega, la base sigue funcionando con almacenamiento normal.
  try {
    await web.window.navigator.storage.persist().toDart;
  } catch (_) {}

  final resultado = await WasmDatabase.open(
    databaseName: 'stockeasy',
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
  final modo = resultado.chosenImplementation;
  return ConexionLocal(
    ejecutor: resultado.resolvedExecutor,
    almacenamiento: switch (modo) {
      WasmStorageImplementation.opfsShared ||
      WasmStorageImplementation.opfsLocks => 'OPFS (${modo.name})',
      WasmStorageImplementation.sharedIndexedDb ||
      WasmStorageImplementation.unsafeIndexedDb => 'IndexedDB (${modo.name})',
      WasmStorageImplementation.inMemory => 'memoria',
    },
    persistente: modo != WasmStorageImplementation.inMemory,
  );
}
