# StockEasy — Especificación del MVP

## 1. Descripción general

StockEasy es una aplicación Flutter Web para gestionar el inventario de pequeños negocios en Google Chrome. Guarda los productos, sus existencias y el historial de movimientos en SQLite mediante Drift con WebAssembly y almacenamiento local del navegador. Esta especificación parte de la [propuesta](../docs/propuesta.md) y define requisitos y escenarios BDD para guiar el desarrollo y las pruebas.

## 2. Objetivo y usuarios

El objetivo es que los negocios puedan consultar cuántas unidades tienen, registrar cambios en las existencias y detectar qué productos necesitan reposición. La aplicación está dirigida a propietarios y empleados de pequeños negocios que gestionan inventario durante la jornada.

## 3. Alcance del MVP

El MVP incluye la gestión y consulta de productos, la búsqueda y el filtrado del inventario, las entradas y salidas, el historial, las alertas de stock bajo y el cálculo del valor total. Las funciones operan sin internet cuando Chrome tiene disponible la aplicación y sus recursos desde un servidor estático local.

Quedan fuera del alcance el backend, la autenticación, los pagos, la facturación, la sincronización en la nube, los servicios externos de datos, la eliminación permanente y la reactivación de productos.

## 4. Requisitos funcionales

| ID | Requisito funcional |
| --- | --- |
| RF-01 | Registrar un producto con nombre y categoría obligatorios, costo unitario válido en USD y stock mínimo, con cero unidades iniciales. |
| RF-02 | Editar el nombre, la categoría, el costo unitario y el stock mínimo de un producto con las mismas validaciones del registro. |
| RF-03 | Archivar un producto con stock cero, excluirlo de las operaciones y consultas del inventario activo y conservar su historial. |
| RF-04 | Consultar el inventario activo y ver las existencias actuales de los productos listados. |
| RF-05 | Buscar productos activos por coincidencia parcial en el nombre, sin distinguir mayúsculas de minúsculas. |
| RF-06 | Filtrar los productos activos por categoría. |
| RF-07 | Registrar una entrada para un producto activo y aumentar sus existencias por la cantidad indicada. |
| RF-08 | Registrar una salida para un producto activo y reducir sus existencias por la cantidad indicada, siempre que haya unidades suficientes. |
| RF-09 | Consultar los datos de los movimientos válidos desde el historial, incluidos los de productos archivados. |
| RF-10 | Mostrar una alerta cuando las existencias de un producto activo sean menores o iguales a su stock mínimo. |
| RF-11 | Calcular en centavos enteros el valor del inventario a partir del costo unitario actual y las existencias de cada producto activo, y mostrarlo en USD con dos decimales. |

## 5. Requisitos no funcionales

| ID | Requisito y forma de verificarlo |
| --- | --- |
| RNF-01 | **Funcionamiento sin internet.** Desconectar el equipo de internet y mantener disponible el servidor estático local. Abrir StockEasy en Chrome y ejecutar los criterios de RF-01 a RF-11. Comprobar en el panel de red que la carga y las operaciones usan los recursos locales, incluidos los de SQLite y, si corresponde, los del renderizador y las fuentes. |
| RNF-02 | **Persistencia local.** Guardar los productos, sus existencias, su estado y los movimientos en SQLite mediante Drift con WebAssembly. Después de confirmar altas, ediciones, movimientos y un archivo con stock cero, cerrar Chrome y volver a abrir la aplicación en el mismo perfil normal y origen fijo. Comprobar que los datos y el historial se conservan. En un perfil de prueba, borrar los datos del sitio y verificar que los registros anteriores dejan de estar disponibles. |
| RNF-03 | **Facilidad de uso.** Desde el inventario, se puede iniciar el registro de un producto, una entrada y una salida mediante controles con etiquetas visibles. Al intentar una salida que supera las existencias, el mensaje indica que el stock es insuficiente. |
| RNF-04 | **Accesibilidad.** En Chrome, recorrer con teclado los campos de producto y los controles para guardar y registrar movimientos. Con un lector de pantalla de escritorio y la semántica web activa, comprobar que esos controles anuncian su función y que la alerta de stock bajo se puede leer como texto. |
| RNF-05 | **Seguridad de los datos locales.** Usar el almacenamiento aislado por origen y perfil de Chrome. Con datos ficticios, servir la aplicación en otro puerto y comprobar que el inventario del primer origen no aparece allí. Verificar en el panel de red de Chrome que las operaciones no envían datos de inventario a servicios externos. |
| RNF-06 | **Mantenibilidad.** Usar Flutter Web y Dart con arquitectura MVVM. En la revisión de código, comprobar que la interfaz, la lógica de presentación y el acceso a datos se distinguen, y que las pantallas acceden a los datos mediante el ViewModel y el repositorio. |

La persistencia se comprueba con el mismo navegador, perfil y origen web, definido por esquema, host y puerto. Cambiar de origen o perfil hace que Chrome use otro almacenamiento. Borrar los datos del sitio puede eliminar la base, y las cuotas y políticas del navegador condicionan su conservación.

La persistencia se verifica recuperando los registros tras reabrir Chrome. La disponibilidad sin internet se verifica al cargar y usar la interfaz desde el servidor estático local. Abrir la aplicación con ese servidor apagado requeriría una estrategia adicional de caché, que no se da por hecha en el MVP.

Referencias para estas verificaciones en las guías oficiales de [Drift para web](https://drift.simonbinder.eu/platforms/web/), [Flutter Web](https://docs.flutter.dev/platform-integration/web/faq) y [accesibilidad web de Flutter](https://docs.flutter.dev/ui/accessibility/web-accessibility).

## 6. Reglas de negocio

| ID | Regla |
| --- | --- |
| RN-01 | Cada producto tiene nombre, categoría, costo unitario y cantidad mínima de existencias. Al registrar o editar, se eliminan los espacios al inicio y al final del nombre y la categoría. Ambos campos son obligatorios y se rechazan si quedan vacíos. |
| RN-02 | Un producto se registra con cero unidades. |
| RN-03 | Las existencias cambian únicamente mediante entradas y salidas válidas. |
| RN-04 | La cantidad de cada entrada o salida es un número entero positivo. |
| RN-05 | El costo unitario se expresa en dólares estadounidenses (USD), es mayor o igual a cero y acepta hasta dos decimales. Al registrar o editar, se rechazan los costos con más de dos decimales sin redondearlos. |
| RN-06 | El stock mínimo es un número entero mayor o igual a cero. |
| RN-07 | Las existencias nunca pueden ser negativas. Una salida por la totalidad de las existencias deja el stock en cero. |
| RN-08 | Se muestra una alerta de stock bajo si las existencias de un producto activo son menores o iguales al mínimo establecido. |
| RN-09 | El valor total es la suma del costo unitario actual multiplicado por las existencias de cada producto activo. Los cálculos monetarios usan centavos enteros y todos los importes se muestran en USD con dos decimales. |
| RN-10 | Solo se puede archivar un producto con stock cero. El MVP excluye la eliminación permanente y la reactivación. |
| RN-11 | Los movimientos de los productos archivados se conservan y siguen disponibles desde el historial. |
| RN-12 | Cada movimiento válido registra el producto, la fecha y hora, la cantidad y el tipo de movimiento, entrada o salida. |
| RN-13 | Un movimiento rechazado mantiene las existencias y el historial tal como estaban antes del intento. |
| RN-14 | La búsqueda encuentra nombres de productos activos que contienen el texto ingresado, sin distinguir mayúsculas de minúsculas. |
| RN-15 | Los productos archivados se excluyen del inventario activo, las búsquedas, los filtros, las alertas y la valoración. |
| RN-16 | Los productos archivados quedan fuera de las opciones de entrada y salida. Cualquier intento de registrar un movimiento para ellos se rechaza. |

## 7. Historias de usuario

- **RF-01** — Como empleado, quiero registrar un producto, para incorporarlo al inventario.
- **RF-02** — Como propietario, quiero editar los datos de un producto, para mantener actualizados su costo y su mínimo de existencias.
- **RF-03** — Como propietario, quiero archivar un producto sin existencias, para indicar que ya no lo manejo y conservar sus movimientos.
- **RF-04** — Como empleado, quiero consultar el inventario, para saber cuántas unidades hay de cada producto.
- **RF-05** — Como empleado, quiero buscar un producto por nombre, para encontrarlo cuando necesito consultar su stock.
- **RF-06** — Como empleado, quiero filtrar los productos por categoría, para consultar los de un mismo grupo.
- **RF-07** — Como empleado, quiero registrar una entrada, para reflejar la mercadería recibida.
- **RF-08** — Como empleado, quiero registrar una salida, para reflejar las unidades que se retiraron.
- **RF-09** — Como propietario, quiero consultar el historial de movimientos, para entender cómo cambiaron las existencias.
- **RF-10** — Como propietario, quiero ver alertas de stock bajo, para decidir qué productos reponer.
- **RF-11** — Como propietario, quiero consultar el valor total del inventario, para conocer el valor de las unidades que quedan.

## 8. Criterios de aceptación

| RF | Criterio verificable |
| --- | --- |
| RF-01 | Con datos válidos, se crea un producto con stock cero, sin movimientos y con el nombre y la categoría recortados. Se aceptan costos no negativos con hasta dos decimales y un mínimo entero no negativo. Si el nombre o la categoría quedan vacíos, o si el costo o el mínimo incumplen sus reglas, el producto no se crea. |
| RF-02 | Una edición válida guarda el nombre y la categoría recortados y los demás datos editados, y conserva las existencias y el historial. Si algún campo incumple las validaciones del registro, se conservan los datos anteriores. |
| RF-03 | Con stock cero, el producto queda archivado, se aplican RN-15 y RN-16, y sus movimientos siguen disponibles desde el historial. Con stock positivo, se rechaza el archivo y se conserva el estado anterior. El MVP carece de opciones de eliminación permanente y reactivación. |
| RF-04 | La consulta muestra las existencias actuales de los productos activos, incluso las de aquellos con stock cero. Si no hay productos activos, la lista está vacía. |
| RF-05 | Buscar «cuad», «CUAD» o «der» encuentra Cuaderno si está activo. Una búsqueda sin coincidencias entre productos activos devuelve una lista vacía, incluso si coincide con un producto archivado. |
| RF-06 | Al seleccionar una categoría, aparecen solo los productos activos de esa categoría. |
| RF-07 | En un producto activo, una cantidad entera positiva aumenta el stock en esa cantidad y añade una entrada al historial. Se rechazan las entradas con cero o cantidades negativas o fraccionarias y todas las entradas para productos archivados, sin cambios en existencias ni historial. |
| RF-08 | En un producto activo, una cantidad entera positiva que no supera las existencias reduce el stock y añade una salida al historial. Si la cantidad es igual al stock, quedan cero unidades. Se rechazan las salidas con una cantidad excesiva, cero, negativa o fraccionaria y todas las salidas para productos archivados, sin cambios en existencias ni historial. |
| RF-09 | Cada movimiento consultado muestra el producto, la fecha y hora, la cantidad y el tipo. Los movimientos válidos de un producto archivado siguen disponibles desde el historial. |
| RF-10 | Un producto activo genera una alerta cuando su stock es igual o inferior al mínimo, incluso cuando ambos son cero. Los productos activos por encima del mínimo y los archivados se excluyen de las alertas. |
| RF-11 | El costo unitario y el total se muestran en USD con dos decimales. Cambiar un costo actualiza el total en la siguiente consulta. Al revisar el cálculo se comprueba que solo incluye productos activos y que multiplica y suma centavos enteros. Por ejemplo, tres unidades con costo de USD 0,10 dan un total de USD 0,30. |

## 9. Escenarios BDD

### BDD-01 — Registrar un producto con valores cero permitidos

- **Dado** que el inventario está vacío.
- **Cuando** registro Lápiz, de categoría Papelería, con espacios al inicio y al final de ambos textos, costo unitario de 0 y stock mínimo de 0.
- **Entonces** el nombre y la categoría se guardan sin los espacios de los extremos, el costo se muestra como USD 0,00, las existencias son cero y el historial está vacío.

### BDD-02 — Rechazar datos inválidos al registrar o editar

- **Dado** un formulario con datos válidos para un producto nuevo o para editar uno existente.
- **Cuando** intento guardar, en pruebas separadas, un costo unitario de −1 o 0,101, o un stock mínimo de −1 o 1,5, manteniendo válidos los demás campos.
- **Entonces** se rechaza cada intento. En el registro no se crea un producto y en la edición se conservan los datos anteriores.

### BDD-03 — Editar los datos sin cambiar las existencias

- **Dado** un producto con cinco unidades y una entrada de cinco en su historial.
- **Cuando** guardo un nuevo nombre y otra categoría, ambos con espacios al inicio y al final, un costo unitario de 4,5 y un stock mínimo de 2.
- **Entonces** se guardan ambos textos sin los espacios de los extremos, el costo se muestra como USD 4,50 y el mínimo es 2. Se mantienen las cinco unidades y la misma entrada en el historial.

### BDD-04 — Archivar con stock cero y consultar el historial

- **Dado** un producto con cero unidades y un historial con una entrada y una salida de dos unidades cada una.
- **Cuando** archivo el producto y abro el historial de movimientos.
- **Entonces** el producto queda archivado y sus dos movimientos válidos siguen disponibles desde el historial. El MVP carece de opciones de eliminación permanente y reactivación.

### BDD-05 — Rechazar el archivo con stock positivo

- **Dado** un producto sin archivar con una unidad en existencias.
- **Cuando** intento archivarlo.
- **Entonces** se rechaza el archivo y el producto conserva su estado y su unidad.

### BDD-06 — Consultar las existencias del inventario

- **Dado** un inventario con seis unidades de Cuaderno y cero de Lápiz, ambos productos sin archivar.
- **Cuando** consulto el inventario.
- **Entonces** veo Cuaderno con seis unidades y Lápiz con cero.

### BDD-07 — Buscar por un fragmento del nombre

- **Dado** que Cuaderno y Lápiz son productos activos.
- **Cuando** busco «cuad», «CUAD» y «der» en consultas separadas.
- **Entonces** cada búsqueda devuelve solo Cuaderno.
- **Cuando** busco «Tijeras».
- **Entonces** la lista de resultados está vacía.

### BDD-08 — Filtrar por categoría

- **Dado** que Cuaderno y Lápiz están en Papelería, y Jabón está en Limpieza.
- **Cuando** selecciono la categoría Papelería.
- **Entonces** aparecen Cuaderno y Lápiz, y se excluye Jabón.

### BDD-09 — Registrar una entrada válida

- **Dado** un producto con dos unidades en existencias.
- **Cuando** registro una entrada de tres unidades.
- **Entonces** el stock pasa a cinco y el historial incluye una nueva entrada de tres unidades para ese producto.

### BDD-10 — Retirar todas las unidades disponibles

- **Dado** un producto con cuatro unidades en existencias.
- **Cuando** registro una salida de cuatro unidades.
- **Entonces** el stock queda en cero y el historial incluye una nueva salida de cuatro unidades para ese producto.

### BDD-11 — Rechazar cantidades inválidas y salidas excesivas

- **Dado** un producto con tres unidades en existencias y un historial con una entrada válida de tres unidades.
- **Cuando** intento, por separado, registrar entradas y salidas con cantidades de 0, −1 y 1,5, e intento registrar una salida de cuatro unidades.
- **Entonces** se rechaza cada intento, se mantienen las tres unidades y el historial conserva solo la entrada original.

### BDD-12 — Consultar los datos de los movimientos

- **Dado** que se registró una entrada de cinco unidades y una salida de dos para Cuaderno, en fechas y horas conocidas.
- **Cuando** consulto su historial.
- **Entonces** veo Cuaderno, la fecha y hora, la cantidad y el tipo en cada registro. Las cantidades son cinco para la entrada y dos para la salida, y las fechas y horas corresponden a cada movimiento.

### BDD-13 — Evaluar el stock alrededor del mínimo

- **Dado** que tres productos tienen un mínimo de tres unidades y existencias de cuatro, tres y dos unidades, respectivamente, y un cuarto producto tiene stock y mínimo de cero.
- **Cuando** consulto el inventario.
- **Entonces** hay alerta para los productos con tres, dos y cero unidades. El producto con cuatro unidades queda sin alerta.

### BDD-14 — Calcular el valor total con el costo vigente

- **Dado** que hay tres unidades de Cuaderno a USD 2,00 y dos unidades de Lápiz a USD 4,00.
- **Cuando** consulto el valor total del inventario.
- **Entonces** se muestra un total de USD 14,00.
- **Cuando** cambio el costo unitario de Cuaderno a USD 3,00 y vuelvo a consultar el total.
- **Entonces** se muestra un total de USD 17,00.

### BDD-15 — Flujo de extremo a extremo de Cuaderno

- **Dado** que el inventario está inicialmente vacío.
- **Cuando** consulto el inventario.
- **Entonces** la lista de productos está vacía.
- **Cuando** registro Cuaderno en la categoría Papelería, con costo unitario de USD 2,00 y stock mínimo de tres unidades.
- **Entonces** Cuaderno aparece en el inventario con cero unidades.
- **Cuando** registro una entrada de diez unidades.
- **Entonces** quedan diez unidades y Cuaderno queda sin alerta de stock bajo.
- **Cuando** registro una salida de siete unidades.
- **Entonces** quedan tres unidades, se activa la alerta de stock bajo y el valor total es de USD 6,00.
- **Cuando** intento retirar otras cuatro unidades.
- **Entonces** se rechaza la salida, quedan tres unidades y el historial sigue mostrando solo la entrada de diez y la salida de siete.
- **Cuando** cierro Chrome y vuelvo a abrir la aplicación con el mismo perfil normal y origen web.
- **Entonces** se conservan las tres unidades y los dos movimientos válidos.

### BDD-16 — Calcular un total en centavos enteros

- **Dado** que el inventario activo está vacío.
- **Cuando** registro Etiqueta en la categoría Papelería, con costo unitario de 0,10 y stock mínimo de cero, registro una entrada de tres unidades y consulto el valor del inventario.
- **Entonces** el costo unitario se muestra como USD 0,10 y el valor total como USD 0,30. Al revisar el cálculo se comprueba que se multiplican 10 centavos por tres y se obtienen 30 centavos.

### BDD-17 — Rechazar nombres y categorías vacíos

- **Dado** un formulario con datos válidos para registrar un producto nuevo o editar uno existente.
- **Cuando** intento guardar con el nombre vacío, el nombre con solo espacios, la categoría vacía o la categoría con solo espacios, probando cada caso por separado en el registro y la edición.
- **Entonces** se rechaza cada intento. En el registro no se crea un producto y en la edición se conservan los datos anteriores.

### BDD-18 — Excluir un producto archivado del inventario activo

- **Dado** que Cuaderno está archivado, tiene stock cero, mínimo de tres unidades y costo de USD 2,00, y que Lápiz está activo, tiene dos unidades, mínimo de dos y costo de USD 1,25. Ambos son de Papelería.
- **Cuando** consulto el inventario, busco «cuad», limpio la búsqueda, filtro por Papelería y consulto las alertas y el total.
- **Entonces** solo Lápiz aparece en el inventario, en el filtro y en las alertas. La búsqueda queda vacía y el total es de USD 2,50. Al revisar el cálculo se comprueba que solo incluyó a Lápiz.

### BDD-19 — Bloquear movimientos de un producto archivado

- **Dado** un producto archivado con cero unidades y un historial con una entrada y una salida válidas.
- **Cuando** consulto las opciones de entrada y salida.
- **Entonces** el producto queda fuera de ambas opciones.
- **Cuando** compruebo la regla de registro con una solicitud de entrada y otra de salida de una unidad para ese producto.
- **Entonces** se rechazan ambas solicitudes y se conservan el stock en cero y los dos movimientos del historial.

## 10. Matriz de trazabilidad

| Requisito funcional | Escenarios BDD |
| --- | --- |
| RF-01 | BDD-01, BDD-02, BDD-15, BDD-16, BDD-17 |
| RF-02 | BDD-02, BDD-03, BDD-14, BDD-17 |
| RF-03 | BDD-04, BDD-05, BDD-18, BDD-19 |
| RF-04 | BDD-06, BDD-15, BDD-18 |
| RF-05 | BDD-07, BDD-18 |
| RF-06 | BDD-08, BDD-18 |
| RF-07 | BDD-09, BDD-11, BDD-15, BDD-16, BDD-19 |
| RF-08 | BDD-10, BDD-11, BDD-15, BDD-19 |
| RF-09 | BDD-04, BDD-12, BDD-15 |
| RF-10 | BDD-13, BDD-15, BDD-18 |
| RF-11 | BDD-14, BDD-15, BDD-16, BDD-18 |
