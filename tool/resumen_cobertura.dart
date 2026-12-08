// Resume coverage/lcov.info en una tabla Markdown por archivo.
// Uso: dart tool/resumen_cobertura.dart [coverage/lcov.info]
import 'dart:io';

void main(List<String> argumentos) {
  final ruta = argumentos.isEmpty ? 'coverage/lcov.info' : argumentos.first;
  final archivo = File(ruta);
  if (!archivo.existsSync()) {
    stderr.writeln('No existe $ruta. Ejecuta antes: flutter test --coverage');
    exitCode = 1;
    return;
  }

  final lineas = <String, (int cubiertas, int total)>{};
  String? actual;
  for (final linea in archivo.readAsLinesSync()) {
    if (linea.startsWith('SF:')) {
      actual = linea.substring(3);
      lineas[actual] = (0, 0);
    } else if (linea.startsWith('DA:') && actual != null) {
      final veces = int.parse(linea.substring(3).split(',')[1]);
      final (cubiertas, total) = lineas[actual]!;
      lineas[actual] = (cubiertas + (veces > 0 ? 1 : 0), total + 1);
    }
  }

  String porcentaje(int c, int t) =>
      t == 0 ? '-' : '${(100 * c / t).toStringAsFixed(1)} %';
  final salida = StringBuffer()
    ..writeln('| Archivo | Líneas cubiertas | Cobertura |')
    ..writeln('| --- | ---: | ---: |');
  var cubiertas = 0;
  var total = 0;
  for (final ruta in lineas.keys.toList()..sort()) {
    final (c, t) = lineas[ruta]!;
    cubiertas += c;
    total += t;
    salida.writeln('| `$ruta` | $c / $t | ${porcentaje(c, t)} |');
  }
  salida.writeln(
    '| **Total** | **$cubiertas / $total** | '
    '**${porcentaje(cubiertas, total)}** |',
  );
  stdout.write(salida);
}
