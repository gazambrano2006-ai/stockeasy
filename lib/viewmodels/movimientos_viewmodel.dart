import 'package:flutter/foundation.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../repositories/inventario_repository.dart';

/// Producto que aparece en el filtro del historial.
typedef OpcionHistorial = ({int id, String etiqueta});

/// Estado de la pantalla de movimientos e historial (RF-07 a RF-09).
class MovimientosViewModel extends ChangeNotifier {
  MovimientosViewModel(
    this._repositorio, {
    this._productoId,
    this._tipo = TipoMovimiento.entrada,
  });

  final InventarioRepository _repositorio;

  int? _productoId;
  TipoMovimiento _tipo;
  int? _filtroHistorial;
  List<Producto> _activos = const [];
  List<Movimiento> _historial = const [];
  bool _cargando = false;
  bool _guardando = false;
  String? _error;
  String? _errorCantidad;
  String? _mensaje;

  int? get productoId => _productoId;
  TipoMovimiento get tipo => _tipo;
  int? get filtroHistorial => _filtroHistorial;
  bool get cargando => _cargando;
  bool get guardando => _guardando;
  String? get error => _error;
  String? get errorCantidad => _errorCantidad;
  String? get mensaje => _mensaje;

  /// Solo productos activos pueden recibir movimientos (RN-16).
  List<Producto> get opcionesProducto => _activos;

  Producto? get productoSeleccionado {
    for (final p in _activos) {
      if (p.id == _productoId) return p;
    }
    return null;
  }

  /// Todos los movimientos, del más reciente al más antiguo.
  List<Movimiento> get historial => _historial;

  List<Movimiento> get historialVisible => [
    for (final m in _historial)
      if (_filtroHistorial == null || m.productoId == _filtroHistorial) m,
  ];

  /// Productos con movimientos, incluidos los archivados (RN-11).
  List<OpcionHistorial> get opcionesHistorial {
    final vistos = <int, OpcionHistorial>{};
    for (final m in _historial) {
      vistos.putIfAbsent(
        m.productoId,
        () => (
          id: m.productoId,
          etiqueta: m.productoArchivado
              ? '${m.productoNombre} (archivado)'
              : m.productoNombre,
        ),
      );
    }
    return vistos.values.toList()..sort(
      (a, b) => a.etiqueta.toLowerCase().compareTo(b.etiqueta.toLowerCase()),
    );
  }

  Future<void> cargar() async {
    _cargando = true;
    notifyListeners();
    try {
      await _leer();
      _error = null;
    } catch (_) {
      _error = 'No se pudo leer el historial. Inténtalo de nuevo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  Future<void> _leer() async {
    _activos = await _repositorio.productosActivos();
    _historial = await _repositorio.historial();
    if (productoSeleccionado == null) _productoId = null;
  }

  void seleccionarProducto(int? id) {
    _productoId = id;
    _limpiarAvisos();
    notifyListeners();
  }

  void seleccionarTipo(TipoMovimiento tipo) {
    _tipo = tipo;
    _limpiarAvisos();
    notifyListeners();
  }

  void filtrarHistorial(int? id) {
    _filtroHistorial = id;
    notifyListeners();
  }

  /// Registra el movimiento elegido. Devuelve `true` si quedó guardado.
  Future<bool> registrar(String cantidadTexto) async {
    if (_guardando) return false;
    _limpiarAvisos();

    final producto = productoSeleccionado;
    if (producto == null) {
      _error = 'Selecciona un producto.';
      notifyListeners();
      return false;
    }
    final int cantidad;
    try {
      cantidad = Movimiento.leerCantidad(cantidadTexto);
    } on CantidadInvalida catch (e) {
      _errorCantidad = e.message;
      notifyListeners();
      return false;
    }

    _guardando = true;
    notifyListeners();
    try {
      await _repositorio.registrarMovimiento(
        productoId: producto.id!,
        tipo: _tipo,
        cantidad: cantidad,
      );
    } on InventarioException catch (e) {
      _error = e.mensaje;
      _guardando = false;
      notifyListeners();
      return false;
    } catch (_) {
      _error = 'No se pudo registrar el movimiento. Inténtalo de nuevo.';
      _guardando = false;
      notifyListeners();
      return false;
    }

    // El movimiento ya está confirmado. Si la recarga falla, se informa
    // sin deshacerlo y se puede reintentar la consulta.
    try {
      await _leer();
      _mensaje =
          '${_tipo.etiqueta} de $cantidad registrada para ${producto.nombre}. '
          'Stock: ${productoSeleccionado?.stockActual}.';
    } catch (_) {
      _error =
          'El movimiento quedó guardado, pero no se pudo actualizar el '
          'historial. Usa «Actualizar» para reintentar.';
    }
    _guardando = false;
    notifyListeners();
    return true;
  }

  void _limpiarAvisos() {
    _error = null;
    _errorCantidad = null;
    _mensaje = null;
  }
}
