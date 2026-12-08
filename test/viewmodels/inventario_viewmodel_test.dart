import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/viewmodels/inventario_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;
  late InventarioViewModel vm;

  setUp(() {
    repo = RepositorioEnMemoria();
    vm = InventarioViewModel(repo);
  });

  tearDown(() => vm.dispose());

  List<String> nombres() => vm.productos.map((p) => p.nombre).toList();

  test('BDD-15: con el inventario vacío la lista está vacía', () async {
    await vm.cargar();

    expect(vm.productos, isEmpty);
    expect(vm.inventarioVacio, isTrue);
    expect(vm.valorTotalCentavos, BigInt.zero);
  });

  test('cargar avisa a la vista al empezar y al terminar', () async {
    var avisos = 0;
    vm.addListener(() => avisos++);

    final carga = vm.cargar();
    expect(vm.cargando, isTrue);
    await carga;

    expect(vm.cargando, isFalse);
    expect(avisos, 2);
  });

  test(
    'BDD-06: muestra las existencias de los activos, incluso cero',
    () async {
      repo.sembrar('Cuaderno', stock: 6);
      repo.sembrar('Lápiz');

      await vm.cargar();

      expect(vm.productos.map((p) => '${p.nombre}:${p.stockActual}'), [
        'Cuaderno:6',
        'Lápiz:0',
      ]);
    },
  );

  test('BDD-07: busca por fragmento sin distinguir mayúsculas', () async {
    repo.sembrar('Cuaderno');
    repo.sembrar('Lápiz');
    await vm.cargar();

    for (final texto in ['cuad', 'CUAD', 'der', '  cuad ']) {
      vm.buscar(texto);
      expect(nombres(), ['Cuaderno'], reason: 'Búsqueda: "$texto"');
    }
    vm.buscar('Tijeras');
    expect(nombres(), isEmpty);
    vm.limpiarBusqueda();
    expect(nombres(), ['Cuaderno', 'Lápiz']);
  });

  test('BDD-08: filtra por categoría', () async {
    repo.sembrar('Cuaderno');
    repo.sembrar('Lápiz');
    repo.sembrar('Jabón', categoria: 'Limpieza');
    await vm.cargar();

    expect(vm.categorias, ['Limpieza', 'Papelería']);
    vm.seleccionarCategoria('Papelería');
    expect(nombres(), ['Cuaderno', 'Lápiz']);
    vm.seleccionarCategoria(null);
    expect(nombres(), hasLength(3));
  });

  test('BDD-13: alerta con stock 3, 2 y 0/0; sin alerta con 4', () async {
    repo.sembrar('Cuatro', stock: 4, minimo: 3);
    repo.sembrar('Tres', stock: 3, minimo: 3);
    repo.sembrar('Dos', stock: 2, minimo: 3);
    repo.sembrar('Cero', stock: 0, minimo: 0);

    await vm.cargar();

    expect(vm.alertas.map((p) => p.nombre), ['Cero', 'Dos', 'Tres']);
  });

  test('BDD-14: el total usa el costo vigente de los activos', () async {
    final cuaderno = repo.sembrar('Cuaderno', costoCentavos: 200, stock: 3);
    repo.sembrar('Lápiz', costoCentavos: 400, stock: 2);
    await vm.cargar();
    expect(vm.valorTotalCentavos, BigInt.from(1400));

    await repo.actualizarProducto(
      cuaderno.editar(
        nombre: 'Cuaderno',
        categoria: 'Papelería',
        costoUnitario: '3',
        stockMinimo: '3',
      ),
    );
    await vm.cargar();

    expect(vm.valorTotalCentavos, BigInt.from(1700));
  });

  test('BDD-18: el archivado queda fuera de lista, búsqueda, filtro, '
      'alertas y total', () async {
    repo.sembrar('Cuaderno', costoCentavos: 200, minimo: 3, archivado: true);
    repo.sembrar('Lápiz', costoCentavos: 125, stock: 2, minimo: 2);
    await vm.cargar();

    expect(nombres(), ['Lápiz']);
    vm.buscar('cuad');
    expect(nombres(), isEmpty);
    vm.limpiarBusqueda();
    vm.seleccionarCategoria('Papelería');
    expect(nombres(), ['Lápiz']);
    expect(vm.alertas.map((p) => p.nombre), ['Lápiz']);
    expect(vm.valorTotalCentavos, BigInt.from(250));
  });

  test('el total y las alertas no dependen de la búsqueda', () async {
    repo.sembrar('Cuaderno', costoCentavos: 200, stock: 1);
    repo.sembrar('Lápiz', costoCentavos: 100, stock: 1);
    await vm.cargar();

    vm.buscar('lápiz');

    expect(vm.valorTotalCentavos, BigInt.from(300));
    expect(vm.alertas, hasLength(2));
  });

  test('BDD-04: archivar con stock cero lo saca del inventario', () async {
    final cuaderno = repo.sembrar('Cuaderno');
    await vm.cargar();

    final ok = await vm.archivar(cuaderno);

    expect(ok, isTrue);
    expect(vm.productos, isEmpty);
    expect(vm.mensaje, contains('Cuaderno'));
    expect(vm.error, isNull);
  });

  test('BDD-05: archivar con stock positivo muestra el motivo', () async {
    final cuaderno = repo.sembrar('Cuaderno', stock: 1);
    await vm.cargar();

    final ok = await vm.archivar(cuaderno);

    expect(ok, isFalse);
    expect(vm.error, 'Solo se puede archivar un producto con stock cero.');
    expect(vm.productos.single.stockActual, 1);
  });

  test('si se archiva el último de una categoría se quita el filtro', () async {
    final jabon = repo.sembrar('Jabón', categoria: 'Limpieza');
    repo.sembrar('Lápiz');
    await vm.cargar();
    vm.seleccionarCategoria('Limpieza');

    await vm.archivar(jabon);

    expect(vm.categoria, isNull);
    expect(nombres(), ['Lápiz']);
  });

  test('un error de lectura se informa y se puede reintentar', () async {
    repo.sembrar('Cuaderno');
    repo.fallarCargas = true;

    await vm.cargar();
    expect(vm.error, isNotNull);
    expect(vm.cargando, isFalse);

    repo.fallarCargas = false;
    await vm.cargar();
    expect(vm.error, isNull);
    expect(nombres(), ['Cuaderno']);
  });
}
