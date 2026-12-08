# StockEasy — Arquitectura y diseño

## 1. Descripción general

StockEasy es una aplicación Flutter Web con Google Chrome como navegador principal. Tiene tres pantallas, un ViewModel por pantalla y un repositorio de inventario compartido. SQLite se ejecuta en el navegador mediante Drift y WebAssembly. Los datos permanecen en el navegador, sin backend ni servicios externos de datos. Este documento describe el diseño y, desde la sección 11, cómo quedó implementado. El diseño parte de la [propuesta](propuesta.md), la [bitácora de IA](bitacora_ia.md) y la [especificación del MVP](../spec/spec.md).

## 2. Decisiones tecnológicas

| Decisión | Necesidad que resuelve |
| --- | --- |
| Flutter Web | Construir la interfaz web con controles reutilizables para listas, formularios y alertas. [Guía oficial de Flutter Web](https://docs.flutter.dev/platform-integration/web/building) |
| Dart | Escribir la lógica del inventario y coordinar las operaciones asíncronas de la interfaz y la base de datos. |
| Google Chrome | Ejecutar la aplicación y servir como entorno principal para verificar navegación, accesibilidad, persistencia y uso sin internet. |
| SQLite con Drift y WebAssembly | Conservar productos y movimientos en el almacenamiento local del navegador. Drift conecta Dart con SQLite compilado a WebAssembly y permite ejecutar transacciones. [Guía oficial de Drift para web](https://drift.simonbinder.eu/platforms/web/) |
| MVVM | Separar lo que muestra la pantalla del estado de presentación, las reglas del inventario y el acceso a datos. |
| ChangeNotifier | Avisar a la vista cuando cambia el estado de su ViewModel, por ejemplo al cargar el inventario o confirmar un guardado. [Documentación de Flutter](https://api.flutter.dev/flutter/foundation/ChangeNotifier/notifyListeners.html) |

## 3. Arquitectura MVVM

- **View.** Presentará listas, formularios, alertas y mensajes. Recogerá las acciones del usuario y se actualizará al recibir notificaciones de su ViewModel. Todo acceso a SQLite pasará por el repositorio y el servicio.
- **ViewModel.** Coordinará las acciones de la pantalla, mantendrá estados de carga y error y preparará los datos para mostrarlos. Usará el repositorio y publicará cambios con `ChangeNotifier`.
- **Model.** Representará los productos y movimientos con objetos Dart independientes de la interfaz y de SQLite. Aquí se definirán las validaciones que dependen del dato ingresado, como el costo unitario y la cantidad.
- **Repository.** Expondrá operaciones para consultar el inventario activo y el historial, guardar o archivar productos y registrar movimientos. Convertirá filas en modelos y aplicará las reglas que dependen del estado guardado, como verificar el stock antes de una salida.
- **Servicio SQLite.** Abrirá la base local mediante Drift, configurará su esquema y sus claves foráneas y ejecutará consultas y transacciones solicitadas por el repositorio.

La separación se adapta al tamaño del MVP. [Guía de arquitectura de Flutter](https://docs.flutter.dev/app-architecture/guide)

## 4. Diagrama de arquitectura

```mermaid
flowchart TD
    subgraph CH["Google Chrome"]
        V["Views de Flutter Web"] -->|acciones| VM["ViewModels con ChangeNotifier"]
        VM -->|estado y notificaciones| V
        VM -->|usa el contrato| R["Repositorio de inventario"]
        VM -->|usa| M["Modelos Producto y Movimiento"]
        R -->|crea y consulta| M
        R -->|consulta y escritura| S["Servicio SQLite con Drift"]
        S --> W["SQLite WebAssembly y worker de Drift"]
        W --> DB[("Almacenamiento local por origen")]
    end
```

[Diagramas Mermaid en GitHub](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)

## 5. Estructura de carpetas

| Ruta bajo `lib/` | Responsabilidad y archivos |
| --- | --- |
| `main.dart` | Punto de entrada. Abre la conexión, crea el servicio, el repositorio y el ViewModel de Inventario, activa la semántica web e inicia la app. |
| `app.dart` | `StockEasyApp` (tema, localización en español y pantalla inicial) y `ErrorDeInicio`, que se muestra si la base no abre. |
| `models/` | `producto.dart`, `movimiento.dart` y `enteros.dart` (entero seguro de la web). Sin dependencias de Flutter ni de SQLite. |
| `views/` | `inventario_view.dart`, `producto_form_view.dart` y `movimientos_view.dart`. |
| `viewmodels/` | `inventario_viewmodel.dart`, `producto_form_viewmodel.dart` y `movimientos_viewmodel.dart`. |
| `repositories/` | Contrato en `inventario_repository.dart` e implementación en `sqlite_inventario_repository.dart`. |
| `services/` | `sqlite_service.dart` (esquema, migración y claves foráneas). `conexion.dart` hace un import condicional entre `conexion_web.dart` (SQLite WebAssembly) y `conexion_no_web.dart`. `conexion_local.dart` describe el resultado. |
| `widgets/` | `alerta_stock.dart` e `importe_usd.dart`. |
| `utils/` | `formato.dart`: `formatearUsd`, `formatearCosto` y `formatearFechaHora`. |

El directorio `web/` aloja `sqlite3.wasm` y `drift_worker.js` del release oficial `drift-2.35.4`. Se sirven desde el mismo origen que la aplicación, con `application/wasm` como tipo de contenido del módulo. Las pruebas están en `test/` (`models`, `utils`, `viewmodels`, `views`, `integration` y `support`) y en `e2e/` (Playwright). [Configuración de Drift para web](https://drift.simonbinder.eu/platforms/web/)

## 6. Diseño de las pantallas

| Pantalla | Componentes, acciones y navegación |
| --- | --- |
| **Inventario** — RF-03 a RF-06, RF-10 y RF-11 | Será la pantalla inicial. Mostrará los productos activos, sus existencias, costo y alerta de stock bajo. Incluirá búsqueda por un fragmento del nombre y filtro por categoría. La comparación de nombres en Dart usará minúsculas para encontrar, por ejemplo, «Cuaderno» con «cuad» o «CUAD». El valor total abarcará todos los productos activos, con independencia de los filtros de la lista. Desde aquí se podrá crear, editar o archivar un producto y abrir los flujos de entrada, salida e historial. |
| **Registro y edición de productos** — RF-01 y RF-02 | Usará el mismo formulario para nombre, categoría, costo unitario y stock mínimo. El alta guardará cero unidades y la edición conservará el stock y el historial. Guardar con éxito o cancelar devolverá al inventario. Un dato inválido mantendrá abierto el formulario con un mensaje que permita corregirlo. |
| **Movimientos e historial** — RF-07 a RF-09 | Reunirá el formulario de entrada o salida y la consulta del historial. El formulario mostrará productos activos y podrá abrirse con el producto seleccionado en Inventario. El historial mostrará producto, tipo, cantidad, fecha y hora, incluyendo los movimientos de productos archivados. Se podrá abrir el historial aunque el inventario activo esté vacío y volver a Inventario desde esta misma pantalla. |

En Chrome se verificará la navegación por teclado, el foco visible y que el lector de pantalla de escritorio anuncie los controles y mensajes con la semántica web de Flutter activa. La alerta se mostrará como texto cuando el stock de un producto activo sea menor o igual a su mínimo, incluso si ambos son cero. [Accesibilidad de Flutter Web](https://docs.flutter.dev/ui/accessibility/web-accessibility)

## 7. Diseño de la base de datos

Drift abrirá SQLite mediante WebAssembly y elegirá un mecanismo de almacenamiento según las capacidades y la configuración de Chrome. Puede utilizar OPFS, el sistema de archivos privado del origen, o IndexedDB. Algunos modos de OPFS requieren las cabeceras COOP y COEP para el aislamiento entre orígenes. Al verificar la persistencia se registrará el modo seleccionado por Drift. Una base solo en memoria pierde su contenido al cerrar, y el modo IndexedDB sin coordinación entre pestañas se debe usar en una sola pestaña. [Modos de almacenamiento de Drift](https://drift.simonbinder.eu/platforms/web/#supported-storage-implementations)

Las claves foráneas se habilitarán al abrir cada conexión, antes de iniciar transacciones. Los campos obligatorios tendrán `NOT NULL` y las restricciones de valores se expresarán con `CHECK`. Las columnas enteras con restricciones incluirán una comprobación del tipo almacenado, ya que declarar `INTEGER` solo asigna afinidad a la columna. [Tipos de SQLite](https://www.sqlite.org/datatype3.html) · [Claves foráneas de SQLite](https://www.sqlite.org/foreignkeys.html)

### Tabla `productos`

| Campo | Tipo SQLite | Restricción |
| --- | --- | --- |
| `id` | `INTEGER` | Clave primaria. |
| `nombre` | `TEXT` | Obligatorio, recortado y no vacío. |
| `categoria` | `TEXT` | Obligatoria, recortada y no vacía. |
| `costo_centavos` | `INTEGER` | Obligatorio y mayor o igual a cero. |
| `stock_actual` | `INTEGER` | Obligatorio y mayor o igual a cero, con valor inicial de cero. |
| `stock_minimo` | `INTEGER` | Obligatorio y mayor o igual a cero. |
| `archivado` | `INTEGER` | Obligatorio. Solo admite `0` para activo y `1` para archivado, con `0` como valor inicial. Si vale `1`, `stock_actual` debe ser cero. |

### Tabla `movimientos`

| Campo | Tipo SQLite | Restricción |
| --- | --- | --- |
| `id` | `INTEGER` | Clave primaria. |
| `producto_id` | `INTEGER` | Obligatorio, clave foránea hacia `productos.id` con borrado restringido. |
| `tipo` | `TEXT` | Obligatorio. Admite `entrada` o `salida`. |
| `cantidad` | `INTEGER` | Obligatoria y mayor que cero. |
| `fecha_hora` | `TEXT` | Obligatoria. Se guardará en formato ISO 8601 en UTC y se mostrará en la hora local. |

```mermaid
erDiagram
    PRODUCTOS ||..o{ MOVIMIENTOS : registra
    PRODUCTOS {
        INTEGER id PK
        TEXT nombre
        TEXT categoria
        INTEGER costo_centavos
        INTEGER stock_actual
        INTEGER stock_minimo
        INTEGER archivado
    }
    MOVIMIENTOS {
        INTEGER id PK
        INTEGER producto_id FK
        TEXT tipo
        INTEGER cantidad
        TEXT fecha_hora
    }
```

Un producto puede tener cero o más movimientos. Cada movimiento pertenece a un solo producto. [Sintaxis del diagrama entidad-relación de Mermaid](https://mermaid.js.org/syntax/entityRelationshipDiagram)

Al registrar o editar, se recortarán el nombre y la categoría y se rechazarán si quedan vacíos. El costo se validará como texto antes de convertirlo a centavos enteros. Se rechazarán los costos negativos o con más de dos decimales, sin redondearlos. Para valorar el inventario se sumará el costo actual en centavos por las existencias de cada producto activo. El costo y el total se mostrarán en USD con dos decimales. Al implementar los cálculos se comprobará que las conversiones conserven los centavos exactos, ya que los enteros de Dart compilado a JavaScript tienen menos precisión que los enteros de SQLite. [Representación numérica de Dart](https://dart.dev/resources/language/number-representation)

Archivar actualizará el estado solo si el producto sigue activo y su stock guardado es cero. Los archivados quedarán fuera del inventario, la búsqueda, los filtros, las alertas, la valoración y el selector de movimientos. La consulta de historial enlazará los movimientos con los productos sin filtrar por estado. La eliminación permanente y la reactivación quedan fuera del MVP.

## 8. Gestión del estado y persistencia

1. El ViewModel usará la validación del modelo para comprobar que la cantidad sea un entero positivo y esperará la respuesta del repositorio de forma asíncrona. Mientras se guarda, mostrará el estado de carga y deshabilitará un nuevo envío del formulario.
2. El repositorio pedirá al servicio una transacción de escritura. Dentro de ella consultará el producto y su stock vigentes, rechazará productos archivados y comprobará las unidades disponibles en una salida. Actualizará el stock y comprobará que cambió exactamente una fila antes de insertar el movimiento con el producto, tipo, cantidad, fecha y hora dentro de esa misma transacción.
3. Cualquier rechazo o error antes de confirmar revertirá la transacción completa. Una salida por toda la cantidad disponible dejará cero unidades. El ViewModel mostrará un mensaje según la causa, como stock insuficiente. [Transacciones de Drift](https://drift.simonbinder.eu/dart_api/transactions/)
4. Tras confirmar la escritura, el ViewModel recargará el historial y notificará el nuevo estado. Al volver a Inventario, su ViewModel volverá a consultar el repositorio y actualizará las existencias, las alertas y el valor total. Si falla una recarga posterior a la confirmación, se informará que el movimiento quedó guardado y se permitirá reintentar la consulta.

Tras el alta, el repositorio cambiará el stock únicamente mediante entradas y salidas válidas. El inventario también se recargará tras crear, editar o archivar un producto. Los datos se guardarán al confirmar cada operación y los ViewModels los cargarán desde SQLite al reabrir la aplicación.

### Persistencia en Chrome

Para recuperar la base al cerrar y reabrir Chrome, se utilizará el mismo perfil normal, el mismo nombre de base y el mismo origen web, definido por esquema, host y puerto. Cambiar de perfil, navegador u origen accede a otro espacio de almacenamiento. Borrar los datos del sitio elimina la base guardada. El modo incógnito, las cuotas y las políticas de almacenamiento del navegador pueden limitar o eliminar los datos locales. El aislamiento por origen separa sitios, pero no identifica usuarios y no protege frente a código del mismo origen o a quien tenga acceso al perfil. [Almacenamiento web en Chrome](https://web.dev/articles/storage-for-the-web)

**Verificación de persistencia.** En un perfil de prueba, servir el build desde un origen fijo, registrar productos y movimientos, editar y archivar un producto, cerrar Chrome y reabrir la misma URL en el mismo perfil. Comprobar existencias, estado e historial. En una prueba separada con datos ficticios, borrar los datos del sitio y comprobar que el inventario inicia vacío.

### Disponibilidad sin internet

El almacenamiento de SQLite conserva los datos, mientras que el servidor estático proporciona los archivos para abrir la aplicación. Se servirá `build/web` desde un origen local fijo, con los recursos de Flutter, las fuentes necesarias, el módulo SQLite WebAssembly y el worker disponibles localmente. `flutter build web` es el comando de compilación. Para ejecutar y verificar sin internet, se compilará con `flutter build web --no-web-resources-cdn` para servir los recursos del motor desde el propio build. El WebAssembly de SQLite es independiente del modo de compilación de la aplicación Flutter. [Recursos web locales de Flutter](https://docs.flutter.dev/deployment/web#serve-assets-from-a-cdn-or-self-hosted-origin)

**Verificación sin internet.** Desconectar el acceso a internet conservando el servidor estático en `localhost`. Abrir la aplicación o recargarla en Chrome y ejecutar los flujos del MVP, comprobando que los recursos arranquen sin solicitudes a orígenes externos. Esta prueba no depende de que la página ya esté cargada. Apagar el servidor local es una condición distinta. El arranque sin acceso al origen requeriría una estrategia explícita de caché de recursos. Flutter ya no genera ni registra automáticamente un service worker de caché. [Inicialización de Flutter Web](https://docs.flutter.dev/platform-integration/web/initialization)

## 9. Ejemplo de funcionamiento — BDD-15

1. **Inventario vacío.** El ViewModel de Inventario consultará el repositorio y la vista mostrará la lista vacía.
2. **Alta de Cuaderno.** El formulario enviará al ViewModel el nombre, la categoría Papelería, el costo de USD 2,00 y el mínimo de tres unidades. El repositorio guardará 200 centavos de costo y cero unidades.
3. **Entrada de diez.** El ViewModel de Movimientos solicitará la entrada. La transacción guardará las diez unidades y el primer movimiento. Con diez unidades, Cuaderno quedará por encima de su mínimo.
4. **Salida de siete.** La siguiente transacción guardará la salida y dejará tres unidades. Al recargar el inventario se mostrará la alerta por llegar al mínimo y el total será de 600 centavos, es decir, USD 6,00.
5. **Intento de retirar cuatro.** El repositorio rechazará la salida por stock insuficiente. Se mantendrán las tres unidades y los dos movimientos válidos.
6. **Reapertura.** Al cerrar Chrome y abrir la aplicación en el mismo perfil y origen web, los ViewModels recuperarán las tres unidades y los dos movimientos desde la base local.

## 10. Principios SOLID aplicados

- **Responsabilidad única.** La vista de Movimientos mostrará el formulario y el historial. Su ViewModel coordinará la solicitud y el estado de la pantalla. El repositorio resolverá si el movimiento es válido y el servicio ejecutará la transacción. Por ejemplo, un cambio en cómo se muestra la alerta se resolverá en la interfaz sin tocar la escritura de movimientos.
- **Inversión de dependencias.** Los ViewModels recibirán por constructor el contrato del repositorio y `main.dart` les entregará su implementación SQLite. Así se podrá comprobar el comportamiento del ViewModel con un repositorio de prueba que simule una salida rechazada. Un contrato compartido y una implementación local son suficientes para el MVP.

## 11. Decisiones de implementación

| Decisión | Motivo | Alternativa descartada |
| --- | --- | --- |
| Esquema escrito en SQL dentro de `StockEasyDatabase` (subclase de `GeneratedDatabase`) y consultas con `customSelect` y `customUpdate` y parámetros `Variable`. | Las restricciones `CHECK` con `typeof` y la regla `archivado = 0 OR stock_actual = 0` quedan visibles en un solo lugar. No hay código generado que haya que explicar ni `build_runner` en CI. | Tablas Dart con generación de código (`drift_dev`). |
| `drift/wasm.dart` directamente, sin `drift_flutter`. | `drift_flutter` agregaba unos 20 paquetes que solo sirven en Android e iOS (`path_provider`, `jni`, `objective_c`). | `drift_flutter`. |
| `ListenableBuilder` del SDK para escuchar al ViewModel. | `ChangeNotifier` ya es un `Listenable`. No hace falta una dependencia de inyección como `provider`. | `provider`. |
| Cada ViewModel de pantalla se crea desde `InventarioViewModel.crearFormulario` y `crearMovimientos`, y la vista que lo recibe lo libera en `dispose`. | Las vistas nunca reciben el repositorio y siguen sin conocer la capa de datos (RNF-06). | Pasar el repositorio a las vistas. |
| Validación de los cuatro campos con `Producto.validar` antes de guardar. | El formulario muestra todos los errores a la vez y el repositorio no recibe datos inválidos. | Mostrar solo el primer error. |
| Total con `BigInt`. Cantidades y costos menores o iguales a 2⁵³ − 1. Entradas que superarían ese límite se rechazan con `excedeRango`. | En Flutter Web los `int` son números de JavaScript. Por encima de 2⁵³ − 1 dos valores distintos pueden quedar iguales. | Redondear en silencio. |
| `SemanticsBinding.instance.ensureSemantics()` en `main.dart`. | El lector de pantalla y las pruebas E2E encuentran los controles por nombre (RNF-04). | Esperar a que la persona active la accesibilidad con el botón oculto de Flutter. |
| `addSemanticIndexes: false` en los `ListView` de las tres pantallas. | Las páginas mezclan tarjetas y espaciadores. Con índices quedaban nodos semánticos vacíos que bloqueaban clics al volver de otra pantalla ([investigación](investigacion.md), sección 4.3). | Valor por defecto. |
| Compilación con `--no-web-resources-cdn`, también en CI. | La compilación por defecto pide CanvasKit y la fuente Roboto a `gstatic.com` y no arranca sin internet. | Compilación por defecto. |

## 12. Persistencia observada en Chrome

Con la compilación release servida en `http://127.0.0.1:7357` sin cabeceras COOP/COEP, Drift eligió **IndexedDB (`sharedIndexedDb`)**. La aplicación muestra el modo al pie del inventario. OPFS requiere funciones del navegador que dependen de esas cabeceras, y la documentación de Drift indica que IndexedDB es persistente. Lo verificamos de forma automática:

- **Reapertura:** la prueba E2E RNF-02 cierra Chrome y vuelve a abrir el mismo perfil, y se conservan las existencias, el estado de archivo y el historial. Capturas `13` a `15` en [`evidencias/capturas/`](../evidencias/capturas).
- **Borrado de datos del sitio:** `Storage.clearDataForOrigin` deja el inventario vacío. Captura `16`.
- **Otro origen:** el puerto 7358 no ve los datos del 7357. Captura `19`.
- **Sin internet:** no hay solicitudes fuera de `127.0.0.1`. Capturas `17` y `18`.

## 13. Pruebas por capa

| Capa | Pruebas | Tipo |
| --- | --- | --- |
| Modelos y formato | `test/models`, `test/utils` | Unitarias |
| Repositorio y esquema | `test/integration/sqlite_inventario_repository_test.dart` (SQLite nativo) | Integración |
| ViewModels | `test/viewmodels` con `RepositorioEnMemoria` | Unitarias |
| Vistas | `test/views` | Widgets |
| Flujo BDD-15 | `test/integration/flujo_bdd15_test.dart` (vistas, ViewModels y SQLite real, con reapertura) | Integración |
| Aplicación compilada en Chrome | `e2e/tests` (Playwright) | Extremo a extremo |

La trazabilidad de cada escenario BDD con sus pruebas está en [`evidencias/trazabilidad_bdd.md`](../evidencias/trazabilidad_bdd.md).
