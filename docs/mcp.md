# Análisis del modelo Producto con MCP

Para revisar el registro de productos ([RF-01](../spec/spec.md)), usamos el servidor MCP de Dart y Flutter. El [cliente de StockEasy](../tool/verificar_mcp.dart) le pide que busque errores en [producto.dart](../lib/models/producto.dart). El cliente se ejecuta en la terminal y queda fuera de la aplicación web.

## Cómo repetir la comprobación

Desde la raíz del repositorio, con Dart disponible en la terminal, ejecuta lo siguiente.

```powershell
dart tool/verificar_mcp.dart
```

La primera ejecución puede requerir internet para descargar el servidor. El cliente usa las bibliotecas estándar de Dart y se comunica con el servidor por la entrada y la salida estándar. No necesita una clave de IA ni abrir Chrome.

1. El cliente inicia `dart mcp-server --disable=all --enable=analyze_files` y negocia la versión del protocolo con `initialize`.
2. Declara la carpeta del proyecto como única raíz y verifica con `tools/list` que el servidor ofrezca únicamente `analyze_files`.
3. Invoca la herramienta con `tools/call` para el archivo del modelo. El parámetro `applyFixes` vale `false` para evitar correcciones automáticas.
4. Muestra la respuesta. Si encuentra diagnósticos o falla la conexión, termina con un código distinto de cero.

## Qué se comprobó el 6 de diciembre de 2026

ChatGPT ejecutó el cliente en Linux con Dart 3.13.2, servidor 1.2.2 y protocolo MCP 2025-06-18. La [salida de las dos ejecuciones](../evidencias/mcp_dart.txt) permite comparar los resultados.

| Código analizado | Respuesta del servidor | Código de salida |
| --- | --- | --- |
| Modelo del commit `2e4b0f1` con `final int stockActual = 0;` | `No errors` | 0 |
| Copia temporal con `final int stockActual = 'cero';` | `invalid_assignment` en la línea 42 | 1 |

El segundo caso demuestra que el analizador detecta texto donde se espera un entero. El cambio intencional se hizo solo en una copia aparte. Para comprobar que un producto realmente empieza con cero unidades hay que ejecutar las [pruebas del modelo](../test/models/producto_test.dart) con `flutter test test/models/producto_test.dart`. La interfaz y la persistencia se comprueban por separado en Chrome.

## Referencias

- [Servidor MCP de Dart y Flutter y selección de herramientas](https://github.com/dart-lang/ai/blob/main/pkgs/dart_mcp_server/README.md)
- [Protocolo MCP para descubrir e invocar herramientas](https://modelcontextprotocol.io/specification/2025-06-18/server/tools)
