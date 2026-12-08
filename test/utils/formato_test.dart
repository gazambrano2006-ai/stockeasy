import 'package:flutter_test/flutter_test.dart';
import 'package:stockeasy/utils/formato.dart';

void main() {
  group('formatearUsd (RN-09)', () {
    test('muestra dos decimales con coma', () {
      expect(formatearUsd(BigInt.zero), 'USD 0,00');
      expect(formatearUsd(BigInt.from(10)), 'USD 0,10');
      expect(formatearUsd(BigInt.from(30)), 'USD 0,30');
      expect(formatearUsd(BigInt.from(450)), 'USD 4,50');
      expect(formatearUsd(BigInt.from(1400)), 'USD 14,00');
    });

    test('agrupa los miles con punto', () {
      expect(formatearUsd(BigInt.from(123456)), 'USD 1.234,56');
      expect(formatearUsd(BigInt.from(100000000)), 'USD 1.000.000,00');
    });

    test('conserva importes mayores que el entero seguro de la web', () {
      final grande = BigInt.parse('900719925474099100');
      expect(formatearUsd(grande), 'USD 9.007.199.254.740.991,00');
    });
  });

  test('formatearCosto prepara el valor para editarlo', () {
    expect(formatearCosto(0), '0,00');
    expect(formatearCosto(450), '4,50');
    expect(formatearCosto(123456), '1234,56');
  });

  test('formatearFechaHora usa la hora local con dos dígitos', () {
    final fecha = DateTime(2026, 12, 7, 9, 5);
    expect(formatearFechaHora(fecha), '07/12/2026 09:05');
    final utc = DateTime.utc(2026, 1, 2, 3, 4);
    expect(formatearFechaHora(utc), formatearFechaHora(utc.toLocal()));
  });
}
