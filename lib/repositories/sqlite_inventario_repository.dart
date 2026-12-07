import 'package:drift/drift.dart';

import '../models/enteros.dart';
import '../models/movimiento.dart';
import '../models/producto.dart';
import '../services/sqlite_service.dart';
import 'inventario_repository.dart';

/// Implementación del inventario sobre SQLite.
///
/// Las reglas que dependen del estado guardado (stock suficiente, producto
/// activo, stock cero para archivar) se comprueban dentro de una transacción
/// con los datos vigentes. Todos los valores viajan como variables de Drift.
class SqliteInventarioRepository implements InventarioRepository {
  SqliteInventarioRepository(this._db, {DateTime Function()? reloj})
    : _reloj = reloj ?? DateTime.now;

  final StockEasyDatabase _db;
  final DateTime Function() _reloj;

  @override
  Future<List<Producto>> productosActivos() async {
    final filas = await _db
        .customSelect(
          'SELECT * FROM productos WHERE archivado = 0 '
          'ORDER BY nombre COLLATE NOCASE, id',
        )
        .get();
    return filas.map(_aProducto).toList();
  }

  @override
  Future<Producto> registrarProducto(Producto producto) async {
    final id = await _db.customInsert(
      'INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) '
      'VALUES (?, ?, ?, ?)',
      variables: [
        Variable.withString(producto.nombre),
        Variable.withString(producto.categoria),
        Variable.withInt(producto.costoCentavos),
        Variable.withInt(producto.stockMinimo),
      ],
    );
    return _leerProducto(id);
  }

  @override
  Future<Producto> actualizarProducto(Producto producto) {
    final id = producto.id;
    if (id == null) {
      throw const InventarioException(MotivoRechazo.productoNoEncontrado);
    }
    return _db.transaction(() async {
      // El stock no se incluye: solo cambia con entradas y salidas (RN-03).
      final cambiadas = await _db.customUpdate(
        'UPDATE productos SET nombre = ?, categoria = ?, costo_centavos = ?, '
        'stock_minimo = ? WHERE id = ? AND archivado = 0',
        variables: [
          Variable.withString(producto.nombre),
          Variable.withString(producto.categoria),
          Variable.withInt(producto.costoCentavos),
          Variable.withInt(producto.stockMinimo),
          Variable.withInt(id),
        ],
      );
      if (cambiadas != 1) {
        final actual = await _buscarProducto(id);
        throw InventarioException(
          actual == null
              ? MotivoRechazo.productoNoEncontrado
              : MotivoRechazo.productoArchivado,
        );
      }
      return _leerProducto(id);
    });
  }

  @override
  Future<void> archivarProducto(int id) {
    return _db.transaction(() async {
      final cambiadas = await _db.customUpdate(
        'UPDATE productos SET archivado = 1 '
        'WHERE id = ? AND archivado = 0 AND stock_actual = 0',
        variables: [Variable.withInt(id)],
      );
      if (cambiadas == 1) return;

      final actual = await _buscarProducto(id);
      if (actual == null) {
        throw const InventarioException(MotivoRechazo.productoNoEncontrado);
      }
      if (actual.archivado) {
        throw const InventarioException(MotivoRechazo.productoArchivado);
      }
      throw const InventarioException(MotivoRechazo.stockPositivo);
    });
  }

  @override
  Future<Movimiento> registrarMovimiento({
    required int productoId,
    required TipoMovimiento tipo,
    required int cantidad,
  }) async {
    if (cantidad <= 0) {
      throw CantidadInvalida(
        'La cantidad debe ser un número entero positivo.',
        '$cantidad',
      );
    }

    // Cualquier excepción dentro del bloque revierte la transacción completa,
    // así el stock y el historial nunca quedan a medias (RN-13).
    final movimientoId = await _db.transaction(() async {
      final producto = await _buscarProducto(productoId);
      if (producto == null) {
        throw const InventarioException(MotivoRechazo.productoNoEncontrado);
      }
      if (producto.archivado) {
        throw const InventarioException(MotivoRechazo.productoArchivado);
      }

      final stockAnterior = producto.stockActual;
      if (tipo == TipoMovimiento.salida && cantidad > stockAnterior) {
        throw const InventarioException(MotivoRechazo.stockInsuficiente);
      }
      // Se compara antes de sumar: en la web una suma mayor que el entero
      // seguro se redondearía en silencio.
      if (tipo == TipoMovimiento.entrada &&
          cantidad > maximoEnteroSeguroWeb - stockAnterior) {
        throw const InventarioException(MotivoRechazo.excedeRango);
      }
      final stockNuevo = tipo == TipoMovimiento.entrada
          ? stockAnterior + cantidad
          : stockAnterior - cantidad;

      final cambiadas = await _db.customUpdate(
        'UPDATE productos SET stock_actual = ? '
        'WHERE id = ? AND archivado = 0 AND stock_actual = ?',
        variables: [
          Variable.withInt(stockNuevo),
          Variable.withInt(productoId),
          Variable.withInt(stockAnterior),
        ],
      );
      if (cambiadas != 1) {
        throw const InventarioException(MotivoRechazo.conflicto);
      }

      return _db.customInsert(
        'INSERT INTO movimientos (producto_id, tipo, cantidad, fecha_hora) '
        'VALUES (?, ?, ?, ?)',
        variables: [
          Variable.withInt(productoId),
          Variable.withString(tipo.valor),
          Variable.withInt(cantidad),
          Variable.withString(_reloj().toUtc().toIso8601String()),
        ],
      );
    });

    final registrados = await _consultarMovimientos('WHERE m.id = ?', [
      Variable.withInt(movimientoId),
    ]);
    return registrados.single;
  }

  @override
  Future<List<Movimiento>> historial({int? productoId}) {
    if (productoId == null) return _consultarMovimientos('', const []);
    return _consultarMovimientos('WHERE m.producto_id = ?', [
      Variable.withInt(productoId),
    ]);
  }

  // El historial no filtra por estado: incluye productos archivados (RN-11).
  Future<List<Movimiento>> _consultarMovimientos(
    String filtro,
    List<Variable> variables,
  ) async {
    final filas = await _db
        .customSelect(
          'SELECT m.id, m.producto_id, m.tipo, m.cantidad, m.fecha_hora, '
          'p.nombre, p.archivado '
          'FROM movimientos m JOIN productos p ON p.id = m.producto_id '
          '$filtro ORDER BY m.fecha_hora DESC, m.id DESC',
          variables: variables,
        )
        .get();
    return [
      for (final f in filas)
        Movimiento(
          id: f.read<int>('id'),
          productoId: f.read<int>('producto_id'),
          productoNombre: f.read<String>('nombre'),
          productoArchivado: f.read<int>('archivado') == 1,
          tipo: TipoMovimiento.desdeValor(f.read<String>('tipo')),
          cantidad: f.read<int>('cantidad'),
          fechaHora: DateTime.parse(f.read<String>('fecha_hora')),
        ),
    ];
  }

  Future<Producto?> _buscarProducto(int id) async {
    final fila = await _db
        .customSelect(
          'SELECT * FROM productos WHERE id = ?',
          variables: [Variable.withInt(id)],
        )
        .getSingleOrNull();
    return fila == null ? null : _aProducto(fila);
  }

  Future<Producto> _leerProducto(int id) async {
    final producto = await _buscarProducto(id);
    if (producto == null) {
      throw const InventarioException(MotivoRechazo.productoNoEncontrado);
    }
    return producto;
  }

  Producto _aProducto(QueryRow fila) {
    return Producto.desdeBase(
      id: fila.read<int>('id'),
      nombre: fila.read<String>('nombre'),
      categoria: fila.read<String>('categoria'),
      costoCentavos: fila.read<int>('costo_centavos'),
      stockActual: fila.read<int>('stock_actual'),
      stockMinimo: fila.read<int>('stock_minimo'),
      archivado: fila.read<int>('archivado') == 1,
    );
  }
}
