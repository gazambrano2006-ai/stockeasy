import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/producto.dart';

void main() {
  Producto registrar({
    String nombre = 'Cuaderno',
    String categoria = 'Papelería',
    String costoUnitario = '2',
    String stockMinimo = '3',
  }) {
    return Producto.registrar(
      nombre: nombre,
      categoria: categoria,
      costoUnitario: costoUnitario,
      stockMinimo: stockMinimo,
    );
  }

  test('recorta los extremos y registra el producto activo con stock cero', () {
    final producto = registrar(
      nombre: '  Cuaderno rayado\t',
      categoria: ' Papelería escolar ',
      costoUnitario: '0',
      stockMinimo: '0',
    );

    expect(producto.nombre, 'Cuaderno rayado');
    expect(producto.categoria, 'Papelería escolar');
    expect(producto.costoCentavos, 0);
    expect(producto.stockMinimo, 0);
    expect(producto.stockActual, 0);
    expect(producto.archivado, isFalse);
  });

  test('rechaza nombres y categorías vacíos o con solo espacios', () {
    for (final texto in ['', ' \t ']) {
      expect(() => registrar(nombre: texto), throwsFormatException);
      expect(() => registrar(categoria: texto), throwsFormatException);
    }
  });

  test('convierte costos válidos a centavos exactos', () {
    const casos = {'2': 200, '4,5': 450, ' 0,10 ': 10, '12.34': 1234, ',5': 50};

    for (final caso in casos.entries) {
      expect(
        registrar(costoUnitario: caso.key).costoCentavos,
        caso.value,
        reason: 'Costo ingresado: ${caso.key}',
      );
    }
  });

  test('rechaza costos negativos, imprecisos o con formato inválido', () {
    for (final costo in ['-1', '0,101', '0.100', '', ' ', '2e1', '1,2.3']) {
      expect(
        () => registrar(costoUnitario: costo),
        throwsFormatException,
        reason: 'Costo ingresado: "$costo"',
      );
    }
  });

  test('acepta un stock mínimo entero positivo', () {
    expect(registrar(stockMinimo: ' 3 ').stockMinimo, 3);
  });

  test('rechaza mínimos negativos, fraccionarios o sin un entero', () {
    for (final minimo in ['-1', '1,5', '1.5', '', ' ', '0x10']) {
      expect(
        () => registrar(stockMinimo: minimo),
        throwsFormatException,
        reason: 'Stock mínimo ingresado: "$minimo"',
      );
    }
  });

  test('conserva el mayor entero seguro de Flutter Web sin redondear', () {
    final producto = registrar(
      costoUnitario: '90071992547409,91',
      stockMinimo: '9007199254740991',
    );

    expect(producto.costoCentavos, 9007199254740991);
    expect(producto.stockMinimo, 9007199254740991);
    expect(
      () => registrar(costoUnitario: '90071992547409,93'),
      throwsFormatException,
    );
    expect(
      () => registrar(stockMinimo: '9007199254740993'),
      throwsFormatException,
    );
  });
}
