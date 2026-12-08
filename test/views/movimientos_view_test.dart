import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/app.dart';
import 'package:stockeasy/models/movimiento.dart';
import 'package:stockeasy/viewmodels/inventario_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;

  setUp(() => repo = RepositorioEnMemoria());

  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1300, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      StockEasyApp(inventario: InventarioViewModel(repo)),
    );
    await tester.pumpAndSettle();
  }

  Finder cantidad() => find.widgetWithText(TextField, 'Cantidad');

  testWidgets('RNF-03: el inventario ofrece registrar entrada y salida', (
    tester,
  ) async {
    await abrir(tester);

    expect(find.text('Nuevo producto'), findsOneWidget);
    expect(find.text('Registrar entrada'), findsOneWidget);
    expect(find.text('Registrar salida'), findsOneWidget);
  });

  testWidgets('BDD-09: entrada desde la tarjeta del producto', (tester) async {
    repo.sembrar('Cuaderno', stock: 2);
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Registrar entrada de Cuaderno'));
    await tester.pumpAndSettle();
    expect(find.text('Movimientos e historial'), findsOneWidget);
    expect(find.text('Cuaderno (stock 2)'), findsOneWidget);

    await tester.enterText(cantidad(), '3');
    await tester.tap(find.widgetWithText(FilledButton, 'Registrar entrada'));
    await tester.pumpAndSettle();

    expect(
      find.text('Entrada de 3 registrada para Cuaderno. Stock: 5.'),
      findsOneWidget,
    );
    expect(find.text('Cuaderno (stock 5)'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(DataTable), matching: find.text('3')),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Stock: 5'), findsOneWidget);
  });

  testWidgets('BDD-11: salida excesiva muestra stock insuficiente', (
    tester,
  ) async {
    repo.sembrar('Cuaderno', stock: 3);
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Registrar salida de Cuaderno'));
    await tester.pumpAndSettle();
    await tester.enterText(cantidad(), '4');
    await tester.tap(find.widgetWithText(FilledButton, 'Registrar salida'));
    await tester.pumpAndSettle();

    expect(
      find.text('Stock insuficiente para registrar la salida.'),
      findsOneWidget,
    );
    expect(find.text('Aún no hay movimientos registrados.'), findsOneWidget);
    expect(repo.producto(1)!.stockActual, 3);
  });

  testWidgets('BDD-11: una cantidad fraccionaria se marca en el campo', (
    tester,
  ) async {
    repo.sembrar('Cuaderno', stock: 3);
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Registrar entrada de Cuaderno'));
    await tester.pumpAndSettle();
    await tester.enterText(cantidad(), '1,5');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(
      find.text('La cantidad debe ser un número entero positivo.'),
      findsOneWidget,
    );
    expect(repo.escrituras, 0);
  });

  testWidgets('cambia entre entrada y salida con el selector', (tester) async {
    repo.sembrar('Cuaderno', stock: 3);
    await abrir(tester);
    await tester.tap(find.text('Registrar entrada'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(SegmentedButton<TipoMovimiento>, 'Salida'),
    );
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(FilledButton, 'Registrar salida'),
      findsOneWidget,
    );
  });

  testWidgets('BDD-04: el historial muestra archivados y filtra', (
    tester,
  ) async {
    final cuaderno = repo.sembrar('Cuaderno');
    final lapiz = repo.sembrar('Lápiz');
    await repo.registrarMovimiento(
      productoId: cuaderno.id!,
      tipo: TipoMovimiento.entrada,
      cantidad: 2,
    );
    await repo.registrarMovimiento(
      productoId: cuaderno.id!,
      tipo: TipoMovimiento.salida,
      cantidad: 2,
    );
    await repo.registrarMovimiento(
      productoId: lapiz.id!,
      tipo: TipoMovimiento.entrada,
      cantidad: 9,
    );
    await repo.archivarProducto(cuaderno.id!);
    await abrir(tester);

    await tester.tap(find.text('Movimientos e historial'));
    await tester.pumpAndSettle();
    expect(find.text('Cuaderno (archivado)'), findsNWidgets(2));
    expect(find.text('Lápiz (stock 9)'), findsNothing);

    await tester.tap(find.text('Todos los productos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuaderno (archivado)').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(DataTable), matching: find.text('Lápiz')),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(DataTable),
        matching: find.text('Cuaderno (archivado)'),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('sin productos activos se puede consultar el historial', (
    tester,
  ) async {
    await abrir(tester);

    await tester.tap(find.text('Movimientos e historial'));
    await tester.pumpAndSettle();

    expect(
      find.text('No hay productos activos. Registra uno desde el inventario.'),
      findsOneWidget,
    );
    expect(find.text('Aún no hay movimientos registrados.'), findsOneWidget);
  });
}
