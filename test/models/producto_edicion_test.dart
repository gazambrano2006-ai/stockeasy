import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/models/producto.dart';

void main() {
  // Producto guardado con cinco unidades, como en BDD-03.
  late final guardado = Producto.desdeBase(
    id: 7,
    nombre: 'Cuaderno',
    categoria: 'Papelería',
    costoCentavos: 200,
    stockActual: 5,
    stockMinimo: 3,
    archivado: false,
  );

  Producto editar({
    String nombre = 'Cuaderno',
    String categoria = 'Papelería',
    String costoUnitario = '2',
    String stockMinimo = '3',
  }) {
    return guardado.editar(
      nombre: nombre,
      categoria: categoria,
      costoUnitario: costoUnitario,
      stockMinimo: stockMinimo,
    );
  }

  group('Producto.editar (RF-02)', () {
    test('BDD-03: recorta los textos y conserva id y existencias', () {
      final editado = editar(
        nombre: '  Cuaderno universitario ',
        categoria: ' Útiles\t',
        costoUnitario: '4,5',
        stockMinimo: '2',
      );

      expect(editado.id, 7);
      expect(editado.nombre, 'Cuaderno universitario');
      expect(editado.categoria, 'Útiles');
      expect(editado.costoCentavos, 450);
      expect(editado.stockMinimo, 2);
      expect(editado.stockActual, 5);
      expect(editado.archivado, isFalse);
    });

    test('BDD-02: rechaza costo y mínimo inválidos sin tocar el original', () {
      for (final costo in ['-1', '0,101']) {
        expect(() => editar(costoUnitario: costo), throwsFormatException);
      }
      for (final minimo in ['-1', '1,5']) {
        expect(() => editar(stockMinimo: minimo), throwsFormatException);
      }
      expect(guardado.costoCentavos, 200);
      expect(guardado.stockMinimo, 3);
    });

    test('BDD-17: rechaza nombre y categoría vacíos o con espacios', () {
      for (final texto in ['', '   ']) {
        expect(() => editar(nombre: texto), throwsFormatException);
        expect(() => editar(categoria: texto), throwsFormatException);
      }
    });

    test('indica qué campo es inválido para mostrarlo en el formulario', () {
      expect(
        () => editar(nombre: ' '),
        throwsA(
          isA<ProductoInvalido>().having(
            (e) => e.campo,
            'campo',
            CampoProducto.nombre,
          ),
        ),
      );
      expect(
        () => editar(categoria: ''),
        throwsA(
          isA<ProductoInvalido>().having(
            (e) => e.campo,
            'campo',
            CampoProducto.categoria,
          ),
        ),
      );
      expect(
        () => editar(costoUnitario: '1,234'),
        throwsA(
          isA<ProductoInvalido>().having(
            (e) => e.campo,
            'campo',
            CampoProducto.costo,
          ),
        ),
      );
      expect(
        () => editar(stockMinimo: 'dos'),
        throwsA(
          isA<ProductoInvalido>().having(
            (e) => e.campo,
            'campo',
            CampoProducto.stockMinimo,
          ),
        ),
      );
    });
  });

  test('validar informa todos los campos inválidos a la vez', () {
    final errores = Producto.validar(
      nombre: ' ',
      categoria: '',
      costoUnitario: '-1',
      stockMinimo: '1,5',
    );
    expect(errores.keys.toSet(), CampoProducto.values.toSet());
    expect(
      Producto.validar(
        nombre: 'A',
        categoria: 'B',
        costoUnitario: '0,10',
        stockMinimo: '0',
      ),
      isEmpty,
    );
  });

  group('Alerta de stock bajo (RN-08)', () {
    Producto con({
      required int stock,
      required int minimo,
      bool archivado = false,
    }) {
      return Producto.desdeBase(
        id: 1,
        nombre: 'X',
        categoria: 'Y',
        costoCentavos: 0,
        stockActual: stock,
        stockMinimo: minimo,
        archivado: archivado,
      );
    }

    test('BDD-13: alerta con stock igual o menor al mínimo, incluso 0 y 0', () {
      expect(con(stock: 4, minimo: 3).tieneStockBajo, isFalse);
      expect(con(stock: 3, minimo: 3).tieneStockBajo, isTrue);
      expect(con(stock: 2, minimo: 3).tieneStockBajo, isTrue);
      expect(con(stock: 0, minimo: 0).tieneStockBajo, isTrue);
    });

    test('un producto archivado nunca genera alerta', () {
      expect(con(stock: 0, minimo: 3, archivado: true).tieneStockBajo, isFalse);
    });
  });

  test('el valor de un producto multiplica centavos enteros (RN-09)', () {
    final etiqueta = Producto.desdeBase(
      id: 2,
      nombre: 'Etiqueta',
      categoria: 'Papelería',
      costoCentavos: 10,
      stockActual: 3,
      stockMinimo: 0,
      archivado: false,
    );
    expect(etiqueta.valorCentavos, BigInt.from(30));
  });
}
