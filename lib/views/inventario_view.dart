import 'package:flutter/material.dart';

import '../models/movimiento.dart';
import '../models/producto.dart';
import '../utils/formato.dart';
import '../viewmodels/inventario_viewmodel.dart';
import '../widgets/alerta_stock.dart';
import '../widgets/importe_usd.dart';
import 'movimientos_view.dart';
import 'producto_form_view.dart';

/// Pantalla inicial: inventario activo, búsqueda, filtro, alertas y total.
class InventarioView extends StatefulWidget {
  const InventarioView({
    super.key,
    required this.viewModel,
    this.almacenamiento,
    this.persistente = true,
  });

  final InventarioViewModel viewModel;
  final String? almacenamiento;
  final bool persistente;

  @override
  State<InventarioView> createState() => _InventarioViewState();
}

class _InventarioViewState extends State<InventarioView> {
  final _busqueda = TextEditingController();

  InventarioViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.cargar();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    super.dispose();
  }

  void _avisar(String texto, {bool esError = false}) {
    final colores = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          backgroundColor: esError ? colores.error : null,
        ),
      );
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductoFormView(viewModel: vm.crearFormulario(producto)),
      ),
    );
    if (guardado != true || !mounted) return;
    await vm.cargar();
    if (mounted) _avisar('Producto guardado.');
  }

  Future<void> _abrirMovimientos({
    Producto? producto,
    TipoMovimiento tipo = TipoMovimiento.entrada,
  }) async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => MovimientosView(
          viewModel: vm.crearMovimientos(producto: producto, tipo: tipo),
        ),
      ),
    );
    // Al volver se recargan existencias, alertas y total.
    if (mounted) await vm.cargar();
  }

  Future<void> _archivar(Producto producto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Archivar ${producto.nombre}?'),
        content: const Text(
          'El producto saldrá del inventario activo y no podrá recibir '
          'movimientos. Su historial se conserva. El MVP no permite '
          'reactivarlo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archivar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;
    await vm.archivar(producto);
    if (!mounted) return;
    if (vm.error case final error?) {
      _avisar(error, esError: true);
    } else if (vm.mensaje case final mensaje?) {
      _avisar(mensaje);
    }
    vm.descartarAvisos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StockEasy · Inventario'),
        actions: [
          TextButton.icon(
            onPressed: _abrirMovimientos,
            icon: const Icon(Icons.history),
            label: const Text('Movimientos e historial'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: ListView(
              // La página mezcla tarjetas y espaciadores: no es una lista
              // homogénea, así que no se numeran sus hijos para el lector.
              addSemanticIndexes: false,
              padding: const EdgeInsets.all(16),
              children: [
                if (!widget.persistente) const _AvisoMemoria(),
                _Resumen(vm: vm),
                const SizedBox(height: 16),
                if (vm.alertas.isNotEmpty) ...[
                  _PanelAlertas(alertas: vm.alertas),
                  const SizedBox(height: 16),
                ],
                _Acciones(
                  onNuevo: _abrirFormulario,
                  onEntrada: () => _abrirMovimientos(),
                  onSalida: () =>
                      _abrirMovimientos(tipo: TipoMovimiento.salida),
                ),
                const SizedBox(height: 16),
                _Filtros(vm: vm, busqueda: _busqueda),
                const SizedBox(height: 12),
                ..._lista(context),
                const SizedBox(height: 24),
                if (widget.almacenamiento case final modo?)
                  Text(
                    'Datos guardados en este navegador con SQLite '
                    'WebAssembly · $modo',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _lista(BuildContext context) {
    if (vm.cargando && vm.inventarioVacio) {
      return const [Center(child: CircularProgressIndicator())];
    }
    if (vm.error case final error? when vm.inventarioVacio) {
      return [
        Text(
          error,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: vm.cargar, child: const Text('Reintentar')),
      ];
    }
    if (vm.inventarioVacio) {
      return const [_Vacio('No hay productos activos en el inventario.')];
    }
    final productos = vm.productos;
    if (productos.isEmpty) {
      return const [_Vacio('Ningún producto activo coincide con la búsqueda.')];
    }
    return [
      for (final p in productos) ...[
        _TarjetaProducto(
          producto: p,
          onEditar: () => _abrirFormulario(p),
          onEntrada: () => _abrirMovimientos(producto: p),
          onSalida: () =>
              _abrirMovimientos(producto: p, tipo: TipoMovimiento.salida),
          onArchivar: () => _archivar(p),
        ),
        const SizedBox(height: 8),
      ],
    ];
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.vm});

  final InventarioViewModel vm;

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).textTheme.headlineSmall;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        _Dato(
          titulo: 'Valor total del inventario',
          valor: ImporteUsd(vm.valorTotalCentavos, estilo: estilo),
        ),
        _Dato(
          titulo: 'Productos activos',
          valor: Text('${vm.totalActivos}', style: estilo),
        ),
        _Dato(
          titulo: 'Alertas de stock bajo',
          valor: Text('${vm.alertas.length}', style: estilo),
        ),
      ],
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.titulo, required this.valor});

  final String titulo;
  final Widget valor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                valor,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelAlertas extends StatelessWidget {
  const _PanelAlertas({required this.alertas});

  final List<Producto> alertas;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Card(
      color: colores.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Productos para reponer',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: colores.onErrorContainer),
            ),
            const SizedBox(height: 4),
            for (final p in alertas)
              Text(
                'Stock bajo: ${p.nombre}, ${p.stockActual} '
                '${p.stockActual == 1 ? 'unidad' : 'unidades'} '
                '(mínimo ${p.stockMinimo})',
                style: TextStyle(color: colores.onErrorContainer),
              ),
          ],
        ),
      ),
    );
  }
}

/// Acciones principales con etiquetas visibles (RNF-03).
class _Acciones extends StatelessWidget {
  const _Acciones({
    required this.onNuevo,
    required this.onEntrada,
    required this.onSalida,
  });

  final VoidCallback onNuevo;
  final VoidCallback onEntrada;
  final VoidCallback onSalida;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: onNuevo,
          icon: const Icon(Icons.add),
          label: const Text('Nuevo producto'),
        ),
        FilledButton.tonalIcon(
          onPressed: onEntrada,
          icon: const Icon(Icons.south_west),
          label: const Text('Registrar entrada'),
        ),
        FilledButton.tonalIcon(
          onPressed: onSalida,
          icon: const Icon(Icons.north_east),
          label: const Text('Registrar salida'),
        ),
      ],
    );
  }
}

class _Filtros extends StatelessWidget {
  const _Filtros({required this.vm, required this.busqueda});

  final InventarioViewModel vm;
  final TextEditingController busqueda;

  @override
  Widget build(BuildContext context) {
    final campoBusqueda = TextField(
      controller: busqueda,
      onChanged: vm.buscar,
      decoration: InputDecoration(
        labelText: 'Buscar por nombre',
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        suffixIcon: vm.busqueda.isEmpty
            ? null
            : IconButton(
                tooltip: 'Limpiar búsqueda',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  busqueda.clear();
                  vm.limpiarBusqueda();
                },
              ),
      ),
    );
    final filtro = DropdownButtonFormField<String?>(
      key: ValueKey(vm.categoria),
      initialValue: vm.categoria,
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'Categoría',
        border: OutlineInputBorder(),
      ),
      items: [
        const DropdownMenuItem(
          value: null,
          child: Text('Todas las categorías'),
        ),
        for (final c in vm.categorias)
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: vm.seleccionarCategoria,
    );
    return LayoutBuilder(
      builder: (context, medidas) {
        if (medidas.maxWidth < 600) {
          return Column(
            children: [campoBusqueda, const SizedBox(height: 12), filtro],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: campoBusqueda),
            const SizedBox(width: 12),
            Expanded(flex: 2, child: filtro),
          ],
        );
      },
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({
    required this.producto,
    required this.onEditar,
    required this.onEntrada,
    required this.onSalida,
    required this.onArchivar,
  });

  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEntrada;
  final VoidCallback onSalida;
  final VoidCallback onArchivar;

  @override
  Widget build(BuildContext context) {
    final p = producto;
    final texto = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(p.nombre, style: texto.titleMedium),
                      if (p.tieneStockBajo) const AlertaStock(),
                    ],
                  ),
                ),
                Text(
                  'Stock: ${p.stockActual}',
                  style: texto.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${p.categoria} · Costo unitario '
              '${formatearUsd(BigInt.from(p.costoCentavos))} · '
              'Mínimo ${p.stockMinimo}',
              style: texto.bodyMedium,
            ),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  onPressed: onEntrada,
                  icon: const Icon(Icons.south_west),
                  label: Text(
                    'Entrada',
                    semanticsLabel: 'Registrar entrada de ${p.nombre}',
                  ),
                ),
                TextButton.icon(
                  onPressed: onSalida,
                  icon: const Icon(Icons.north_east),
                  label: Text(
                    'Salida',
                    semanticsLabel: 'Registrar salida de ${p.nombre}',
                  ),
                ),
                TextButton.icon(
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text('Editar', semanticsLabel: 'Editar ${p.nombre}'),
                ),
                TextButton.icon(
                  onPressed: onArchivar,
                  icon: const Icon(Icons.archive_outlined),
                  label: Text(
                    'Archivar',
                    semanticsLabel: 'Archivar ${p.nombre}',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Vacio extends StatelessWidget {
  const _Vacio(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(
        texto,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    );
  }
}

class _AvisoMemoria extends StatelessWidget {
  const _AvisoMemoria();

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Este navegador no permitió guardar la base de forma persistente. '
          'Los datos se perderán al cerrar la pestaña.',
        ),
      ),
    );
  }
}
