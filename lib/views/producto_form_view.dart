import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../viewmodels/producto_form_viewmodel.dart';

/// Formulario compartido para registrar y editar productos.
///
/// Al guardar con éxito vuelve al inventario con `true`. Con datos
/// inválidos permanece abierto y muestra el error bajo cada campo.
class ProductoFormView extends StatefulWidget {
  const ProductoFormView({super.key, required this.viewModel});

  final ProductoFormViewModel viewModel;

  @override
  State<ProductoFormView> createState() => _ProductoFormViewState();
}

class _ProductoFormViewState extends State<ProductoFormView> {
  late final _nombre = TextEditingController(text: vm.nombreInicial);
  late final _categoria = TextEditingController(text: vm.categoriaInicial);
  late final _costo = TextEditingController(text: vm.costoInicial);
  late final _minimo = TextEditingController(text: vm.minimoInicial);

  ProductoFormViewModel get vm => widget.viewModel;

  @override
  void dispose() {
    for (final c in [_nombre, _categoria, _costo, _minimo]) {
      c.dispose();
    }
    vm.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final ok = await vm.guardar(
      nombre: _nombre.text,
      categoria: _categoria.text,
      costoUnitario: _costo.text,
      stockMinimo: _minimo.text,
    );
    if (ok && mounted) Navigator.pop(context, true);
  }

  Widget _campo(
    TextEditingController controlador,
    CampoProducto campo,
    String etiqueta, {
    String? ayuda,
    TextInputType? teclado,
    bool ultimo = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controlador,
        keyboardType: teclado,
        textInputAction: ultimo ? TextInputAction.done : TextInputAction.next,
        onSubmitted: ultimo ? (_) => _guardar() : null,
        decoration: InputDecoration(
          labelText: etiqueta,
          helperText: ayuda,
          errorText: vm.errores[campo],
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final original = vm.original;
    return Scaffold(
      appBar: AppBar(
        title: Text(vm.esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              // La página mezcla tarjetas y espaciadores: no es una lista
              // homogénea, así que no se numeran sus hijos para el lector.
              addSemanticIndexes: false,
              padding: const EdgeInsets.all(16),
              children: [
                _campo(_nombre, CampoProducto.nombre, 'Nombre'),
                _campo(_categoria, CampoProducto.categoria, 'Categoría'),
                _campo(
                  _costo,
                  CampoProducto.costo,
                  'Costo unitario (USD)',
                  ayuda: 'Hasta dos decimales, por ejemplo 4,50',
                  teclado: const TextInputType.numberWithOptions(decimal: true),
                ),
                _campo(
                  _minimo,
                  CampoProducto.stockMinimo,
                  'Stock mínimo',
                  ayuda: 'Número entero, cero o mayor',
                  teclado: TextInputType.number,
                  ultimo: true,
                ),
                Text(
                  original == null
                      ? 'El producto empieza con 0 unidades. Las existencias '
                            'cambian con entradas y salidas.'
                      : 'Stock actual: ${original.stockActual}. Se modifica '
                            'solo con entradas y salidas.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (vm.error case final error?)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: vm.guardando
                          ? null
                          : () => Navigator.pop(context, false),
                      child: const Text('Cancelar'),
                    ),
                    const SizedBox(width: 8),
                    FilledButton.icon(
                      onPressed: vm.guardando ? null : _guardar,
                      icon: vm.guardando
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: const Text('Guardar producto'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
