import 'package:flutter/foundation.dart';

import '../models/producto.dart';
import '../repositories/inventario_repository.dart';
import '../utils/formato.dart';

/// Estado del formulario de registro y edición (RF-01 y RF-02).
class ProductoFormViewModel extends ChangeNotifier {
  ProductoFormViewModel(this._repositorio, {this.original});

  final InventarioRepository _repositorio;

  /// Producto que se edita, o `null` al registrar uno nuevo.
  final Producto? original;

  bool _guardando = false;
  String? _error;
  Map<CampoProducto, String> _errores = const {};

  bool get esEdicion => original != null;
  bool get guardando => _guardando;

  /// Error del repositorio o de la base, sin campo asociado.
  String? get error => _error;

  /// Mensaje de validación por campo, para mostrarlo bajo cada control.
  Map<CampoProducto, String> get errores => _errores;

  String get nombreInicial => original?.nombre ?? '';
  String get categoriaInicial => original?.categoria ?? '';
  String get costoInicial =>
      original == null ? '' : formatearCosto(original!.costoCentavos);
  String get minimoInicial => original?.stockMinimo.toString() ?? '';

  /// Valida y guarda. Devuelve `true` si el producto quedó guardado.
  ///
  /// Con datos inválidos no llama al repositorio y el producto anterior se
  /// conserva. Mientras guarda, rechaza un segundo envío.
  Future<bool> guardar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) async {
    if (_guardando) return false;
    _error = null;
    _errores = Producto.validar(
      nombre: nombre,
      categoria: categoria,
      costoUnitario: costoUnitario,
      stockMinimo: stockMinimo,
    );
    if (_errores.isNotEmpty) {
      notifyListeners();
      return false;
    }

    _guardando = true;
    notifyListeners();
    try {
      final actual = original;
      if (actual == null) {
        await _repositorio.registrarProducto(
          Producto.registrar(
            nombre: nombre,
            categoria: categoria,
            costoUnitario: costoUnitario,
            stockMinimo: stockMinimo,
          ),
        );
      } else {
        await _repositorio.actualizarProducto(
          actual.editar(
            nombre: nombre,
            categoria: categoria,
            costoUnitario: costoUnitario,
            stockMinimo: stockMinimo,
          ),
        );
      }
      return true;
    } on InventarioException catch (e) {
      _error = e.mensaje;
      return false;
    } catch (_) {
      _error = 'No se pudo guardar el producto. Inténtalo de nuevo.';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
