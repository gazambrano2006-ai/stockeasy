import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../repositories/inventario_repository.dart';

class ProductoFormViewModel extends ChangeNotifier {
  ProductoFormViewModel(this._repositorio, {this.original});
  // ignore: unused_field
  final InventarioRepository _repositorio;
  final Producto? original;
  bool get esEdicion => throw UnimplementedError();
  bool get guardando => throw UnimplementedError();
  String? get error => throw UnimplementedError();
  Map<CampoProducto, String> get errores => throw UnimplementedError();
  String get costoInicial => throw UnimplementedError();
  Future<bool> guardar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) => throw UnimplementedError();
}
