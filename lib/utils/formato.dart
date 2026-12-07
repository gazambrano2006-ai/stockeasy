/// Muestra centavos no negativos como `USD 1.234,56` (RN-09).
///
/// Recibe [BigInt] para que el total del inventario conserve los centavos
/// exactos aunque supere el entero seguro de la web.
String formatearUsd(BigInt centavos) {
  final cien = BigInt.from(100);
  final dolares = (centavos ~/ cien).toString();
  final resto = (centavos % cien).toString().padLeft(2, '0');

  final grupos = StringBuffer();
  for (var i = 0; i < dolares.length; i++) {
    if (i > 0 && (dolares.length - i) % 3 == 0) grupos.write('.');
    grupos.write(dolares[i]);
  }
  return 'USD $grupos,$resto';
}

/// Costo en el formato que acepta el formulario, por ejemplo `4,50`.
String formatearCosto(int centavos) {
  final dolares = centavos ~/ 100;
  final resto = (centavos % 100).toString().padLeft(2, '0');
  return '$dolares,$resto';
}

/// Muestra una fecha en hora local como `dd/MM/aaaa HH:mm`.
String formatearFechaHora(DateTime fechaHora) {
  final local = fechaHora.toLocal();
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${dos(local.day)}/${dos(local.month)}/${local.year} '
      '${dos(local.hour)}:${dos(local.minute)}';
}
