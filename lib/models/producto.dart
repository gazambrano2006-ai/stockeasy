import 'enteros.dart';

/// Campo del formulario al que corresponde un error de validación.
enum CampoProducto { nombre, categoria, costo, stockMinimo }

/// Error de validación de un producto. Sigue siendo una [FormatException].
class ProductoInvalido extends FormatException {
  const ProductoInvalido(this.campo, super.message, [super.source]);

  final CampoProducto campo;
}

/// Producto del inventario (RN-01, RN-02, RN-05, RN-06, RN-08 y RN-10).
///
/// Los datos que escribe una persona pasan por [Producto.registrar] o
/// [editar], que recortan y validan cada campo. [Producto.desdeBase] solo se
/// usa con filas que ya cumplieron las restricciones de SQLite.
class Producto {
  static final _formatoCosto = RegExp(r'^([0-9]*)(?:[.,]([0-9]{1,2}))?$');
  static final _formatoEntero = RegExp(r'^[0-9]+$');

  const Producto._({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.costoCentavos,
    required this.stockMinimo,
    required this.stockActual,
    required this.archivado,
  });

  /// Crea un producto nuevo, activo y con cero unidades (RF-01).
  factory Producto.registrar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) {
    return Producto._(
      id: null,
      nombre: _leerNombre(nombre),
      categoria: _leerCategoria(categoria),
      costoCentavos: _leerCosto(costoUnitario),
      stockMinimo: _leerStockMinimo(stockMinimo),
      stockActual: 0,
      archivado: false,
    );
  }

  /// Reconstruye un producto leído desde la base local.
  factory Producto.desdeBase({
    required int id,
    required String nombre,
    required String categoria,
    required int costoCentavos,
    required int stockActual,
    required int stockMinimo,
    required bool archivado,
  }) {
    return Producto._(
      id: id,
      nombre: nombre,
      categoria: categoria,
      costoCentavos: costoCentavos,
      stockMinimo: stockMinimo,
      stockActual: stockActual,
      archivado: archivado,
    );
  }

  /// Identificador en SQLite. Es `null` hasta que el producto se guarda.
  final int? id;
  final String nombre;
  final String categoria;
  final int costoCentavos;
  final int stockMinimo;
  final int stockActual;
  final bool archivado;

  /// Devuelve una copia con los datos editados (RF-02).
  ///
  /// Aplica las mismas validaciones del registro y conserva el id, las
  /// existencias y el estado. Si un campo es inválido lanza
  /// [ProductoInvalido] y el producto original no cambia.
  Producto editar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) {
    return Producto._(
      id: id,
      nombre: _leerNombre(nombre),
      categoria: _leerCategoria(categoria),
      costoCentavos: _leerCosto(costoUnitario),
      stockMinimo: _leerStockMinimo(stockMinimo),
      stockActual: stockActual,
      archivado: archivado,
    );
  }

  /// Valida los cuatro campos del formulario de forma independiente.
  ///
  /// Devuelve un mensaje por cada campo inválido. Un mapa vacío significa que
  /// [Producto.registrar] y [editar] aceptarán los mismos datos.
  static Map<CampoProducto, String> validar({
    required String nombre,
    required String categoria,
    required String costoUnitario,
    required String stockMinimo,
  }) {
    final errores = <CampoProducto, String>{};
    void probar(void Function() lectura) {
      try {
        lectura();
      } on ProductoInvalido catch (e) {
        errores[e.campo] = e.message;
      }
    }

    probar(() => _leerNombre(nombre));
    probar(() => _leerCategoria(categoria));
    probar(() => _leerCosto(costoUnitario));
    probar(() => _leerStockMinimo(stockMinimo));
    return errores;
  }

  /// RN-08: alerta si un producto activo tiene stock igual o menor al mínimo.
  bool get tieneStockBajo => !archivado && stockActual <= stockMinimo;

  /// Costo actual por existencias, en centavos y sin perder precisión.
  BigInt get valorCentavos =>
      BigInt.from(costoCentavos) * BigInt.from(stockActual);

  static String _leerNombre(String nombre) =>
      _leerTexto(nombre, CampoProducto.nombre, 'El nombre es obligatorio.');

  static String _leerCategoria(String categoria) => _leerTexto(
    categoria,
    CampoProducto.categoria,
    'La categoría es obligatoria.',
  );

  static String _leerTexto(String texto, CampoProducto campo, String error) {
    final limpio = texto.trim();
    if (limpio.isEmpty) throw ProductoInvalido(campo, error, texto);
    return limpio;
  }

  static int _leerCosto(String costoUnitario) {
    final costo = costoUnitario.trim();
    final partes = _formatoCosto.firstMatch(costo);
    if (costo.isEmpty || partes == null) {
      throw ProductoInvalido(
        CampoProducto.costo,
        'El costo debe ser no negativo y tener hasta dos decimales.',
        costoUnitario,
      );
    }
    final dolares = partes[1]!;
    final decimales = (partes[2] ?? '').padRight(2, '0');
    return leerEnteroSeguro('$dolares$decimales') ??
        (throw ProductoInvalido(
          CampoProducto.costo,
          'El costo excede el rango entero exacto.',
          costoUnitario,
        ));
  }

  static int _leerStockMinimo(String stockMinimo) {
    final minimo = stockMinimo.trim();
    if (!_formatoEntero.hasMatch(minimo)) {
      throw ProductoInvalido(
        CampoProducto.stockMinimo,
        'El stock mínimo debe ser un entero no negativo.',
        stockMinimo,
      );
    }
    return leerEnteroSeguro(minimo) ??
        (throw ProductoInvalido(
          CampoProducto.stockMinimo,
          'El stock mínimo excede el rango entero exacto.',
          stockMinimo,
        ));
  }
}
