import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'viewmodels/inventario_viewmodel.dart';
import 'views/inventario_view.dart';

/// Aplicación StockEasy. Recibe el ViewModel de Inventario ya construido.
class StockEasyApp extends StatelessWidget {
  const StockEasyApp({
    super.key,
    required this.inventario,
    this.almacenamiento,
    this.persistente = true,
  });

  final InventarioViewModel inventario;

  /// Mecanismo de almacenamiento elegido por Drift, para mostrarlo.
  final String? almacenamiento;
  final bool persistente;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockEasy',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        cardTheme: const CardThemeData(margin: EdgeInsets.zero),
        appBarTheme: const AppBarTheme(centerTitle: false),
      ),
      home: InventarioView(
        viewModel: inventario,
        almacenamiento: almacenamiento,
        persistente: persistente,
      ),
    );
  }
}

/// Pantalla que se muestra si no se pudo abrir la base local.
class ErrorDeInicio extends StatelessWidget {
  const ErrorDeInicio(this.detalle, {super.key});

  final String detalle;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockEasy',
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text(
                  'No se pudo abrir la base de datos local.',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SelectableText(detalle, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
