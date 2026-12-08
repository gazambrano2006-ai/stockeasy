import 'package:drift/drift.dart';

/// Resultado de abrir la base local del navegador.
class ConexionLocal {
  const ConexionLocal({
    required this.ejecutor,
    required this.almacenamiento,
    required this.persistente,
  });

  /// Ejecutor de Drift que se entrega a `StockEasyDatabase`.
  final QueryExecutor ejecutor;

  /// Mecanismo que eligió Drift, por ejemplo OPFS o IndexedDB.
  final String almacenamiento;

  /// `false` si Drift solo pudo abrir la base en memoria.
  final bool persistente;
}
