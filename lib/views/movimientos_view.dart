import 'package:flutter/material.dart';

import '../models/movimiento.dart';
import '../utils/formato.dart';
import '../viewmodels/movimientos_viewmodel.dart';

/// Registro de entradas y salidas y consulta del historial (RF-07 a RF-09).
class MovimientosView extends StatefulWidget {
  const MovimientosView({super.key, required this.viewModel});

  final MovimientosViewModel viewModel;

  @override
  State<MovimientosView> createState() => _MovimientosViewState();
}

class _MovimientosViewState extends State<MovimientosView> {
  final _cantidad = TextEditingController();

  MovimientosViewModel get vm => widget.viewModel;

  @override
  void initState() {
    super.initState();
    vm.cargar();
  }

  @override
  void dispose() {
    _cantidad.dispose();
    vm.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    final ok = await vm.registrar(_cantidad.text);
    if (ok) _cantidad.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimientos e historial'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: vm.cargar,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: vm,
        builder: (context, _) => LayoutBuilder(
          builder: (context, medidas) {
            final formulario = _Formulario(
              vm: vm,
              cantidad: _cantidad,
              onRegistrar: _registrar,
            );
            final historial = _Historial(vm: vm);
            if (medidas.maxWidth >= 900) {
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 380,
                      child: SingleChildScrollView(child: formulario),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: SingleChildScrollView(child: historial)),
                  ],
                ),
              );
            }
            return ListView(
              // La página mezcla tarjetas y espaciadores: no es una lista
              // homogénea, así que no se numeran sus hijos para el lector.
              addSemanticIndexes: false,
              padding: const EdgeInsets.all(16),
              children: [formulario, const SizedBox(height: 16), historial],
            );
          },
        ),
      ),
    );
  }
}

class _Formulario extends StatelessWidget {
  const _Formulario({
    required this.vm,
    required this.cantidad,
    required this.onRegistrar,
  });

  final MovimientosViewModel vm;
  final TextEditingController cantidad;
  final VoidCallback onRegistrar;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Registrar movimiento', style: texto.titleLarge),
            const SizedBox(height: 16),
            SegmentedButton<TipoMovimiento>(
              segments: const [
                ButtonSegment(
                  value: TipoMovimiento.entrada,
                  label: Text('Entrada'),
                  icon: Icon(Icons.south_west),
                ),
                ButtonSegment(
                  value: TipoMovimiento.salida,
                  label: Text('Salida'),
                  icon: Icon(Icons.north_east),
                ),
              ],
              selected: {vm.tipo},
              onSelectionChanged: (s) => vm.seleccionarTipo(s.single),
            ),
            const SizedBox(height: 16),
            if (vm.opcionesProducto.isEmpty && !vm.cargando)
              const Text(
                'No hay productos activos. Registra uno desde el inventario.',
              )
            else
              DropdownButtonFormField<int>(
                key: ValueKey(vm.productoId),
                initialValue: vm.productoId,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Producto',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final p in vm.opcionesProducto)
                    DropdownMenuItem(
                      value: p.id,
                      child: Text('${p.nombre} (stock ${p.stockActual})'),
                    ),
                ],
                onChanged: vm.seleccionarProducto,
              ),
            const SizedBox(height: 16),
            TextField(
              controller: cantidad,
              keyboardType: TextInputType.number,
              onSubmitted: (_) => onRegistrar(),
              decoration: InputDecoration(
                labelText: 'Cantidad',
                helperText: 'Número entero mayor que cero',
                errorText: vm.errorCantidad,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: vm.guardando ? null : onRegistrar,
              icon: Icon(
                vm.tipo == TipoMovimiento.entrada
                    ? Icons.south_west
                    : Icons.north_east,
              ),
              label: Text('Registrar ${vm.tipo.etiqueta.toLowerCase()}'),
            ),
            if (vm.error case final error?)
              _Aviso(texto: error, color: colores.error),
            if (vm.mensaje case final mensaje?)
              _Aviso(texto: mensaje, color: colores.primary),
          ],
        ),
      ),
    );
  }
}

/// Mensaje que el lector de pantalla anuncia al aparecer.
class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto, required this.color});

  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Semantics(
        liveRegion: true,
        child: Text(
          texto,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _Historial extends StatelessWidget {
  const _Historial({required this.vm});

  final MovimientosViewModel vm;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final movimientos = vm.historialVisible;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Historial de movimientos', style: texto.titleLarge),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              key: ValueKey(vm.filtroHistorial),
              initialValue: vm.filtroHistorial,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Filtrar historial por producto',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(
                  value: null,
                  child: Text('Todos los productos'),
                ),
                for (final o in vm.opcionesHistorial)
                  DropdownMenuItem(value: o.id, child: Text(o.etiqueta)),
              ],
              onChanged: vm.filtrarHistorial,
            ),
            const SizedBox(height: 8),
            if (movimientos.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Aún no hay movimientos registrados.',
                  textAlign: TextAlign.center,
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Fecha y hora')),
                    DataColumn(label: Text('Producto')),
                    DataColumn(label: Text('Tipo')),
                    DataColumn(label: Text('Cantidad'), numeric: true),
                  ],
                  rows: [
                    for (final m in movimientos)
                      DataRow(
                        cells: [
                          DataCell(Text(formatearFechaHora(m.fechaHora))),
                          DataCell(
                            Text(
                              m.productoArchivado
                                  ? '${m.productoNombre} (archivado)'
                                  : m.productoNombre,
                            ),
                          ),
                          DataCell(Text(m.tipo.etiqueta)),
                          DataCell(Text('${m.cantidad}')),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
