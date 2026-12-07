import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'app.dart';
import 'repositories/sqlite_inventario_repository.dart';
import 'services/conexion.dart';
import 'services/sqlite_service.dart';
import 'viewmodels/inventario_viewmodel.dart';

/// Punto de entrada: abre SQLite en el navegador, crea el repositorio y el
/// ViewModel de Inventario e inicia la aplicación.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Mantiene activo el árbol de accesibilidad de Flutter Web (RNF-04). Los
  // lectores de pantalla y las pruebas de extremo a extremo lo usan.
  SemanticsBinding.instance.ensureSemantics();

  try {
    final conexion = await abrirConexion();
    final repositorio = SqliteInventarioRepository(
      StockEasyDatabase(conexion.ejecutor),
    );
    runApp(
      StockEasyApp(
        inventario: InventarioViewModel(repositorio),
        almacenamiento: conexion.almacenamiento,
        persistente: conexion.persistente,
      ),
    );
  } catch (error) {
    runApp(ErrorDeInicio('$error'));
  }
}
