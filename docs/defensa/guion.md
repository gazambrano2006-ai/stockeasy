# Guion de la defensa — StockEasy

Duración estimada: **20 a 22 minutos** de exposición y demo, más preguntas. La presentación es [StockEasy_defensa.pptx](StockEasy_defensa.pptx). Cada diapositiva indica quién la presenta y lleva el texto completo en las notas del orador.

| # | Diapositiva | Presenta | Tiempo |
| --- | --- | --- | --- |
| 1 | Portada | Gabriel | 0:30 |
| 2 | El problema y el alcance del MVP | Gabriel | 1:00 |
| 3 | El ciclo de vida completo está en el repositorio | Gabriel | 1:30 |
| 4 | Primero la especificación, después el código | Gabriel | 1:30 |
| 5 | Arquitectura MVVM en capas | Gabriel | 1:30 |
| 6 | Persistencia: las reglas también viven en SQLite | José | 1:30 |
| 7 | **Demo en vivo** | José (Gabriel narra) | 3:30 |
| 8 | Calidad: TDD y 113 pruebas | José | 1:30 |
| 9 | CI/CD | Gabriel | 1:30 |
| 10 | MCP y hooks de seguridad | Gabriel | 1:30 |
| 11 | Seguridad | Gabriel | 1:30 |
| 12 | Investigación: E2E sobre la semántica web | José | 2:00 |
| 13 | Resultados de la investigación | José | 2:00 |
| 14 | Uso de IA | Ambos | 2:00 |
| 15 | Retrospectiva y límites | José | 1:30 |
| 16 | Preguntas | Ambos | — |

Reparto: Gabriel presenta lo que construyó al inicio (especificación, CI, MCP, hooks y seguridad) y José lo que implementó después (persistencia, pantallas, pruebas e investigación). El profesor puede preguntarle a cualquiera sobre cualquier parte, así que **los dos deben repasar todo**, en especial las diapositivas del otro.

## Preparación (30 minutos antes)

1. `git pull` en la rama integrada y `flutter pub get`.
2. `flutter build web --release --no-web-resources-cdn`.
3. `cd build/web && python3 -m http.server 7357 --bind 127.0.0.1`, en una terminal que quede abierta.
4. En Chrome, abrir un **perfil nuevo** (sin datos) en `http://127.0.0.1:7357`. Comprobar que el pie diga «SQLite WebAssembly · IndexedDB» y que el inventario esté vacío.
5. Tener abiertos el video `evidencias/video/demo_stockeasy.mp4`, el repositorio en GitHub (un PR con CI en verde) y VS Code con `lib/repositories/sqlite_inventario_repository.dart`.
6. Opcional, para mostrar que funciona sin internet: desactivar el wifi **después** de levantar el servidor. La app sigue funcionando porque todo se sirve desde `127.0.0.1`.

## Demo en vivo (diapositiva 7)

José opera y Gabriel narra lo que se está comprobando.

| Paso | Acción | Qué decir |
| --- | --- | --- |
| 1 | «Nuevo producto»: Cuaderno, Papelería, `2,00`, mínimo `3` | «Empieza con 0 unidades y ya aparece la alerta, porque 0 ≤ 3.» |
| 2 | En la tarjeta, «Entrada»: `10` | «El stock y el movimiento se guardan en una sola transacción.» Volver: alerta desaparece, total USD 20,00. |
| 3 | «Salida»: `7` | Volver: Stock 3, alerta, **USD 6,00**. |
| 4 | Otra salida de `4` | «Stock insuficiente…». Mostrar que el historial sigue con 2 movimientos. |
| 5 | «Nuevo producto» con nombre vacío, costo `0,101` y mínimo `1,5` | Los cuatro errores aparecen bajo los campos. Cancelar. |
| 6 | Registrar Jabón (Limpieza). Buscar «CUAD». Filtrar «Limpieza». | La búsqueda no distingue mayúsculas. El total no cambia con los filtros. |
| 7 | Archivar Jabón (stock 0) | Sale del inventario y de las alertas, pero su historial se conserva. |
| 8 | **Recargar la página** (o cerrar y abrir Chrome con el mismo perfil) | Los datos siguen ahí: SQLite en el navegador. |

**Plan B:** si falla Chrome o la red, reproducir `evidencias/video/demo_stockeasy.mp4`. Son 66 segundos con subtítulos, grabados por la propia prueba automatizada, así que muestran exactamente lo que verifica la suite.

## Recorrido por el ciclo de vida (si lo piden)

El PDF pide mostrar «la especificación, la arquitectura, un PR real, el pipeline y el uso de MCP».

- **Especificación:** `spec/spec.md` → BDD-15 → `evidencias/trazabilidad_bdd.md`.
- **Arquitectura:** `docs/arquitectura.md`, con el diagrama y la sección 11 de decisiones.
- **Un PR real:** **PR #6**. Mostrar los commits `test: … (rojo)` y `feat: … (verde)`, la reseña y el CI en verde.
- **Pipeline:** la pestaña Actions de un PR con los jobs «Flutter Web» y «E2E en Chrome», el resumen de cobertura y los artefactos.
- **MCP:** ejecutar `dart tool/verificar_mcp.dart` en vivo. Tarda unos segundos y muestra `No errors`.
- **Hooks:** `sh tool/probar_hooks.sh` y los 7 casos OK.

## Cambios en vivo que podrían pedir

Ensayar al menos uno:

1. **Cambiar el formato de la fecha** a `dd-MM-aaaa`: `lib/utils/formato.dart` → `formatearFechaHora`. Actualizar `test/utils/formato_test.dart` y correr `flutter test test/utils`.
2. **Agregar un límite de 80 caracteres al nombre:** prueba nueva en `test/models/producto_test.dart` (rojo), condición en `Producto._leerTexto` (verde), mensaje y, si se quiere, `CHECK (length(nombre) <= 80)` en el esquema.
3. **Mostrar la alerta solo cuando el stock sea menor (y no igual) al mínimo:** `Producto.tieneStockBajo`. Primero se rompe la prueba BDD-13, lo que sirve para mostrar que la especificación la protege.
