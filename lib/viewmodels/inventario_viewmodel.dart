import 'package:flutter/foundation.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../repositories/inventario_repository.dart';
import 'movimientos_viewmodel.dart';
import 'producto_form_viewmodel.dart';

/// Estado de la pantalla de Inventario (RF-03 a RF-06, RF-10 y RF-11).
///
/// Guarda los productos activos leídos del repositorio y calcula en Dart la
/// búsqueda, el filtro, las alertas y el valor total. La vista solo lee estos
/// valores y llama a los métodos públicos.
class InventarioViewModel extends ChangeNotifier {
  InventarioViewModel(this.repositorio);

  /// Se expone para crear los ViewModels de las otras pantallas.
  final InventarioRepository repositorio;

  List<Producto> _activos = const [];
  String _busqueda = '';
  String? _categoria;
  bool _cargando = false;
  String? _error;
  String? _mensaje;

  bool get cargando => _cargando;

  /// Último error que la vista debe mostrar, o `null`.
  String? get error => _error;

  /// Confirmación de la última acción exitosa, o `null`.
  String? get mensaje => _mensaje;

  String get busqueda => _busqueda;
  String? get categoria => _categoria;
  bool get inventarioVacio => _activos.isEmpty;
  int get totalActivos => _activos.length;

  /// Activos que cumplen la búsqueda y el filtro de categoría.
  List<Producto> get productos {
    final texto = _busqueda.trim().toLowerCase();
    return [
      for (final p in _activos)
        if (p.nombre.toLowerCase().contains(texto) &&
            (_categoria == null || p.categoria == _categoria))
          p,
    ];
  }

  /// Categorías de los productos activos, ordenadas alfabéticamente.
  List<String> get categorias {
    final unicas = {for (final p in _activos) p.categoria}.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return unicas;
  }

  /// RN-08: todos los activos con stock bajo, sin importar los filtros.
  List<Producto> get alertas => [
    for (final p in _activos)
      if (p.tieneStockBajo) p,
  ];

  /// RN-09: suma de costo por existencias de todos los activos, en centavos.
  BigInt get valorTotalCentavos =>
      _activos.fold(BigInt.zero, (total, p) => total + p.valorCentavos);

  Future<void> cargar() async {
    _cargando = true;
    notifyListeners();
    try {
      _activos = await repositorio.productosActivos();
      _error = null;
      if (_categoria != null && !categorias.contains(_categoria)) {
        _categoria = null;
      }
    } catch (_) {
      _error = 'No se pudo leer el inventario. Inténtalo de nuevo.';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  void buscar(String texto) {
    _busqueda = texto;
    notifyListeners();
  }

  void limpiarBusqueda() => buscar('');

  void seleccionarCategoria(String? categoria) {
    _categoria = categoria;
    notifyListeners();
  }

  /// Archiva el producto y recarga la lista. Devuelve si se archivó.
  Future<bool> archivar(Producto producto) async {
    _mensaje = null;
    _error = null;
    try {
      await repositorio.archivarProducto(producto.id!);
    } on InventarioException catch (e) {
      _error = e.mensaje;
      notifyListeners();
      return false;
    }
    await cargar();
    _mensaje = '${producto.nombre} quedó archivado. Su historial se conserva.';
    notifyListeners();
    return true;
  }

  /// ViewModel para registrar un producto o editar [producto].
  ProductoFormViewModel crearFormulario([Producto? producto]) =>
      ProductoFormViewModel(repositorio, original: producto);

  /// ViewModel de movimientos, opcionalmente con un producto ya elegido.
  MovimientosViewModel crearMovimientos({
    Producto? producto,
    TipoMovimiento tipo = TipoMovimiento.entrada,
  }) => MovimientosViewModel(repositorio, productoId: producto?.id, tipo: tipo);

  /// La vista llama a este método después de mostrar el mensaje o el error.
  void descartarAvisos() {
    _mensaje = null;
    _error = null;
    notifyListeners();
  }
}
