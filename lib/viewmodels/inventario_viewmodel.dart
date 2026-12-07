import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../repositories/inventario_repository.dart';

class InventarioViewModel extends ChangeNotifier {
  InventarioViewModel(this.repositorio);
  final InventarioRepository repositorio;

  bool get cargando => throw UnimplementedError();
  String? get error => throw UnimplementedError();
  String? get mensaje => throw UnimplementedError();
  String? get categoria => throw UnimplementedError();
  bool get inventarioVacio => throw UnimplementedError();
  List<Producto> get productos => throw UnimplementedError();
  List<String> get categorias => throw UnimplementedError();
  List<Producto> get alertas => throw UnimplementedError();
  BigInt get valorTotalCentavos => throw UnimplementedError();
  Future<void> cargar() => throw UnimplementedError();
  void buscar(String texto) => throw UnimplementedError();
  void limpiarBusqueda() => throw UnimplementedError();
  void seleccionarCategoria(String? categoria) => throw UnimplementedError();
  Future<bool> archivar(Producto producto) => throw UnimplementedError();
}
