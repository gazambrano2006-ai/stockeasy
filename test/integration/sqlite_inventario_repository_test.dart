// Pruebas de integración del repositorio con SQLite real (nativo en la VM).
// Usan el mismo esquema, las mismas consultas y las mismas transacciones que
// la aplicación en Chrome; solo cambia el ejecutor de Drift.
import 'dart:io';

import 'package:drift/drift.dart' show Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/movimiento.dart';
import 'package:stockeasy/models/producto.dart';
import 'package:stockeasy/repositories/inventario_repository.dart';
import 'package:stockeasy/repositories/sqlite_inventario_repository.dart';
import 'package:stockeasy/services/sqlite_service.dart';

void main() {
  late StockEasyDatabase db;
  late SqliteInventarioRepository repo;
  late DateTime ahora;

  // Cada prueba abre su propia base en memoria con un ejecutor distinto, así
  // que el aviso de Drift sobre instancias múltiples no aplica aquí.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  setUp(() {
    ahora = DateTime.utc(2026, 12, 7, 15, 30);
    db = StockEasyDatabase(NativeDatabase.memory());
    repo = SqliteInventarioRepository(db, reloj: () => ahora);
  });

  tearDown(() => db.close());

  Future<Producto> registrar(
    String nombre, {
    String categoria = 'Papelería',
    String costo = '2',
    String minimo = '3',
  }) {
    return repo.registrarProducto(
      Producto.registrar(
        nombre: nombre,
        categoria: categoria,
        costoUnitario: costo,
        stockMinimo: minimo,
      ),
    );
  }

  Future<void> mover(Producto p, TipoMovimiento tipo, int cantidad) {
    return repo.registrarMovimiento(
      productoId: p.id!,
      tipo: tipo,
      cantidad: cantidad,
    );
  }

  Future<Producto> leer(int id) async {
    final filas = await db
        .customSelect(
          'SELECT * FROM productos WHERE id = ?',
          variables: [Variable.withInt(id)],
        )
        .get();
    final f = filas.single;
    return Producto.desdeBase(
      id: f.read<int>('id'),
      nombre: f.read<String>('nombre'),
      categoria: f.read<String>('categoria'),
      costoCentavos: f.read<int>('costo_centavos'),
      stockActual: f.read<int>('stock_actual'),
      stockMinimo: f.read<int>('stock_minimo'),
      archivado: f.read<int>('archivado') == 1,
    );
  }

  Matcher rechazo(MotivoRechazo motivo) => throwsA(
    isA<InventarioException>().having((e) => e.motivo, 'motivo', motivo),
  );

  group('Productos', () {
    test('BDD-01: guarda textos recortados, costo 0 y stock cero', () async {
      expect(await repo.productosActivos(), isEmpty);

      final lapiz = await registrar(
        '  Lápiz ',
        categoria: ' Papelería ',
        costo: '0',
        minimo: '0',
      );

      expect(lapiz.id, isNotNull);
      final guardado = await leer(lapiz.id!);
      expect(guardado.nombre, 'Lápiz');
      expect(guardado.categoria, 'Papelería');
      expect(guardado.costoCentavos, 0);
      expect(guardado.stockActual, 0);
      expect(await repo.historial(), isEmpty);
    });

    test('BDD-03: editar conserva existencias e historial', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 5);
      final antes = await leer(cuaderno.id!);

      await repo.actualizarProducto(
        antes.editar(
          nombre: ' Cuaderno A4 ',
          categoria: ' Útiles ',
          costoUnitario: '4,5',
          stockMinimo: '2',
        ),
      );

      final despues = await leer(cuaderno.id!);
      expect(despues.nombre, 'Cuaderno A4');
      expect(despues.categoria, 'Útiles');
      expect(despues.costoCentavos, 450);
      expect(despues.stockMinimo, 2);
      expect(despues.stockActual, 5);
      final historial = await repo.historial();
      expect(historial, hasLength(1));
      expect(historial.single.cantidad, 5);
      expect(historial.single.productoNombre, 'Cuaderno A4');
    });

    test(
      'actualizar no puede cambiar el stock aunque el objeto lo traiga',
      () async {
        final cuaderno = await registrar('Cuaderno');
        await mover(cuaderno, TipoMovimiento.entrada, 5);
        final manipulado = Producto.desdeBase(
          id: cuaderno.id!,
          nombre: 'Cuaderno',
          categoria: 'Papelería',
          costoCentavos: 200,
          stockActual: 999,
          stockMinimo: 3,
          archivado: false,
        );

        await repo.actualizarProducto(manipulado);

        expect((await leer(cuaderno.id!)).stockActual, 5);
      },
    );

    test(
      'BDD-06: lista los activos con sus existencias, incluso cero',
      () async {
        final cuaderno = await registrar('Cuaderno');
        await registrar('Lápiz');
        await mover(cuaderno, TipoMovimiento.entrada, 6);

        final activos = await repo.productosActivos();

        expect(activos.map((p) => '${p.nombre}:${p.stockActual}'), [
          'Cuaderno:6',
          'Lápiz:0',
        ]);
      },
    );

    test(
      'guarda y devuelve literalmente un nombre con comillas y SQL',
      () async {
        const nombre = "Lápiz d'oro'); DROP TABLE productos; --";
        await registrar(nombre);

        final activos = await repo.productosActivos();

        expect(activos.single.nombre, nombre);
      },
    );
  });

  group('Archivo (RF-03)', () {
    test('BDD-04: archiva con stock cero y conserva el historial', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 2);
      await mover(cuaderno, TipoMovimiento.salida, 2);

      await repo.archivarProducto(cuaderno.id!);

      expect((await leer(cuaderno.id!)).archivado, isTrue);
      expect(await repo.productosActivos(), isEmpty);
      final historial = await repo.historial(productoId: cuaderno.id);
      expect(historial, hasLength(2));
      expect(historial.every((m) => m.productoArchivado), isTrue);
    });

    test('BDD-05: rechaza archivar con stock positivo', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 1);

      await expectLater(
        repo.archivarProducto(cuaderno.id!),
        rechazo(MotivoRechazo.stockPositivo),
      );

      final despues = await leer(cuaderno.id!);
      expect(despues.archivado, isFalse);
      expect(despues.stockActual, 1);
    });

    test('BDD-19: rechaza entradas y salidas de un archivado', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 1);
      await mover(cuaderno, TipoMovimiento.salida, 1);
      await repo.archivarProducto(cuaderno.id!);

      for (final tipo in TipoMovimiento.values) {
        await expectLater(
          mover(cuaderno, tipo, 1),
          rechazo(MotivoRechazo.productoArchivado),
        );
      }

      expect((await leer(cuaderno.id!)).stockActual, 0);
      expect(await repo.historial(), hasLength(2));
    });

    test('no permite editar un producto archivado', () async {
      final cuaderno = await registrar('Cuaderno');
      await repo.archivarProducto(cuaderno.id!);
      final archivado = await leer(cuaderno.id!);

      await expectLater(
        repo.actualizarProducto(
          archivado.editar(
            nombre: 'Otro',
            categoria: 'X',
            costoUnitario: '1',
            stockMinimo: '1',
          ),
        ),
        rechazo(MotivoRechazo.productoArchivado),
      );
      expect((await leer(cuaderno.id!)).nombre, 'Cuaderno');
    });
  });

  group('Movimientos (RF-07 a RF-09)', () {
    test('BDD-09: una entrada suma y queda en el historial', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 2);

      await mover(cuaderno, TipoMovimiento.entrada, 3);

      expect((await leer(cuaderno.id!)).stockActual, 5);
      final ultimo = (await repo.historial()).first;
      expect(ultimo.tipo, TipoMovimiento.entrada);
      expect(ultimo.cantidad, 3);
      expect(ultimo.productoId, cuaderno.id);
    });

    test('BDD-10: una salida por todo el stock deja cero', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 4);

      await mover(cuaderno, TipoMovimiento.salida, 4);

      expect((await leer(cuaderno.id!)).stockActual, 0);
      final ultimo = (await repo.historial()).first;
      expect(ultimo.tipo, TipoMovimiento.salida);
      expect(ultimo.cantidad, 4);
    });

    test(
      'BDD-11: rechaza cantidades no positivas y salidas excesivas',
      () async {
        final cuaderno = await registrar('Cuaderno');
        await mover(cuaderno, TipoMovimiento.entrada, 3);

        for (final tipo in TipoMovimiento.values) {
          for (final cantidad in [0, -1]) {
            await expectLater(
              mover(cuaderno, tipo, cantidad),
              throwsA(isA<CantidadInvalida>()),
            );
          }
        }
        await expectLater(
          mover(cuaderno, TipoMovimiento.salida, 4),
          rechazo(MotivoRechazo.stockInsuficiente),
        );

        expect((await leer(cuaderno.id!)).stockActual, 3);
        final historial = await repo.historial();
        expect(historial, hasLength(1));
        expect(historial.single.cantidad, 3);
      },
    );

    test('BDD-16: 3 unidades a 10 centavos valen 30 centavos', () async {
      final etiqueta = await registrar('Etiqueta', costo: '0,10', minimo: '0');
      await mover(etiqueta, TipoMovimiento.entrada, 3);

      final activa = (await repo.productosActivos()).single;

      expect(activa.costoCentavos, 10);
      expect(activa.stockActual, 3);
      expect(activa.valorCentavos, BigInt.from(30));
    });

    test(
      'rechaza una entrada que dejaría un stock inexacto en la web',
      () async {
        final cuaderno = await registrar('Cuaderno');
        await mover(cuaderno, TipoMovimiento.entrada, 9007199254740991);

        await expectLater(
          mover(cuaderno, TipoMovimiento.entrada, 1),
          rechazo(MotivoRechazo.excedeRango),
        );
        expect((await leer(cuaderno.id!)).stockActual, 9007199254740991);
      },
    );

    test('rechaza movimientos de un producto inexistente', () async {
      await expectLater(
        repo.registrarMovimiento(
          productoId: 404,
          tipo: TipoMovimiento.entrada,
          cantidad: 1,
        ),
        rechazo(MotivoRechazo.productoNoEncontrado),
      );
      expect(await repo.historial(), isEmpty);
    });

    test(
      'BDD-12: el historial muestra producto, fecha, cantidad y tipo',
      () async {
        final cuaderno = await registrar('Cuaderno');
        ahora = DateTime.utc(2026, 12, 1, 9, 0);
        await mover(cuaderno, TipoMovimiento.entrada, 5);
        ahora = DateTime.utc(2026, 12, 2, 18, 45);
        await mover(cuaderno, TipoMovimiento.salida, 2);

        final historial = await repo.historial(productoId: cuaderno.id);

        expect(historial, hasLength(2));
        final salida = historial[0];
        final entrada = historial[1];
        expect(salida.productoNombre, 'Cuaderno');
        expect(salida.tipo, TipoMovimiento.salida);
        expect(salida.cantidad, 2);
        expect(salida.fechaHora, DateTime.utc(2026, 12, 2, 18, 45));
        expect(salida.fechaHora.isUtc, isTrue);
        expect(entrada.tipo, TipoMovimiento.entrada);
        expect(entrada.cantidad, 5);
        expect(entrada.fechaHora, DateTime.utc(2026, 12, 1, 9, 0));
      },
    );

    test('el historial filtrado excluye otros productos', () async {
      final cuaderno = await registrar('Cuaderno');
      final lapiz = await registrar('Lápiz');
      await mover(cuaderno, TipoMovimiento.entrada, 1);
      await mover(lapiz, TipoMovimiento.entrada, 2);

      final soloLapiz = await repo.historial(productoId: lapiz.id);

      expect(soloLapiz.single.productoNombre, 'Lápiz');
      expect(await repo.historial(), hasLength(2));
    });
  });

  group('Transacciones y restricciones', () {
    test('un fallo al insertar el movimiento revierte el stock', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 3);
      await db.customStatement('''
        CREATE TRIGGER fallo_simulado BEFORE INSERT ON movimientos
        BEGIN SELECT RAISE(ABORT, 'fallo simulado'); END''');

      await expectLater(
        mover(cuaderno, TipoMovimiento.salida, 1),
        throwsA(anything),
      );

      expect((await leer(cuaderno.id!)).stockActual, 3);
      expect(await repo.historial(), hasLength(1));
    });

    test('SQLite rechaza filas inválidas aunque se salte el modelo', () async {
      const invalidas = [
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) VALUES ('', 'A', 0, 0)",
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) VALUES (' A ', 'A', 0, 0)",
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) VALUES ('A', 'A', -1, 0)",
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) VALUES ('A', 'A', 'cinco', 0)",
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo) VALUES ('A', 'A', 1.5, 0)",
        "INSERT INTO productos (nombre, categoria, costo_centavos, stock_minimo, stock_actual, archivado) VALUES ('A', 'A', 0, 0, 1, 1)",
        "INSERT INTO movimientos (producto_id, tipo, cantidad, fecha_hora) VALUES (999, 'entrada', 1, '2026-12-07T00:00:00.000Z')",
      ];
      for (final sql in invalidas) {
        await expectLater(
          db.customStatement(sql),
          throwsA(anything),
          reason: sql,
        );
      }
    });

    test('no se puede borrar un producto con movimientos', () async {
      final cuaderno = await registrar('Cuaderno');
      await mover(cuaderno, TipoMovimiento.entrada, 1);

      await expectLater(
        db.customStatement('DELETE FROM productos WHERE id = ${cuaderno.id}'),
        throwsA(anything),
      );
    });
  });

  test('RNF-02: los datos se conservan al cerrar y reabrir la base', () async {
    final carpeta = await Directory.systemTemp.createTemp('stockeasy_');
    final archivo = File('${carpeta.path}/stockeasy.sqlite');
    addTearDown(() => carpeta.delete(recursive: true));

    var base = StockEasyDatabase(NativeDatabase(archivo));
    var repositorio = SqliteInventarioRepository(base);
    final cuaderno = await repositorio.registrarProducto(
      Producto.registrar(
        nombre: 'Cuaderno',
        categoria: 'Papelería',
        costoUnitario: '2',
        stockMinimo: '3',
      ),
    );
    await repositorio.registrarMovimiento(
      productoId: cuaderno.id!,
      tipo: TipoMovimiento.entrada,
      cantidad: 10,
    );
    await base.close();

    base = StockEasyDatabase(NativeDatabase(archivo));
    repositorio = SqliteInventarioRepository(base);
    final activos = await repositorio.productosActivos();
    expect(activos.single.nombre, 'Cuaderno');
    expect(activos.single.stockActual, 10);
    expect(await repositorio.historial(), hasLength(1));
    await base.close();
  });
}
