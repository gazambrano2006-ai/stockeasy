import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/app.dart';
import 'package:stockeasy/viewmodels/inventario_viewmodel.dart';

import '../support/repositorio_en_memoria.dart';

void main() {
  late RepositorioEnMemoria repo;

  setUp(() => repo = RepositorioEnMemoria());

  Future<void> abrir(WidgetTester tester, {bool persistente = true}) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      StockEasyApp(
        inventario: InventarioViewModel(repo),
        almacenamiento: 'OPFS (opfsShared)',
        persistente: persistente,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('con el inventario vacío muestra el aviso y USD 0,00', (
    tester,
  ) async {
    await abrir(tester);

    expect(find.text('StockEasy · Inventario'), findsOneWidget);
    expect(
      find.text('No hay productos activos en el inventario.'),
      findsOneWidget,
    );
    expect(find.text('USD 0,00'), findsOneWidget);
    expect(find.textContaining('OPFS (opfsShared)'), findsOneWidget);
  });

  testWidgets('BDD-06 y BDD-13: existencias, costo y alerta como texto', (
    tester,
  ) async {
    repo.sembrar('Cuaderno', stock: 6, minimo: 3, costoCentavos: 200);
    repo.sembrar('Lápiz', stock: 0, minimo: 3, costoCentavos: 125);

    await abrir(tester);

    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Stock: 6'), findsOneWidget);
    expect(find.text('Stock: 0'), findsOneWidget);
    expect(find.textContaining('Costo unitario USD 1,25'), findsOneWidget);
    expect(find.text('Stock bajo'), findsOneWidget);
    expect(
      find.text('Stock bajo: Lápiz, 0 unidades (mínimo 3)'),
      findsOneWidget,
    );
    expect(find.text('USD 12,00'), findsOneWidget);
  });

  testWidgets('BDD-16: muestra costo USD 0,10 y total USD 0,30', (
    tester,
  ) async {
    repo.sembrar('Etiqueta', costoCentavos: 10, stock: 3, minimo: 0);

    await abrir(tester);

    expect(find.textContaining('Costo unitario USD 0,10'), findsOneWidget);
    expect(find.text('USD 0,30'), findsOneWidget);
  });

  testWidgets('BDD-07: la búsqueda filtra y se puede limpiar', (tester) async {
    repo.sembrar('Cuaderno');
    repo.sembrar('Lápiz');
    await abrir(tester);

    await tester.enterText(find.byType(TextField), 'CUAD');
    await tester.pump();
    expect(find.text('Lápiz'), findsNothing);
    expect(find.text('Cuaderno'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Tijeras');
    await tester.pump();
    expect(
      find.text('Ningún producto activo coincide con la búsqueda.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Limpiar búsqueda'));
    await tester.pump();
    expect(find.text('Lápiz'), findsOneWidget);
    expect(find.text('Cuaderno'), findsOneWidget);
  });

  testWidgets('BDD-08: el filtro por categoría excluye otras', (tester) async {
    repo.sembrar('Cuaderno');
    repo.sembrar('Jabón', categoria: 'Limpieza');
    await abrir(tester);

    await tester.tap(find.text('Todas las categorías'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Papelería').last);
    await tester.pumpAndSettle();

    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Jabón'), findsNothing);
  });

  testWidgets('BDD-04: archivar con confirmación quita el producto', (
    tester,
  ) async {
    repo.sembrar('Cuaderno');
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Archivar Cuaderno'));
    await tester.pumpAndSettle();
    expect(find.text('¿Archivar Cuaderno?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Archivar'));
    await tester.pumpAndSettle();

    expect(find.text('Stock: 0'), findsNothing);
    expect(find.textContaining('quedó archivado'), findsOneWidget);
    expect(repo.producto(1)!.archivado, isTrue);
  });

  testWidgets('cancelar el archivo no cambia nada', (tester) async {
    repo.sembrar('Cuaderno');
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Archivar Cuaderno'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    expect(repo.producto(1)!.archivado, isFalse);
    expect(repo.escrituras, 0);
  });

  testWidgets('BDD-05: con stock positivo se muestra el motivo', (
    tester,
  ) async {
    repo.sembrar('Cuaderno', stock: 1);
    await abrir(tester);

    await tester.tap(find.bySemanticsLabel('Archivar Cuaderno'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Archivar'));
    await tester.pumpAndSettle();

    expect(
      find.text('Solo se puede archivar un producto con stock cero.'),
      findsOneWidget,
    );
    expect(find.text('Stock: 1'), findsOneWidget);
  });

  testWidgets('un error de lectura ofrece reintentar', (tester) async {
    repo.sembrar('Cuaderno');
    repo.fallarCargas = true;
    await abrir(tester);

    expect(
      find.textContaining('No se pudo leer el inventario'),
      findsOneWidget,
    );

    repo.fallarCargas = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Cuaderno'), findsOneWidget);
  });

  testWidgets('avisa si la base no es persistente', (tester) async {
    await abrir(tester, persistente: false);

    expect(find.textContaining('no permitió guardar la base'), findsOneWidget);
  });

  testWidgets('ErrorDeInicio muestra el detalle', (tester) async {
    await tester.pumpWidget(const ErrorDeInicio('sqlite3.wasm no encontrado'));

    expect(
      find.text('No se pudo abrir la base de datos local.'),
      findsOneWidget,
    );
    expect(find.text('sqlite3.wasm no encontrado'), findsOneWidget);
  });
}
