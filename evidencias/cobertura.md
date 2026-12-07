# Cobertura de pruebas

Generado el 07/12/2026 con `flutter test --coverage` (101 pruebas) y `dart tool/resumen_cobertura.dart`. CI publica la misma tabla en el resumen de cada ejecución y guarda `coverage/lcov.info` como artefacto `cobertura`.

| Archivo | Líneas cubiertas | Cobertura |
| --- | ---: | ---: |
| `lib/app.dart` | 17 / 18 | 94.4 % |
| `lib/models/enteros.dart` | 5 / 5 | 100.0 % |
| `lib/models/movimiento.dart` | 15 / 15 | 100.0 % |
| `lib/models/producto.dart` | 55 / 55 | 100.0 % |
| `lib/repositories/inventario_repository.dart` | 2 / 4 | 50.0 % |
| `lib/repositories/sqlite_inventario_repository.dart` | 99 / 99 | 100.0 % |
| `lib/services/sqlite_service.dart` | 8 / 9 | 88.9 % |
| `lib/utils/formato.dart` | 18 / 18 | 100.0 % |
| `lib/viewmodels/inventario_viewmodel.dart` | 58 / 58 | 100.0 % |
| `lib/viewmodels/movimientos_viewmodel.dart` | 81 / 85 | 95.3 % |
| `lib/viewmodels/producto_form_viewmodel.dart` | 27 / 28 | 96.4 % |
| `lib/views/inventario_view.dart` | 223 / 227 | 98.2 % |
| `lib/views/movimientos_view.dart` | 114 / 116 | 98.3 % |
| `lib/views/producto_form_view.dart` | 56 / 61 | 91.8 % |
| `lib/widgets/alerta_stock.dart` | 14 / 14 | 100.0 % |
| `lib/widgets/importe_usd.dart` | 3 / 3 | 100.0 % |
| **Total** | **795 / 815** | **97.5 %** |

**Qué no aparece en la tabla.** `flutter test` solo mide los archivos que cargan las pruebas de la VM. `lib/main.dart` y `lib/services/conexion*.dart` usan `dart:js_interop` y SQLite WebAssembly, que solo existen en el navegador. Esos archivos se ejercitan en cada prueba E2E en Chrome ([investigación](../docs/investigacion.md)). Las 20 líneas sin cubrir de la tabla son:

- Mensajes de error genéricos, ante excepciones que no son `InventarioException`, en los ViewModels de movimientos y del formulario. También el aviso de error general del formulario, que aparece cuando el repositorio rechaza una edición.
- La disposición para pantallas angostas: menos de 600 px en Inventario y menos de 900 px en Movimientos. Las pruebas usan un escritorio de 1200 a 1300 px.
- El botón superior «Registrar salida» del inventario (las pruebas usan el de cada tarjeta), el constructor de `ErrorDeInicio` y `InventarioException.toString`.
