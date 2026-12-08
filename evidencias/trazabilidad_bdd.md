# Trazabilidad de los escenarios BDD

Cada escenario de [spec/spec.md](../spec/spec.md) con las pruebas que lo verifican. La tabla se generó a partir de los nombres de las pruebas el 7 de diciembre de 2026, y todas pasan en local y en CI.

| Escenario | Unitaria | Widgets | Integración | E2E (Chrome) |
| --- | :-: | :-: | :-: | :-: |
| BDD-01 — Registrar un producto con valores cero permitidos | ✓ | ✓ | ✓ |  |
| BDD-02 — Rechazar datos inválidos al registrar o editar | ✓ | ✓ |  | ✓ |
| BDD-03 — Editar los datos sin cambiar las existencias | ✓ | ✓ | ✓ | ✓ |
| BDD-04 — Archivar con stock cero y consultar el historial | ✓ | ✓ | ✓ |  |
| BDD-05 — Rechazar el archivo con stock positivo | ✓ | ✓ | ✓ | ✓ |
| BDD-06 — Consultar las existencias del inventario | ✓ | ✓ | ✓ |  |
| BDD-07 — Buscar por un fragmento del nombre | ✓ | ✓ |  | ✓ |
| BDD-08 — Filtrar por categoría | ✓ | ✓ |  | ✓ |
| BDD-09 — Registrar una entrada válida | ✓ | ✓ | ✓ |  |
| BDD-10 — Retirar todas las unidades disponibles | ✓ |  | ✓ |  |
| BDD-11 — Rechazar cantidades inválidas y salidas excesivas | ✓ | ✓ | ✓ | ✓ |
| BDD-12 — Consultar los datos de los movimientos | ✓ |  | ✓ |  |
| BDD-13 — Evaluar el stock alrededor del mínimo | ✓ | ✓ |  |  |
| BDD-14 — Calcular el valor total con el costo vigente | ✓ |  |  | ✓ |
| BDD-15 — Flujo de extremo a extremo de Cuaderno | ✓ |  | ✓ | ✓ |
| BDD-16 — Calcular un total en centavos enteros |  | ✓ | ✓ | ✓ |
| BDD-17 — Rechazar nombres y categorías vacíos | ✓ | ✓ |  | ✓ |
| BDD-18 — Excluir un producto archivado del inventario activo | ✓ |  |  | ✓ |
| BDD-19 — Bloquear movimientos de un producto archivado | ✓ |  | ✓ |  |

## Detalle

**BDD-01 — Registrar un producto con valores cero permitidos**

- Unitaria: [`producto_form_viewmodel_test.dart`](../test/viewmodels/producto_form_viewmodel_test.dart) — BDD-01: guarda textos recortados con costo y mínimo cero
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-01: guarda textos recortados, costo 0 y stock cero
- Widgets: [`producto_form_view_test.dart`](../test/views/producto_form_view_test.dart) — BDD-01: registra desde el inventario y vuelve a la lista

**BDD-02 — Rechazar datos inválidos al registrar o editar**

- Unitaria: [`producto_form_viewmodel_test.dart`](../test/viewmodels/producto_form_viewmodel_test.dart) — BDD-02 y BDD-17: cada dato inválido se rechaza sin guardar
- Unitaria: [`producto_form_viewmodel_test.dart`](../test/viewmodels/producto_form_viewmodel_test.dart) — BDD-02: una edición inválida conserva los datos anteriores
- Unitaria: [`producto_edicion_test.dart`](../test/models/producto_edicion_test.dart) — BDD-02: rechaza costo y mínimo inválidos sin tocar el original
- Widgets: [`producto_form_view_test.dart`](../test/views/producto_form_view_test.dart) — BDD-02 y BDD-17: los errores aparecen bajo cada campo
- E2E (Chrome): [`validaciones.spec.mjs`](../e2e/tests/validaciones.spec.mjs) — BDD-02 y BDD-17: el formulario marca cada campo inválido
- E2E (Chrome): [`validaciones.spec.mjs`](../e2e/tests/validaciones.spec.mjs) — BDD-02: una edición con costo -1 conserva los datos

**BDD-03 — Editar los datos sin cambiar las existencias**

- Unitaria: [`producto_form_viewmodel_test.dart`](../test/viewmodels/producto_form_viewmodel_test.dart) — BDD-03: guarda los cambios y conserva las existencias
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-03: editar conserva existencias e historial
- Unitaria: [`producto_edicion_test.dart`](../test/models/producto_edicion_test.dart) — BDD-03: recorta los textos y conserva id y existencias
- Widgets: [`producto_form_view_test.dart`](../test/views/producto_form_view_test.dart) — BDD-03: edita con los datos actuales y conserva el stock
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-03 y BDD-14: editar el costo actualiza el total y conserva el stock

**BDD-04 — Archivar con stock cero y consultar el historial**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-04: archivar con stock cero lo saca del inventario
- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-04 y BDD-12: el historial incluye archivados y se filtra
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-04: archiva con stock cero y conserva el historial
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-04: archivar con confirmación quita el producto
- Widgets: [`movimientos_view_test.dart`](../test/views/movimientos_view_test.dart) — BDD-04: el historial muestra archivados y filtra

**BDD-05 — Rechazar el archivo con stock positivo**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-05: archivar con stock positivo muestra el motivo
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-05: rechaza archivar con stock positivo
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-05: con stock positivo se muestra el motivo
- E2E (Chrome): [`validaciones.spec.mjs`](../e2e/tests/validaciones.spec.mjs) — BDD-05: no se archiva un producto con existencias

**BDD-06 — Consultar las existencias del inventario**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-06: muestra las existencias de los activos, incluso cero
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-06: lista los activos con sus existencias, incluso cero
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-06 y BDD-13: existencias, costo y alerta como texto

**BDD-07 — Buscar por un fragmento del nombre**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-07: busca por fragmento sin distinguir mayúsculas
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-07: la búsqueda filtra y se puede limpiar
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-07, BDD-08 y BDD-18: búsqueda, filtro y archivo

**BDD-08 — Filtrar por categoría**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-08: filtra por categoría
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-08: el filtro por categoría excluye otras
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-07, BDD-08 y BDD-18: búsqueda, filtro y archivo

**BDD-09 — Registrar una entrada válida**

- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-09: una entrada válida suma y aparece en el historial
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-09: una entrada suma y queda en el historial
- Widgets: [`movimientos_view_test.dart`](../test/views/movimientos_view_test.dart) — BDD-09: entrada desde la tarjeta del producto

**BDD-10 — Retirar todas las unidades disponibles**

- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-10: una salida por todo el stock deja cero
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-10: una salida por todo el stock deja cero

**BDD-11 — Rechazar cantidades inválidas y salidas excesivas**

- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-11: rechaza cantidades inválidas sin llamar al repositorio
- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-11 y RNF-03: una salida excesiva indica stock insuficiente
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-11: rechaza cantidades no positivas y salidas excesivas
- Unitaria: [`movimiento_test.dart`](../test/models/movimiento_test.dart) — BDD-11: rechaza 0, negativos, fracciones y texto
- Widgets: [`movimientos_view_test.dart`](../test/views/movimientos_view_test.dart) — BDD-11: salida excesiva muestra stock insuficiente
- Widgets: [`movimientos_view_test.dart`](../test/views/movimientos_view_test.dart) — BDD-11: una cantidad fraccionaria se marca en el campo
- E2E (Chrome): [`validaciones.spec.mjs`](../e2e/tests/validaciones.spec.mjs) — BDD-11: cantidades 0, -1 y 1,5 se rechazan sin cambiar el stock

**BDD-12 — Consultar los datos de los movimientos**

- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-04 y BDD-12: el historial incluye archivados y se filtra
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-12: el historial muestra producto, fecha, cantidad y tipo

**BDD-13 — Evaluar el stock alrededor del mínimo**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-13: alerta con stock 3, 2 y 0/0; sin alerta con 4
- Unitaria: [`producto_edicion_test.dart`](../test/models/producto_edicion_test.dart) — BDD-13: alerta con stock igual o menor al mínimo, incluso 0 y 0
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-06 y BDD-13: existencias, costo y alerta como texto

**BDD-14 — Calcular el valor total con el costo vigente**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-14: el total usa el costo vigente de los activos
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-03 y BDD-14: editar el costo actualiza el total y conserva el stock

**BDD-15 — Flujo de extremo a extremo de Cuaderno**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-15: con el inventario vacío la lista está vacía
- Integración: [`flujo_bdd15_test.dart`](../test/integration/flujo_bdd15_test.dart) — BDD-15: flujo completo de Cuaderno con SQLite
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-15: flujo completo de Cuaderno

**BDD-16 — Calcular un total en centavos enteros**

- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-16: 3 unidades a 10 centavos valen 30 centavos
- Widgets: [`inventario_view_test.dart`](../test/views/inventario_view_test.dart) — BDD-16: muestra costo USD 0,10 y total USD 0,30
- E2E (Chrome): [`requisitos_no_funcionales.spec.mjs`](../e2e/tests/requisitos_no_funcionales.spec.mjs) — RNF-01 y BDD-16: funciona sin internet con el servidor local

**BDD-17 — Rechazar nombres y categorías vacíos**

- Unitaria: [`producto_form_viewmodel_test.dart`](../test/viewmodels/producto_form_viewmodel_test.dart) — BDD-02 y BDD-17: cada dato inválido se rechaza sin guardar
- Unitaria: [`producto_edicion_test.dart`](../test/models/producto_edicion_test.dart) — BDD-17: rechaza nombre y categoría vacíos o con espacios
- Widgets: [`producto_form_view_test.dart`](../test/views/producto_form_view_test.dart) — BDD-02 y BDD-17: los errores aparecen bajo cada campo
- E2E (Chrome): [`validaciones.spec.mjs`](../e2e/tests/validaciones.spec.mjs) — BDD-02 y BDD-17: el formulario marca cada campo inválido

**BDD-18 — Excluir un producto archivado del inventario activo**

- Unitaria: [`inventario_viewmodel_test.dart`](../test/viewmodels/inventario_viewmodel_test.dart) — BDD-18: el archivado queda fuera de lista, búsqueda, filtro, 
- E2E (Chrome): [`flujo.spec.mjs`](../e2e/tests/flujo.spec.mjs) — BDD-07, BDD-08 y BDD-18: búsqueda, filtro y archivo

**BDD-19 — Bloquear movimientos de un producto archivado**

- Unitaria: [`movimientos_viewmodel_test.dart`](../test/viewmodels/movimientos_viewmodel_test.dart) — BDD-19: los archivados quedan fuera de las opciones
- Integración: [`sqlite_inventario_repository_test.dart`](../test/integration/sqlite_inventario_repository_test.dart) — BDD-19: rechaza entradas y salidas de un archivado
