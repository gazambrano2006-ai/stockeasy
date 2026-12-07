enum CampoProducto { nombre, categoria, costo, stockMinimo }

class ProductoInvalido extends FormatException {
  const ProductoInvalido(this.campo, super.message, [super.source]);
  final CampoProducto campo;
}

class Producto {
  static final _formatoCosto = RegExp(r'^([0-9]*)(?:[.,]([0-9]{1,2}))?$');
  static final _formatoEntero = RegExp(r'^[0-9]+$');

  // Hasta este valor todos los enteros se representan de forma exacta en web.
  static final _maximoEnteroSeguroWeb = BigInt.from(9007199254740991);

  const Producto._({
    required this.nombre,
    required this.categoria,
    required this.costoCentavos,
    required this.stockMinimo,
  });

  factory Producto.registrar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) {
    final nombreLimpio = nombre.trim();
    final categoriaLimpia = categoria.trim();
    if (nombreLimpio.isEmpty) {
      throw FormatException('El nombre es obligatorio.', nombre);
    }
    if (categoriaLimpia.isEmpty) {
      throw FormatException('La categoría es obligatoria.', categoria);
    }

    return Producto._(
      nombre: nombreLimpio,
      categoria: categoriaLimpia,
      costoCentavos: _leerCosto(costoUnitario),
      stockMinimo: _leerStockMinimo(stockMinimo),
    );
  }

  factory Producto.desdeBase({
    required int id,
    required String nombre,
    required String categoria,
    required int costoCentavos,
    required int stockActual,
    required int stockMinimo,
    required bool archivado,
  }) => throw UnimplementedError();

  Producto editar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) => throw UnimplementedError();

  int? get id => throw UnimplementedError();
  bool get tieneStockBajo => throw UnimplementedError();
  BigInt get valorCentavos => throw UnimplementedError();

  final String nombre;
  final String categoria;
  final int costoCentavos;
  final int stockMinimo;
  final int stockActual = 0;
  final bool archivado = false;

  static int _leerCosto(String costoUnitario) {
    final costo = costoUnitario.trim();
    final partes = _formatoCosto.firstMatch(costo);
    if (costo.isEmpty || partes == null) {
      throw FormatException(
        'El costo debe ser no negativo y tener hasta dos decimales.',
        costoUnitario,
      );
    }
    final dolares = partes[1]!;
    final decimales = (partes[2] ?? '').padRight(2, '0');
    return _leerEnteroSeguro('$dolares$decimales', 'El costo', costoUnitario);
  }

  static int _leerStockMinimo(String stockMinimo) {
    final minimo = stockMinimo.trim();
    if (!_formatoEntero.hasMatch(minimo)) {
      throw FormatException(
        'El stock mínimo debe ser un entero no negativo.',
        stockMinimo,
      );
    }
    return _leerEnteroSeguro(minimo, 'El stock mínimo', stockMinimo);
  }

  static int _leerEnteroSeguro(String digitos, String campo, String entrada) {
    final entero = BigInt.parse(digitos, radix: 10);
    if (entero > _maximoEnteroSeguroWeb) {
      throw FormatException('$campo excede el rango entero exacto.', entrada);
    }
    return entero.toInt();
  }
}
