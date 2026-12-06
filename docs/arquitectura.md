# StockEasy — Arquitectura y diseño

## 1. Descripción general

StockEasy será una aplicación Android que funciona sin conexión. Tendrá tres pantallas, un ViewModel por pantalla y un repositorio de inventario compartido. SQLite será la fuente de los datos guardados en el dispositivo. El diseño parte de la [propuesta](propuesta.md), la [bitácora de IA](bitacora_ia.md) y la [especificación del MVP](../spec/spec.md).

## 2. Decisiones tecnológicas

| Decisión | Necesidad que resuelve |
| --- | --- |
| Flutter | Construir la interfaz Android con controles reutilizables para listas, formularios y alertas. |
| Dart | Escribir la lógica del inventario y coordinar las operaciones asíncronas de la interfaz y la base de datos. |
| SQLite | Conservar productos y movimientos en el dispositivo y guardar cada movimiento junto con su cambio de stock. |
| MVVM | Separar lo que muestra la pantalla del estado de presentación, las reglas del inventario y el acceso a datos. |
| ChangeNotifier | Avisar a la vista cuando cambia el estado de su ViewModel, por ejemplo al cargar el inventario o confirmar un guardado. [Documentación de Flutter](https://api.flutter.dev/flutter/foundation/ChangeNotifier/notifyListeners.html) |

## 3. Arquitectura MVVM

- **View.** Presentará listas, formularios, alertas y mensajes. Recogerá las acciones del usuario y se actualizará al recibir notificaciones de su ViewModel. Todo acceso a SQLite pasará por el repositorio y el servicio.
- **ViewModel.** Coordinará las acciones de la pantalla, mantendrá estados de carga y error y preparará los datos para mostrarlos. Usará el repositorio y publicará cambios con `ChangeNotifier`.
- **Model.** Representará los productos y movimientos con objetos Dart independientes de la interfaz y de SQLite. Aquí se definirán las validaciones que dependen del dato ingresado, como el costo unitario y la cantidad.
- **Repository.** Expondrá operaciones para consultar el inventario activo y el historial, guardar o archivar productos y registrar movimientos. Convertirá filas en modelos y aplicará las reglas que dependen del estado guardado, como verificar el stock antes de una salida.
- **Servicio SQLite.** Abrirá la base local, configurará su esquema y sus claves foráneas y ejecutará consultas y transacciones solicitadas por el repositorio.

La separación se adapta al tamaño del MVP. [Guía de arquitectura de Flutter](https://docs.flutter.dev/app-architecture/guide)

## 4. Diagrama de arquitectura

```mermaid
flowchart TD
    V["Views de Flutter"] -->|acciones| VM["ViewModels"]
    VM -->|estado y notificaciones| V
    VM -->|usa el contrato| R["Repositorio de inventario"]
    VM -->|usa| M["Modelos Producto y Movimiento"]
    R -->|crea y consulta| M
    R -->|consulta y escritura| S["Servicio SQLite"]
    S -->|persiste| DB[("Base SQLite local")]
```

[Diagramas Mermaid en GitHub](https://docs.github.com/en/get-started/writing-on-github/working-with-advanced-formatting/creating-diagrams)

## 5. Estructura de carpetas propuesta

| Ruta bajo `lib/` | Responsabilidad y archivos principales |
| --- | --- |
| `main.dart` | Punto de entrada. Creará el servicio, el repositorio y los ViewModels e iniciará la navegación en Inventario. |
| `models/` | Datos y validaciones de dominio en `producto.dart` y `movimiento.dart`. |
| `views/` | Pantallas en `inventario_view.dart`, `producto_form_view.dart` y `movimientos_view.dart`. |
| `viewmodels/` | Estado y acciones en `inventario_viewmodel.dart`, `producto_form_viewmodel.dart` y `movimientos_viewmodel.dart`. |
| `repositories/` | Contrato en `inventario_repository.dart` e implementación local en `sqlite_inventario_repository.dart`. |
| `services/` | Apertura de la base, esquema y transacciones en `sqlite_service.dart`. |
| `widgets/` | Componentes reutilizables como `alerta_stock.dart` e `importe_usd.dart`. |

## 6. Diseño de las pantallas

| Pantalla | Componentes, acciones y navegación |
| --- | --- |
| **Inventario** — RF-03 a RF-06, RF-10 y RF-11 | Será la pantalla inicial. Mostrará los productos activos, sus existencias, costo y alerta de stock bajo. Incluirá búsqueda por un fragmento del nombre y filtro por categoría. La comparación de nombres en Dart usará minúsculas para encontrar, por ejemplo, «Cuaderno» con «cuad» o «CUAD». El valor total abarcará todos los productos activos, con independencia de los filtros de la lista. Desde aquí se podrá crear, editar o archivar un producto y abrir los flujos de entrada, salida e historial. |
| **Registro y edición de productos** — RF-01 y RF-02 | Usará el mismo formulario para nombre, categoría, costo unitario y stock mínimo. El alta guardará cero unidades y la edición conservará el stock y el historial. Guardar con éxito o cancelar devolverá al inventario. Un dato inválido mantendrá abierto el formulario con un mensaje que permita corregirlo. |
| **Movimientos e historial** — RF-07 a RF-09 | Reunirá el formulario de entrada o salida y la consulta del historial. El formulario mostrará productos activos y podrá abrirse con el producto seleccionado en Inventario. El historial mostrará producto, tipo, cantidad, fecha y hora, incluyendo los movimientos de productos archivados. Se podrá abrir el historial aunque el inventario activo esté vacío y volver a Inventario desde esta misma pantalla. |

Los controles tendrán etiquetas que pueda anunciar el lector de pantalla. La alerta se mostrará como texto cuando el stock de un producto activo sea menor o igual a su mínimo, incluso si ambos son cero.

## 7. Diseño de la base de datos

La base se ubicará en el almacenamiento privado de la aplicación. Las claves foráneas se habilitarán al abrir cada conexión, antes de iniciar transacciones. Los campos obligatorios tendrán `NOT NULL` y las restricciones de valores se expresarán con `CHECK`. Las columnas enteras con restricciones incluirán una comprobación del tipo almacenado, ya que declarar `INTEGER` solo asigna afinidad a la columna. [Tipos de SQLite](https://www.sqlite.org/datatype3.html) · [Claves foráneas de SQLite](https://www.sqlite.org/foreignkeys.html)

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

Al registrar o editar, se recortarán el nombre y la categoría y se rechazarán si quedan vacíos. El costo se validará como texto antes de convertirlo a centavos enteros. Se rechazarán los costos negativos o con más de dos decimales, sin redondearlos. Para valorar el inventario se sumará el costo actual en centavos por las existencias de cada producto activo. El costo y el total se mostrarán en USD con dos decimales.

Archivar actualizará el estado solo si el producto sigue activo y su stock guardado es cero. Los archivados quedarán fuera del inventario, la búsqueda, los filtros, las alertas, la valoración y el selector de movimientos. La consulta de historial enlazará los movimientos con los productos sin filtrar por estado. La eliminación permanente y la reactivación quedan fuera del MVP.

## 8. Gestión del estado y persistencia

1. El ViewModel usará la validación del modelo para comprobar que la cantidad sea un entero positivo y esperará la respuesta del repositorio de forma asíncrona. Mientras se guarda, mostrará el estado de carga y deshabilitará un nuevo envío del formulario.
2. El repositorio pedirá al servicio una transacción de escritura. Dentro de ella consultará el producto y su stock vigentes, rechazará productos archivados y comprobará las unidades disponibles en una salida. Actualizará el stock y comprobará que cambió exactamente una fila antes de insertar el movimiento con el producto, tipo, cantidad, fecha y hora dentro de esa misma transacción.
3. Cualquier rechazo o error antes de confirmar revertirá la transacción completa. Una salida por toda la cantidad disponible dejará cero unidades. El ViewModel mostrará un mensaje según la causa, como stock insuficiente. [Transacciones de SQLite](https://www.sqlite.org/lang_transaction.html)
4. Tras confirmar la escritura, el ViewModel recargará el historial y notificará el nuevo estado. Al volver a Inventario, su ViewModel volverá a consultar el repositorio y actualizará las existencias, las alertas y el valor total. Si falla una recarga posterior a la confirmación, se informará que el movimiento quedó guardado y se permitirá reintentar la consulta.

Tras el alta, el repositorio cambiará el stock únicamente mediante entradas y salidas válidas. El inventario también se recargará tras crear, editar o archivar un producto. Los datos se guardarán al confirmar cada operación y los ViewModels los cargarán desde SQLite al reabrir la aplicación.

## 9. Ejemplo de funcionamiento — BDD-15

1. **Inventario vacío.** El ViewModel de Inventario consultará el repositorio y la vista mostrará la lista vacía.
2. **Alta de Cuaderno.** El formulario enviará al ViewModel el nombre, la categoría Papelería, el costo de USD 2,00 y el mínimo de tres unidades. El repositorio guardará 200 centavos de costo y cero unidades.
3. **Entrada de diez.** El ViewModel de Movimientos solicitará la entrada. La transacción guardará las diez unidades y el primer movimiento. Con diez unidades, Cuaderno quedará por encima de su mínimo.
4. **Salida de siete.** La siguiente transacción guardará la salida y dejará tres unidades. Al recargar el inventario se mostrará la alerta por llegar al mínimo y el total será de 600 centavos, es decir, USD 6,00.
5. **Intento de retirar cuatro.** El repositorio rechazará la salida por stock insuficiente. Se mantendrán las tres unidades y los dos movimientos válidos.
6. **Reapertura.** Los ViewModels recuperarán las tres unidades y los dos movimientos desde la base local.

## 10. Principios SOLID aplicados

- **Responsabilidad única.** La vista de Movimientos mostrará el formulario y el historial. Su ViewModel coordinará la solicitud y el estado de la pantalla. El repositorio resolverá si el movimiento es válido y el servicio ejecutará la transacción. Por ejemplo, un cambio en cómo se muestra la alerta se resolverá en la interfaz sin tocar la escritura de movimientos.
- **Inversión de dependencias.** Los ViewModels recibirán por constructor el contrato del repositorio y `main.dart` les entregará su implementación SQLite. Así se podrá comprobar el comportamiento del ViewModel con un repositorio de prueba que simule una salida rechazada. Un contrato compartido y una implementación local son suficientes para el MVP.
