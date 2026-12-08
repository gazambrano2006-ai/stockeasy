import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/movimiento.dart';

void main() {
  group('Movimiento.leerCantidad (RN-04)', () {
    test('acepta enteros positivos y recorta espacios', () {
      expect(Movimiento.leerCantidad('3'), 3);
      expect(Movimiento.leerCantidad(' 10 '), 10);
      expect(Movimiento.leerCantidad('9007199254740991'), 9007199254740991);
    });

    test('BDD-11: rechaza 0, negativos, fracciones y texto', () {
      for (final texto in [
        '0',
        '-1',
        '1,5',
        '1.5',
        '',
        ' ',
        'tres',
        '+2',
        '0x3',
      ]) {
        expect(
          () => Movimiento.leerCantidad(texto),
          throwsA(isA<CantidadInvalida>()),
          reason: 'Cantidad ingresada: "$texto"',
        );
      }
    });

    test('rechaza cantidades que la web no representa con exactitud', () {
      expect(
        () => Movimiento.leerCantidad('9007199254740992'),
        throwsA(isA<CantidadInvalida>()),
      );
    });
  });

  test('cada tipo se guarda con el texto que admite la tabla', () {
    expect(TipoMovimiento.entrada.valor, 'entrada');
    expect(TipoMovimiento.salida.valor, 'salida');
    expect(TipoMovimiento.desdeValor('salida'), TipoMovimiento.salida);
    expect(() => TipoMovimiento.desdeValor('ajuste'), throwsArgumentError);
  });
}
