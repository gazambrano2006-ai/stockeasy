import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/producto.dart';
import 'package:stockeasy/repositories/inventario_repository.dart';
import 'package:stockeasy/viewmodels/producto_form_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;

  setUp(() => repo = RepositorioEnMemoria());

  Future<bool> guardar(
    ProductoFormViewModel vm, {
    String nombre = 'Cuaderno',
    String categoria = 'Papelería',
    String costo = '2',
    String minimo = '3',
  }) {
    return vm.guardar(
      nombre: nombre,
      categoria: categoria,
      costoUnitario: costo,
      stockMinimo: minimo,
    );
  }

  group('Registro (RF-01)', () {
    test('BDD-01: guarda textos recortados con costo y mínimo cero', () async {
      final vm = ProductoFormViewModel(repo);

      final ok = await guardar(
        vm,
        nombre: ' Lápiz ',
        categoria: ' Papelería ',
        costo: '0',
        minimo: '0',
      );

      expect(ok, isTrue);
      final guardado = (await repo.productosActivos()).single;
      expect(guardado.nombre, 'Lápiz');
      expect(guardado.categoria, 'Papelería');
      expect(guardado.costoCentavos, 0);
      expect(guardado.stockActual, 0);
      expect(vm.esEdicion, isFalse);
    });

    test(
      'BDD-02 y BDD-17: cada dato inválido se rechaza sin guardar',
      () async {
        final casos = <CampoProducto, Map<String, String>>{
          CampoProducto.costo: {'costo': '-1'},
          CampoProducto.stockMinimo: {'minimo': '1,5'},
          CampoProducto.nombre: {'nombre': '   '},
          CampoProducto.categoria: {'categoria': ''},
        };
        for (final caso in casos.entries) {
          final vm = ProductoFormViewModel(repo);
          final datos = caso.value;

          final ok = await guardar(
            vm,
            nombre: datos['nombre'] ?? 'Cuaderno',
            categoria: datos['categoria'] ?? 'Papelería',
            costo: datos['costo'] ?? '2',
            minimo: datos['minimo'] ?? '3',
          );

          expect(ok, isFalse, reason: '${caso.key}');
          expect(vm.errores.keys, [caso.key]);
        }
        for (final costo in ['0,101']) {
          final vm = ProductoFormViewModel(repo);
          expect(await guardar(vm, costo: costo), isFalse);
        }
        for (final minimo in ['-1']) {
          final vm = ProductoFormViewModel(repo);
          expect(await guardar(vm, minimo: minimo), isFalse);
        }
        expect(repo.escrituras, 0);
        expect(await repo.productosActivos(), isEmpty);
      },
    );

    test('muestra a la vez los errores de todos los campos', () async {
      final vm = ProductoFormViewModel(repo);

      await guardar(vm, nombre: '', categoria: ' ', costo: 'x', minimo: '-1');

      expect(vm.errores.keys.toSet(), CampoProducto.values.toSet());
      expect(vm.errores[CampoProducto.nombre], 'El nombre es obligatorio.');
    });

    test('al corregir y guardar se borran los errores anteriores', () async {
      final vm = ProductoFormViewModel(repo);
      await guardar(vm, nombre: '');
      expect(vm.errores, isNotEmpty);

      expect(await guardar(vm), isTrue);
      expect(vm.errores, isEmpty);
    });
  });

  group('Edición (RF-02)', () {
    test('BDD-03: guarda los cambios y conserva las existencias', () async {
      final cuaderno = repo.sembrar('Cuaderno', stock: 5);
      final vm = ProductoFormViewModel(repo, original: cuaderno);

      expect(vm.esEdicion, isTrue);
      expect(vm.costoInicial, '2,00');
      final ok = await guardar(
        vm,
        nombre: ' Cuaderno A4 ',
        categoria: ' Útiles ',
        costo: '4,5',
        minimo: '2',
      );

      expect(ok, isTrue);
      final editado = repo.producto(cuaderno.id!)!;
      expect(editado.nombre, 'Cuaderno A4');
      expect(editado.categoria, 'Útiles');
      expect(editado.costoCentavos, 450);
      expect(editado.stockMinimo, 2);
      expect(editado.stockActual, 5);
    });

    test(
      'BDD-02: una edición inválida conserva los datos anteriores',
      () async {
        final cuaderno = repo.sembrar('Cuaderno', stock: 5);
        final vm = ProductoFormViewModel(repo, original: cuaderno);

        for (final costo in ['-1', '0,101']) {
          expect(await guardar(vm, costo: costo), isFalse);
        }
        expect(await guardar(vm, nombre: ' '), isFalse);

        expect(repo.producto(cuaderno.id!)!.costoCentavos, 200);
        expect(repo.producto(cuaderno.id!)!.nombre, 'Cuaderno');
        expect(repo.escrituras, 0);
      },
    );

    test('un rechazo del repositorio se muestra como error general', () async {
      final cuaderno = repo.sembrar('Cuaderno', archivado: true);
      final vm = ProductoFormViewModel(repo, original: cuaderno);

      expect(await guardar(vm), isFalse);
      expect(vm.error, MotivoRechazo.productoArchivado.mensaje);
    });
  });

  test('no admite un segundo envío mientras guarda', () async {
    final lento = _RepositorioLento();
    final vm = ProductoFormViewModel(lento);

    final primero = guardar(vm);
    expect(vm.guardando, isTrue);
    expect(await guardar(vm), isFalse);
    lento.liberar.complete();

    expect(await primero, isTrue);
    expect(lento.registros, 1);
    expect(vm.guardando, isFalse);
  });
}

class _RepositorioLento extends RepositorioEnMemoria {
  final liberar = Completer<void>();
  int registros = 0;

  @override
  Future<Producto> registrarProducto(Producto producto) async {
    registros++;
    await liberar.future;
    return super.registrarProducto(producto);
  }
}
