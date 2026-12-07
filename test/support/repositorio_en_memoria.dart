import 'package:stockeasy/models/movimiento.dart';
import 'package:stockeasy/models/producto.dart';
import 'package:stockeasy/repositories/inventario_repository.dart';

/// Repositorio de prueba para ViewModels y vistas.
///
/// Aplica las mismas reglas que el repositorio SQLite sin abrir una base.
/// [fallarCargas] simula un error de lectura después de guardar.
class RepositorioEnMemoria implements InventarioRepository {
  RepositorioEnMemoria({DateTime Function()? reloj})
    : _reloj = reloj ?? (() => DateTime.utc(2026, 12, 7, 15, 30));

  final DateTime Function() _reloj;
  final _productos = <int, Producto>{};
  final _movimientos = <Movimiento>[];
  var _siguienteId = 1;
  bool fallarCargas = false;
  int escrituras = 0;

  /// Agrega un producto ya guardado, con el stock indicado.
  Producto sembrar(
    String nombre, {
    String categoria = 'Papelería',
    int costoCentavos = 200,
    int stock = 0,
    int minimo = 3,
    bool archivado = false,
  }) {
    final producto = Producto.desdeBase(
      id: _siguienteId++,
      nombre: nombre,
      categoria: categoria,
      costoCentavos: costoCentavos,
      stockActual: stock,
      stockMinimo: minimo,
      archivado: archivado,
    );
    _productos[producto.id!] = producto;
    return producto;
  }

  Producto? producto(int id) => _productos[id];
  List<Movimiento> get movimientos => List.unmodifiable(_movimientos);

  void _comprobarCarga() {
    if (fallarCargas) throw StateError('Lectura simulada fallida');
  }

  @override
  Future<List<Producto>> productosActivos() async {
    _comprobarCarga();
    final activos = _productos.values.where((p) => !p.archivado).toList()
      ..sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );
    return activos;
  }

  @override
  Future<Producto> registrarProducto(Producto producto) async {
    escrituras++;
    return sembrar(
      producto.nombre,
      categoria: producto.categoria,
      costoCentavos: producto.costoCentavos,
      minimo: producto.stockMinimo,
    );
  }

  @override
  Future<Producto> actualizarProducto(Producto producto) async {
    escrituras++;
    final actual = _productos[producto.id];
    if (actual == null) {
      throw const InventarioException(MotivoRechazo.productoNoEncontrado);
    }
    if (actual.archivado) {
      throw const InventarioException(MotivoRechazo.productoArchivado);
    }
    final editado = Producto.desdeBase(
      id: actual.id!,
      nombre: producto.nombre,
      categoria: producto.categoria,
      costoCentavos: producto.costoCentavos,
      stockActual: actual.stockActual,
      stockMinimo: producto.stockMinimo,
      archivado: false,
    );
    _productos[actual.id!] = editado;
    return editado;
  }

  @override
  Future<void> archivarProducto(int id) async {
    escrituras++;
    final actual = _productos[id];
    if (actual == null) {
      throw const InventarioException(MotivoRechazo.productoNoEncontrado);
    }
    if (actual.archivado) {
      throw const InventarioException(MotivoRechazo.productoArchivado);
    }
    if (actual.stockActual != 0) {
      throw const InventarioException(MotivoRechazo.stockPositivo);
    }
    _reemplazarStock(actual, 0, archivado: true);
  }

  @override
  Future<Movimiento> registrarMovimiento({
    required int productoId,
    required TipoMovimiento tipo,
    required int cantidad,
  }) async {
    escrituras++;
    if (cantidad <= 0) throw CantidadInvalida('Cantidad inválida', '$cantidad');
    final actual = _productos[productoId];
    if (actual == null) {
      throw const InventarioException(MotivoRechazo.productoNoEncontrado);
    }
    if (actual.archivado) {
      throw const InventarioException(MotivoRechazo.productoArchivado);
    }
    final nuevo = tipo == TipoMovimiento.entrada
        ? actual.stockActual + cantidad
        : actual.stockActual - cantidad;
    if (nuevo < 0) {
      throw const InventarioException(MotivoRechazo.stockInsuficiente);
    }
    _reemplazarStock(actual, nuevo);
    final movimiento = Movimiento(
      id: _movimientos.length + 1,
      productoId: productoId,
      productoNombre: actual.nombre,
      productoArchivado: false,
      tipo: tipo,
      cantidad: cantidad,
      fechaHora: _reloj(),
    );
    _movimientos.add(movimiento);
    return movimiento;
  }

  @override
  Future<List<Movimiento>> historial({int? productoId}) async {
    _comprobarCarga();
    return [
      for (final m in _movimientos.reversed)
        if (productoId == null || m.productoId == productoId)
          Movimiento(
            id: m.id,
            productoId: m.productoId,
            productoNombre: _productos[m.productoId]!.nombre,
            productoArchivado: _productos[m.productoId]!.archivado,
            tipo: m.tipo,
            cantidad: m.cantidad,
            fechaHora: m.fechaHora,
          ),
    ];
  }

  void _reemplazarStock(Producto p, int stock, {bool? archivado}) {
    _productos[p.id!] = Producto.desdeBase(
      id: p.id!,
      nombre: p.nombre,
      categoria: p.categoria,
      costoCentavos: p.costoCentavos,
      stockActual: stock,
      stockMinimo: p.stockMinimo,
      archivado: archivado ?? p.archivado,
    );
  }
}
