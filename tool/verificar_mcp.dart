// Ejecutar desde la raíz de StockEasy con dart tool/verificar_mcp.dart.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  const archivo = 'lib/models/producto.dart';
  const herramienta = 'analyze_files';
  const protocolo = '2025-06-18';
  if (!File(archivo).existsSync()) {
    stderr.writeln('Ejecuta el comando desde la raíz de StockEasy.');
    exitCode = 1;
    return;
  }

  final raiz = Directory.current.uri.toString();
  final servidor = await Process.start(Platform.resolvedExecutable, [
    'mcp-server',
    '--disable=all',
    '--enable=$herramienta',
  ]);
  servidor.stderr.listen(stderr.add);
  final lineas = StreamIterator(
    servidor.stdout.transform(utf8.decoder).transform(const LineSplitter()),
  );

  void enviar(Map<String, dynamic> mensaje) {
    servidor.stdin.writeln(jsonEncode({'jsonrpc': '2.0', ...mensaje}));
  }

  // El servidor puede solicitar la raíz antes de responder a una petición.
  Future<Map<String, dynamic>> pedir(
    int id,
    String metodo,
    Map<String, dynamic> parametros,
  ) async {
    enviar({'id': id, 'method': metodo, 'params': parametros});
    while (await lineas.moveNext().timeout(const Duration(minutes: 3))) {
      final mensaje = jsonDecode(lineas.current) as Map<String, dynamic>;
      if (mensaje['method'] == 'roots/list') {
        enviar({
          'id': mensaje['id'],
          'result': {
            'roots': [
              {'uri': raiz, 'name': 'StockEasy'},
            ],
          },
        });
      }
      if (mensaje.containsKey('method') || mensaje['id'] != id) continue;
      if (mensaje['error'] != null) throw StateError('${mensaje['error']}');
      return mensaje['result'] as Map<String, dynamic>;
    }
    throw StateError('El servidor se cerró durante $metodo.');
  }

  try {
    final inicio = await pedir(1, 'initialize', {
      'protocolVersion': protocolo,
      'clientInfo': {'name': 'StockEasy', 'version': '1.0'},
      'capabilities': {
        'roots': {'listChanged': false},
      },
    });
    if (inicio['protocolVersion'] != protocolo) {
      throw StateError('Versión de MCP incompatible.');
    }
    enviar({'method': 'notifications/initialized'});
    final info = inicio['serverInfo'];
    stdout.writeln("Servidor MCP: ${info['name']} ${info['version']}");

    final lista = await pedir(2, 'tools/list', {});
    final herramientas = lista['tools'] as List;
    if (herramientas.length != 1 ||
        herramientas.single['name'] != herramienta) {
      throw StateError('Se esperaba únicamente $herramienta.');
    }

    stdout.writeln('Herramienta: $herramienta (applyFixes: false)');
    stdout.writeln('Archivo: $archivo');
    final resultado = await pedir(3, 'tools/call', {
      'name': herramienta,
      'arguments': {
        'roots': [
          {
            'root': raiz,
            'paths': [archivo],
          },
        ],
        'applyFixes': false,
      },
    });
    final texto = (resultado['content'] as List)
        .where((parte) => parte['type'] == 'text')
        .map((parte) => parte['text'])
        .join('\n')
        .trim();
    if (texto.isEmpty) throw StateError('Respuesta sin diagnóstico.');
    stdout.writeln(texto);
    if (resultado['isError'] == true || texto != 'No errors') exitCode = 1;
  } catch (error) {
    stderr.writeln('Error al verificar MCP: $error');
    exitCode = 1;
  } finally {
    await servidor.stdin.close();
    await lineas.cancel();
    try {
      await servidor.exitCode.timeout(const Duration(seconds: 5));
    } on TimeoutException {
      servidor.kill();
    }
  }
}
