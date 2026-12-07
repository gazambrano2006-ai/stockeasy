import '../models/movimiento.dart';
import '../models/producto.dart';
import '../services/sqlite_service.dart';
import 'inventario_repository.dart';

class SqliteInventarioRepository implements InventarioRepository {
  SqliteInventarioRepository(this._db, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  // ignore: unused_field
  final StockEasyDatabase _db;
  // ignore: unused_field
  final DateTime Function() _reloj;

  @override
  Future<List<Producto>> productosActivos() => throw UnimplementedError();
  @override
  Future<Producto> registrarProducto(Producto producto) =>
      throw UnimplementedError();
  @override
  Future<Producto> actualizarProducto(Producto producto) =>
      throw UnimplementedError();
  @override
  Future<void> archivarProducto(int id) => throw UnimplementedError();
  @override
  Future<Movimiento> registrarMovimiento({
    required int productoId,
    required TipoMovimiento tipo,
    required int cantidad,
  }) => throw UnimplementedError();
  @override
  Future<List<Movimiento>> historial({int? productoId}) =>
      throw UnimplementedError();
}
