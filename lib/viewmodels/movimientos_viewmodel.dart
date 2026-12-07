import 'package:flutter/foundation.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../repositories/inventario_repository.dart';

typedef OpcionHistorial = ({int id, String etiqueta});

class MovimientosViewModel extends ChangeNotifier {
  MovimientosViewModel(
    this._repositorio, {
    int? productoId,
    TipoMovimiento tipo = TipoMovimiento.entrada,
  });
  // ignore: unused_field
  final InventarioRepository _repositorio;
  int? get productoId => throw UnimplementedError();
  TipoMovimiento get tipo => throw UnimplementedError();
  String? get error => throw UnimplementedError();
  String? get errorCantidad => throw UnimplementedError();
  String? get mensaje => throw UnimplementedError();
  List<Producto> get opcionesProducto => throw UnimplementedError();
  Producto? get productoSeleccionado => throw UnimplementedError();
  List<Movimiento> get historial => throw UnimplementedError();
  List<Movimiento> get historialVisible => throw UnimplementedError();
  List<OpcionHistorial> get opcionesHistorial => throw UnimplementedError();
  Future<void> cargar() => throw UnimplementedError();
  void seleccionarProducto(int? id) => throw UnimplementedError();
  void seleccionarTipo(TipoMovimiento tipo) => throw UnimplementedError();
  void filtrarHistorial(int? id) => throw UnimplementedError();
  Future<bool> registrar(String cantidad) => throw UnimplementedError();
}
