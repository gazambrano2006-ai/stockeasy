import 'enteros.dart';

/// Tipo de movimiento. [valor] es el texto que admite la columna `tipo`.
enum TipoMovimiento {
  entrada('entrada', 'Entrada'),
  salida('salida', 'Salida');

  const TipoMovimiento(this.valor, this.etiqueta);

  final String valor;
  final String etiqueta;

  static TipoMovimiento desdeValor(String valor) {
    for (final tipo in values) {
      if (tipo.valor == valor) return tipo;
    }
    throw ArgumentError.value(valor, 'valor', 'Tipo de movimiento desconocido');
  }
}

/// La cantidad escrita no es un entero positivo (RN-04).
class CantidadInvalida extends FormatException {
  const CantidadInvalida(super.message, [super.source]);
}

/// Entrada o salida registrada en el historial (RN-12).
class Movimiento {
  static final _formatoCantidad = RegExp(r'^[0-9]+$');

  const Movimiento({
    required this.id,
    required this.productoId,
    required this.productoNombre,
    required this.productoArchivado,
    required this.tipo,
    required this.cantidad,
    required this.fechaHora,
  });

  final int id;
  final int productoId;
  final String productoNombre;
  final bool productoArchivado;
  final TipoMovimiento tipo;
  final int cantidad;

  /// Momento del registro en UTC. La vista lo muestra en hora local.
  final DateTime fechaHora;

  /// Convierte el texto del formulario en una cantidad entera positiva.
  static int leerCantidad(String texto) {
    final limpio = texto.trim();
    if (!_formatoCantidad.hasMatch(limpio)) {
      throw CantidadInvalida(
        'La cantidad debe ser un número entero positivo.',
        texto,
      );
    }
    final cantidad = leerEnteroSeguro(limpio);
    if (cantidad == null) {
      throw CantidadInvalida('La cantidad excede el rango permitido.', texto);
    }
    if (cantidad == 0) {
      throw CantidadInvalida('La cantidad debe ser mayor que cero.', texto);
    }
    return cantidad;
  }
}
