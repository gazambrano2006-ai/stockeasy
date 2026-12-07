// BDD-15 de extremo a extremo dentro de Flutter: vistas, ViewModels,
// repositorio y SQLite real. La reapertura se prueba con un archivo.
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/app.dart';
import 'package:stockeasy/repositories/sqlite_inventario_repository.dart';
import 'package:stockeasy/services/sqlite_service.dart';
import 'package:stockeasy/viewmodels/inventario_viewmodel.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);

  testWidgets('BDD-15: flujo completo de Cuaderno con SQLite', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1300, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final carpeta = await tester.runAsync(
      () => Directory.systemTemp.createTemp('stockeasy_bdd15_'),
    );
    final archivo = File('${carpeta!.path}/stockeasy.sqlite');
    addTearDown(() => carpeta.deleteSync(recursive: true));

    // Las operaciones de SQLite son reales, así que se espera con runAsync.
    Future<void> esperar() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
      }
    }

    Future<StockEasyDatabase> abrirApp() async {
      final db = StockEasyDatabase(NativeDatabase(archivo));
      await tester.pumpWidget(
        StockEasyApp(
          key: UniqueKey(),
          inventario: InventarioViewModel(SqliteInventarioRepository(db)),
        ),
      );
      await esperar();
      return db;
    }

    Finder campo(String etiqueta) => find.widgetWithText(TextField, etiqueta);

    var db = await abrirApp();
    expect(
      find.text('No hay productos activos en el inventario.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Nuevo producto'));
    await tester.pumpAndSettle();
    await tester.enterText(campo('Nombre'), 'Cuaderno');
    await tester.enterText(campo('Categoría').last, 'Papelería');
    await tester.enterText(campo('Costo unitario (USD)'), '2,00');
    await tester.enterText(campo('Stock mínimo'), '3');
    await tester.tap(find.text('Guardar producto'));
    await esperar();
    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Stock: 0'), findsOneWidget);

    Future<void> mover(String tipo, String cantidad) async {
      await tester.tap(find.bySemanticsLabel('Registrar $tipo de Cuaderno'));
      await esperar();
      await tester.enterText(campo('Cantidad'), cantidad);
      await tester.tap(find.widgetWithText(FilledButton, 'Registrar $tipo'));
      await esperar();
    }

    await mover('entrada', '10');
    await tester.tap(find.byType(BackButton));
    await esperar();
    expect(find.text('Stock: 10'), findsOneWidget);
    expect(find.text('Stock bajo'), findsNothing);

    await mover('salida', '7');
    await tester.tap(find.byType(BackButton));
    await esperar();
    expect(find.text('Stock: 3'), findsOneWidget);
    expect(find.text('Stock bajo'), findsOneWidget);
    expect(find.text('USD 6,00'), findsOneWidget);

    await mover('salida', '4');
    expect(
      find.text('Stock insuficiente para registrar la salida.'),
      findsOneWidget,
    );
    final tabla = find.byType(DataTable);
    expect(
      find.descendant(of: tabla, matching: find.text('10')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tabla, matching: find.text('7')),
      findsOneWidget,
    );
    expect(find.descendant(of: tabla, matching: find.text('4')), findsNothing);
    await tester.tap(find.byType(BackButton));
    await esperar();

    // Cerrar y volver a abrir la aplicación con la misma base.
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
    db = await abrirApp();
    expect(find.text('Stock: 3'), findsOneWidget);
    await tester.tap(find.text('Movimientos e historial'));
    await esperar();
    expect(
      find.descendant(of: tabla, matching: find.text('Salida')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: tabla, matching: find.text('Entrada')),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(db.close);
  });
}
