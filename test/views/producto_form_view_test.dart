import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/app.dart';
import 'package:stockeasy/viewmodels/inventario_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;

  setUp(() => repo = RepositorioEnMemoria());

  Future<void> abrir(WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      StockEasyApp(inventario: InventarioViewModel(repo)),
    );
    await tester.pumpAndSettle();
  }

  Finder campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

  Future<void> llenar(
    WidgetTester tester, {
    String? nombre,
    String? categoria,
    String? costo,
    String? minimo,
  }) async {
    if (nombre != null) await tester.enterText(campo('Nombre'), nombre);
    if (categoria != null) {
      await tester.enterText(campo('Categoría').last, categoria);
    }
    if (costo != null) {
      await tester.enterText(campo('Costo unitario (USD)'), costo);
    }
    if (minimo != null) await tester.enterText(campo('Stock mínimo'), minimo);
  }

  testWidgets('BDD-01: registra desde el inventario y vuelve a la lista', (
    tester,
  ) async {
    await abrir(tester);

    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'El producto empieza con 0 unidades. Las existencias '
        'cambian con entradas y salidas.',
      ),
      findsOneWidget,
    );
    await llenar(
      tester,
      nombre: ' Lápiz ',
      categoria: ' Papelería ',
      costo: '0',
      minimo: '0',
    );
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();

    expect(find.text('StockEasy · Inventario'), findsOneWidget);
    expect(find.text('Lápiz'), findsOneWidget);
    expect(find.text('Stock: 0'), findsOneWidget);
    expect(find.textContaining('Costo unitario USD 0,00'), findsOneWidget);
    expect(find.text('Producto guardado.'), findsOneWidget);
  });

  testWidgets('BDD-02 y BDD-17: los errores aparecen bajo cada campo', (
    tester,
  ) async {
    await abrir(tester);
    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();

    await llenar(
      tester,
      nombre: '  ',
      categoria: '',
      costo: '0,101',
      minimo: '1,5',
    );
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();

    expect(find.text('El nombre es obligatorio.'), findsOneWidget);
    expect(find.text('La categoría es obligatoria.'), findsOneWidget);
    expect(
      find.text('El costo debe ser no negativo y tener hasta dos decimales.'),
      findsOneWidget,
    );
    expect(
      find.text('El stock mínimo debe ser un entero no negativo.'),
      findsOneWidget,
    );
    expect(find.text('Nuevo producto'), findsOneWidget);
    expect(repo.escrituras, 0);
  });

  testWidgets('BDD-03: edita con los datos actuales y conserva el stock', (
    tester,
  ) async {
    repo.sembrar('Cuaderno', stock: 5, costoCentavos: 200, minimo: 3);
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Editar Cuaderno'));
    await tester.pumpAndSettle();
    expect(find.text('Editar producto'), findsOneWidget);
    expect(find.text('2,00'), findsOneWidget);
    expect(find.textContaining('Stock actual: 5'), findsOneWidget);

    await llenar(
      tester,
      nombre: ' Cuaderno A4 ',
      categoria: ' Útiles ',
      costo: '4,5',
      minimo: '2',
    );
    await tester.tap(find.text('Guardar producto'));
    await tester.pumpAndSettle();

    expect(find.text('Cuaderno A4'), findsOneWidget);
    expect(find.text('Stock: 5'), findsOneWidget);
    expect(
      find.textContaining('Útiles · Costo unitario USD 4,50 · Mínimo 2'),
      findsOneWidget,
    );
  });

  testWidgets('cancelar vuelve sin guardar', (tester) async {
    repo.sembrar('Cuaderno');
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Editar Cuaderno'));
    await tester.pumpAndSettle();
    await llenar(tester, nombre: 'Otro');
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Otro'), findsNothing);
    expect(repo.escrituras, 0);
  });

  testWidgets('Enter en el último campo guarda el formulario', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();

    await llenar(tester, nombre: 'Jabón', categoria: 'Limpieza', costo: '1');
    await tester.enterText(campo('Stock mínimo'), '2');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('Jabón'), findsOneWidget);
  });
}
