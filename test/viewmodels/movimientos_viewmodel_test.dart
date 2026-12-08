import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/movimiento.dart';
import 'package:stockeasy/models/producto.dart';
import 'package:stockeasy/repositories/inventario_repository.dart';
import 'package:stockeasy/viewmodels/movimientos_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;

  setUp(() => repo = RepositorioEnMemoria());

  Future<MovimientosViewModel> abrir({
    int? productoId,
    TipoMovimiento tipo = TipoMovimiento.entrada,
  }) async {
    final vm = MovimientosViewModel(repo, productoId: productoId, tipo: tipo);
    addTearDown(vm.dispose);
    await vm.cargar();
    return vm;
  }

  test('abre con el producto y el tipo elegidos en Inventario', () async {
    final cuaderno = repo.sembrar('Cuaderno', stock: 2);

    final vm = await abrir(
      productoId: cuaderno.id,
      tipo: TipoMovimiento.salida,
    );

    expect(vm.productoId, cuaderno.id);
    expect(vm.tipo, TipoMovimiento.salida);
  });

  test('BDD-09: una entrada válida suma y aparece en el historial', () async {
    final cuaderno = repo.sembrar('Cuaderno', stock: 2);
    final vm = await abrir(productoId: cuaderno.id);

    final ok = await vm.registrar(' 3 ');

    expect(ok, isTrue);
    expect(repo.producto(cuaderno.id!)!.stockActual, 5);
    expect(vm.historial.first.cantidad, 3);
    expect(vm.historial.first.tipo, TipoMovimiento.entrada);
    expect(vm.mensaje, 'Entrada de 3 registrada para Cuaderno. Stock: 5.');
    expect(vm.productoSeleccionado!.stockActual, 5);
  });

  test('BDD-10: una salida por todo el stock deja cero', () async {
    final cuaderno = repo.sembrar('Cuaderno', stock: 4);
    final vm = await abrir(
      productoId: cuaderno.id,
      tipo: TipoMovimiento.salida,
    );

    expect(await vm.registrar('4'), isTrue);

    expect(repo.producto(cuaderno.id!)!.stockActual, 0);
    expect(vm.mensaje, 'Salida de 4 registrada para Cuaderno. Stock: 0.');
  });

  test(
    'BDD-11: rechaza cantidades inválidas sin llamar al repositorio',
    () async {
      final cuaderno = repo.sembrar('Cuaderno', stock: 3);
      final vm = await abrir(productoId: cuaderno.id);

      for (final tipo in TipoMovimiento.values) {
        vm.seleccionarTipo(tipo);
        for (final cantidad in ['0', '-1', '1,5']) {
          expect(await vm.registrar(cantidad), isFalse);
          expect(vm.errorCantidad, isNotNull);
        }
      }

      expect(repo.escrituras, 0);
      expect(repo.producto(cuaderno.id!)!.stockActual, 3);
    },
  );

  test(
    'BDD-11 y RNF-03: una salida excesiva indica stock insuficiente',
    () async {
      final cuaderno = repo.sembrar('Cuaderno', stock: 3);
      final vm = await abrir(
        productoId: cuaderno.id,
        tipo: TipoMovimiento.salida,
      );

      expect(await vm.registrar('4'), isFalse);

      expect(vm.error, MotivoRechazo.stockInsuficiente.mensaje);
      expect(vm.error, contains('Stock insuficiente'));
      expect(repo.producto(cuaderno.id!)!.stockActual, 3);
      expect(vm.historial, isEmpty);
    },
  );

  test('exige elegir un producto', () async {
    repo.sembrar('Cuaderno');
    final vm = await abrir();

    expect(await vm.registrar('1'), isFalse);
    expect(vm.error, 'Selecciona un producto.');
    expect(repo.escrituras, 0);
  });

  test('BDD-19: los archivados quedan fuera de las opciones', () async {
    final cuaderno = repo.sembrar('Cuaderno');
    repo.sembrar('Lápiz');
    await repo.registrarMovimiento(
      productoId: cuaderno.id!,
      tipo: TipoMovimiento.entrada,
      cantidad: 1,
    );
    await repo.registrarMovimiento(
      productoId: cuaderno.id!,
      tipo: TipoMovimiento.salida,
      cantidad: 1,
    );
    await repo.archivarProducto(cuaderno.id!);

    final vm = await abrir(productoId: cuaderno.id);

    expect(vm.opcionesProducto.map((p) => p.nombre), ['Lápiz']);
    expect(vm.productoId, isNull);
    expect(vm.historial, hasLength(2));
  });

  test(
    'BDD-04 y BDD-12: el historial incluye archivados y se filtra',
    () async {
      final cuaderno = repo.sembrar('Cuaderno');
      final lapiz = repo.sembrar('Lápiz');
      for (final (p, t) in [
        (cuaderno, TipoMovimiento.entrada),
        (cuaderno, TipoMovimiento.salida),
        (lapiz, TipoMovimiento.entrada),
      ]) {
        await repo.registrarMovimiento(productoId: p.id!, tipo: t, cantidad: 2);
      }
      await repo.archivarProducto(cuaderno.id!);
      final vm = await abrir();

      expect(vm.opcionesHistorial.map((o) => o.etiqueta), [
        'Cuaderno (archivado)',
        'Lápiz',
      ]);
      vm.filtrarHistorial(cuaderno.id);
      expect(vm.historialVisible, hasLength(2));
      expect(
        vm.historialVisible.every((m) => m.productoNombre == 'Cuaderno'),
        isTrue,
      );
      vm.filtrarHistorial(null);
      expect(vm.historialVisible, hasLength(3));
    },
  );

  test(
    'si falla la recarga se informa que el movimiento quedó guardado',
    () async {
      final cuaderno = repo.sembrar('Cuaderno', stock: 1);
      final vm = await abrir(productoId: cuaderno.id);
      repo.fallarCargas = true;

      final ok = await vm.registrar('2');

      expect(ok, isTrue);
      expect(repo.producto(cuaderno.id!)!.stockActual, 3);
      expect(vm.error, contains('quedó guardado'));
      repo.fallarCargas = false;
      await vm.cargar();
      expect(vm.error, isNull);
      expect(vm.historial, hasLength(1));
    },
  );

  test('el historial se puede abrir con el inventario vacío', () async {
    final vm = await abrir();

    expect(vm.opcionesProducto, isEmpty);
    expect(vm.historial, isEmpty);
    expect(vm.error, isNull);
  });

  test('productoSeleccionado devuelve el activo elegido', () async {
    final Producto lapiz = repo.sembrar('Lápiz', stock: 7);
    final vm = await abrir();

    vm.seleccionarProducto(lapiz.id);

    expect(vm.productoSeleccionado!.nombre, 'Lápiz');
  });
}
