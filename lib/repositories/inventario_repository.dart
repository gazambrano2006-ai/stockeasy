import '../models/movimiento.dart';
import '../models/producto.dart';

/// Motivo por el que el repositorio rechaza una operación.
enum MotivoRechazo {
  productoNoEncontrado('El producto no existe.'),
  productoArchivado('El producto está archivado y no admite cambios.'),
  stockInsuficiente('Stock insuficiente para registrar la salida.'),
  stockPositivo('Solo se puede archivar un producto con stock cero.'),
  excedeRango('El stock resultante excede el rango permitido.'),
  conflicto('El producto cambió mientras se guardaba. Inténtalo de nuevo.');

  const MotivoRechazo(this.mensaje);

  /// Texto pensado para mostrarse en la interfaz.
  final String mensaje;
}

/// Operación rechazada por una regla que depende del estado guardado.
class InventarioException implements Exception {
  const InventarioException(this.motivo);

  final MotivoRechazo motivo;

  String get mensaje => motivo.mensaje;

  @override
  String toString() => 'InventarioException(${motivo.name}): $mensaje';
}

/// Contrato que usan los ViewModels para leer y modificar el inventario.
///
/// La implementación de la aplicación es SqliteInventarioRepository. Las
/// pruebas de los ViewModels usan una implementación en memoria.
abstract interface class InventarioRepository {
  /// Productos sin archivar, ordenados por nombre (RF-04).
  Future<List<Producto>> productosActivos();

  /// Guarda un producto nuevo con stock cero y lo devuelve con su id (RF-01).
  Future<Producto> registrarProducto(Producto producto);

  /// Guarda nombre, categoría, costo y mínimo. Nunca cambia el stock (RF-02).
  Future<Producto> actualizarProducto(Producto producto);

  /// Archiva un producto activo con stock cero (RF-03).
  Future<void> archivarProducto(int id);

  /// Registra una entrada o salida en una sola transacción (RF-07, RF-08).
  Future<Movimiento> registrarMovimiento({
    required int productoId,
    required TipoMovimiento tipo,
    required int cantidad,
  });

  /// Movimientos del más reciente al más antiguo, incluidos los de productos
  /// archivados. Con [productoId] se limita a un producto (RF-09).
  Future<List<Movimiento>> historial({int? productoId});
}
