enum TipoMovimiento {
  entrada,
  salida;

  String get valor => throw UnimplementedError();
  static TipoMovimiento desdeValor(String valor) => throw UnimplementedError();
}

class CantidadInvalida extends FormatException {
  const CantidadInvalida(super.message, [super.source]);
}

class Movimiento {
  static int leerCantidad(String texto) => throw UnimplementedError();
}
