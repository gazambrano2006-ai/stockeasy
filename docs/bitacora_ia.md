# Bitácora de uso de IA de StockEasy

## 1. Objetivo de la bitácora

Documentar cómo usamos la inteligencia artificial durante el desarrollo de StockEasy. En cada intervención registraremos qué pedimos, qué resultado obtuvimos, qué decisiones tomamos y qué comprobamos.

## 2. Herramientas utilizadas

- **ChatGPT** para comparar ideas, definir el alcance, planificar el desarrollo, preparar el flujo de GitHub Actions y revisar resultados.
- **Codex en VS Code** para elaborar documentos, implementar el registro de productos y escribir pruebas unitarias.
- **Claude Code (modelo Claude Opus 5.5) en la terminal de macOS**, usado por José Cobo para revisar los PR #1 a #5. También implementó la persistencia, las tres pantallas, las pruebas E2E de la investigación, la documentación de cierre y los materiales de la defensa. Trabajó con las reglas de [`AGENTS.md`](../AGENTS.md), que se cargan desde `CLAUDE.md`. Cada instalación fuera del proyecto y cada publicación en GitHub, como las reseñas de los PR, se aprobó antes de ejecutarse.

## 3. Registro de intervenciones

### 5 de diciembre de 2026 — Definición del proyecto y elaboración de la propuesta

- **Responsable** — Gabriel Zambrano.
- **Objetivo** — Definir StockEasy como una aplicación Android para gestionar el inventario de pequeños negocios y delimitar su primera versión.
- **Resumen del prompt** — Se pidió redactar una propuesta breve en español con el nombre del proyecto y sus integrantes, el problema, los usuarios, el objetivo, el alcance del MVP, las tecnologías y las exclusiones. El encargo se limitó a la documentación.
- **Resultado generado** — Se creó `docs/propuesta.md` con los siete apartados solicitados y la justificación de Flutter, Dart, SQLite y MVVM.
- **Decisiones sobre el MVP** — Incluir el registro, la edición y el archivado de productos, la búsqueda y el filtro por categoría, las entradas y salidas con historial, las alertas de stock bajo y el cálculo del valor total del inventario. Los datos se guardarán en el dispositivo para usarlos sin conexión y las salidas que dejarían existencias negativas se bloquearán. Quedaron fuera la autenticación, los pagos, la facturación, la sincronización en la nube y los servicios externos.
- **Verificaciones realizadas** — Se confirmó la rama `docs/propuesta`, se comprobó que el documento incluye los siete apartados y se verificó que su contenido coincide con el archivo añadido en `f8a2829`.
- **Verificaciones pendientes** — Una vez implementado el MVP, probar sus funciones, incluida la prevención de existencias negativas y el almacenamiento local sin conexión.
- **Referencia en Git** — `f8a2829` · `docs: definir propuesta y alcance del MVP de StockEasy`.

### 6 de diciembre de 2026 — Cambio de plataforma a Flutter Web

- **Decisión y motivo** — El equipo eligió Flutter Web con Google Chrome como navegador principal. El emulador Android presenta problemas en el equipo de trabajo y el profesor permite aplicaciones web.
- **Resumen del encargo** — Se pidió adaptar la propuesta, la especificación, la arquitectura, las instrucciones del agente y esta bitácora, conservando el alcance funcional del MVP.
- **Consecuencias técnicas** — SQLite se ejecutará en WebAssembly mediante Drift. Los datos quedarán en el almacenamiento local del navegador asociado al perfil y al origen web. Se mantienen MVVM, ChangeNotifier, las tres pantallas, las dos tablas, las transacciones y el cálculo en centavos. El servidor estático local entregará los archivos de la aplicación, el módulo SQLite y el worker de Drift. No habrá backend ni servicios externos de datos.
- **Verificaciones realizadas** — Se confirmó la rama `docs/flutter-web` y se consultaron las guías oficiales sobre compilación y recursos web de Flutter y sobre almacenamiento y requisitos de Drift. [Flutter Web](https://docs.flutter.dev/deployment/web) · [Drift en la web](https://drift.simonbinder.eu/platforms/web/)
- **Verificaciones pendientes** — Tras implementar el MVP, comprobar en Chrome que la base usa almacenamiento persistente y conserva los datos al cerrar y reabrir el mismo perfil y origen. Verificar por separado que la aplicación puede arrancar y operar sin internet con todos los archivos servidos localmente. Comprobar con datos ficticios el efecto de borrar los datos del sitio.

### 6 de diciembre de 2026 — Flutter Web y GitHub Actions

- **Responsable** — Gabriel Zambrano.
- **Encargo** — Con ayuda de ChatGPT, configurar un flujo que analice el código, ejecute las pruebas con cobertura y compile la aplicación web en cada pull request.
- **Decisión** — Usar Flutter 3.47.2, la misma versión instalada en el equipo de desarrollo, y exigir que la verificación `Flutter Web` pase antes de integrar cambios en `main`.
- **Comprobación manual** — Gabriel abrió la aplicación de ejemplo en Chrome en `http://localhost:7357` y ejecutó el análisis, la prueba inicial y la compilación web desde PowerShell. En esa etapa la pantalla todavía mostraba el contador de Flutter.
- **Resultado en GitHub** — La [ejecución del PR #1](https://github.com/gazambrano2006-ai/stockeasy/actions/runs/47680825922) terminó correctamente y generó los archivos de cobertura y la compilación web. El [PR #1](https://github.com/gazambrano2006-ai/stockeasy/pull/1) incluye el [flujo de integración continua](../.github/workflows/ci.yml).

### 6 de diciembre de 2026 — Registro de productos con TDD

- **Responsable** — Gabriel Zambrano.
- **Encargo** — Implementar con Codex el registro de productos según RN-01, RN-02, RN-05 y RN-06. Escribir primero las pruebas y limitar el cambio al modelo y sus pruebas unitarias.
- **Decisiones** — Cada producto empieza activo y con cero unidades. Se recortan el nombre y la categoría, se rechazan campos vacíos y se exige un mínimo entero no negativo. El costo admite coma o punto decimal. Por ejemplo, `4,5` se guarda como 450 centavos y `0,101` se rechaza sin redondear.
- **Proceso reportado por Codex** — Al dejar solo la firma de registro, las siete pruebas del modelo fallaron con `UnimplementedError`. Tras implementar el registro, las siete pasaron. Después de centralizar la conversión a enteros seguros, el análisis quedó limpio y pasaron las ocho pruebas locales, incluida la de la plantilla.
- **Evidencia** — El [PR #2](https://github.com/gazambrano2006-ai/stockeasy/pull/2) contiene solo el [modelo](../lib/models/producto.dart) y las [pruebas](../test/models/producto_test.dart). En la [ejecución de GitHub Actions](https://github.com/gazambrano2006-ai/stockeasy/actions/runs/47683206534) pasaron el análisis, las pruebas y la compilación. Se generaron `cobertura` y `stockeasy-web`.
- **Pendiente** — La ejecución adicional de las pruebas del modelo en Chrome se detuvo sin resultado. Queda por comprobar el registro desde la interfaz cuando esté implementada.

### 6 de diciembre de 2026 — Uso del servidor MCP de Dart

- **Objetivo** — Revisar el modelo de registro de productos con una herramienta MCP que se pueda ejecutar desde la terminal.
- **Aporte de ChatGPT** — Preparó un cliente en Dart y lo ejecutó en una copia de StockEasy en Linux. El cliente habilita solo `analyze_files` y solicita el análisis de `lib/models/producto.dart` sin aplicar cambios.
- **Verificación** — El modelo del commit `2e4b0f1` devolvió `No errors`. En otra copia, asignar el texto `'cero'` al entero `stockActual` produjo `invalid_assignment`. Fue una prueba intencional del analizador. El modelo original se mantuvo intacto.
- **Evidencia** — [Procedimiento y alcance](mcp.md) y [salida del servidor](../evidencias/mcp_dart.txt). Gabriel repitió la comprobación en Windows con el servidor MCP 1.2.2. La herramienta analyze_files devolvió No errors para lib/models/producto.dart.

### 6 de diciembre de 2026 — Hooks de seguridad de Git

- **Objetivo** — Probar la opción de hooks del bloque avanzado sin publicar datos ni enviar cambios a la rama principal.
- **Aporte de ChatGPT** — Preparó un control para los archivos de entorno y otro para los envíos a `main`, junto con una prueba reproducible y un paso de CI.
- **Decisión** — Comprobar el destino de cada envío. La rama local puede tener un nombre diferente de la rama remota.
- **Verificación** — En Linux, ChatGPT probó los controles con dos repositorios temporales y datos ficticios. Los siete casos pasaron. La [guía](hooks.md) explica cómo repetirlos y la [evidencia](../evidencias/hooks_git.txt) muestra los resultados.

### 7 de diciembre de 2026 — Revisión de seguridad

- **Encargo** — Preparar el modelo de amenazas y revisar los controles de la rama de hooks.
- **Trabajo de ChatGPT** — Revisó el historial hasta `02f3123`, las validaciones de registro, los permisos de MCP y CI y los 24 paquetes de pub.dev. Comparó sus hashes publicados con los de `pubspec.lock` y consultó los avisos de seguridad.
- **Resultado** — Los hashes coincidieron y las consultas no devolvieron avisos. Gabriel verificó los siete casos de los hooks en Windows y guardó una captura de CI. La revisión de credenciales se limitó a patrones conocidos en archivos de texto.
- **Pendiente** — Probar las transacciones, la persistencia y el aislamiento en Chrome al implementar el inventario. Ver el [modelo de amenazas](seguridad.md) y el [detalle de dependencias](../evidencias/revision_dependencias.md).

### 7 de diciembre de 2026 — Revisión de los PR #1 a #5

- **Responsable** — José Cobo, con Claude Code.
- **Encargo** — Leer toda la documentación y el PDF del proyecto final y revisar los PR pendientes de Gabriel antes de continuar.
- **Verificaciones** — En macOS (Flutter 3.47.5): `flutter analyze` sin problemas, 8 de 8 pruebas, 7 de 7 casos de `tool/probar_hooks.sh` y `dart tool/verificar_mcp.dart` con respuesta `No errors`.
- **Resultado** — Se publicó una reseña de aprobación en cada PR, con observaciones. La principal: `main` no tenía protección (la API respondió 404) y la cuenta de José solo tenía permiso de lectura. Gabriel lo agregó como colaborador.

### 7 de diciembre de 2026 — Persistencia con Drift y SQLite WebAssembly (PR #6)

- **Responsable** — José Cobo, con Claude Code.
- **Encargo** — Implementar con TDD los modelos, el esquema, el repositorio y la conexión web según `docs/arquitectura.md`.
- **Decisiones** — Escribir el esquema en SQL con `CHECK` y no usar generación de código. Descartar `drift_flutter` porque agrega unos 20 paquetes que solo sirven en móvil. Calcular el total con `BigInt`. Descargar `sqlite3.wasm` y `drift_worker.js` del release oficial y comparar su SHA-256.
- **Proceso TDD** — Cada ciclo tiene un commit `test: … (rojo)` y otro `feat: … (verde)`, con la salida guardada en [`evidencias/tdd/`](../evidencias/tdd). En los modelos fallaron 15 pruebas nuevas y luego pasaron 22. En el repositorio fallaron las 20 y luego pasaron las 20 sobre SQLite nativo.
- **Verificación** — 43 de 43 pruebas y CI en verde. En Chrome, Drift abrió la base con IndexedDB (`sharedIndexedDb`) y no hubo solicitudes externas.

### 7 de diciembre de 2026 — Pantallas de Inventario, formulario y movimientos (PR #7, #8 y #9)

- **Responsable** — José Cobo, con Claude Code.
- **Encargo** — Un ViewModel por pantalla con `ChangeNotifier`, vistas con `ListenableBuilder` y pruebas de ViewModel y de widgets antes de cada implementación.
- **Decisiones** — Validar los cuatro campos del formulario a la vez con `Producto.validar`. Dar a cada botón una etiqueta semántica con contexto, como «Registrar entrada de Cuaderno», manteniendo el texto visible corto. Las vistas no reciben el repositorio: los ViewModels se crean desde `InventarioViewModel`.
- **Verificación** — 99 pruebas, incluido BDD-15 con vistas, ViewModels y SQLite real con reapertura. Recorrido manual de BDD-15 en Chrome con la compilación release.

### 7 de diciembre de 2026 — Investigación: pruebas E2E con Playwright (PR #10)

- **Responsable** — José Cobo, con Claude Code.
- **Encargo** — Investigar una técnica no vista en clase y aplicarla de verdad. Se eligieron pruebas E2E en Chrome sobre el árbol semántico de Flutter Web, para automatizar RNF-01, 02, 04 y 05.
- **Resultado** — 12 pruebas E2E, un job nuevo en CI, 22 capturas y el video de respaldo generados por las propias pruebas. Tres mutaciones confirmaron que las pruebas fallan cuando deben. Se encontraron dos problemas reales: la compilación de CI dependía del CDN y unas capas semánticas vacías bloqueaban clics. Detalle en [investigacion.md](investigacion.md).
- **Control humano** — Instalar Playwright en el proyecto requirió aprobación. La descarga del ffmpeg propio de Playwright en `~/Library/Caches` no estaba autorizada, así que se grabó con el protocolo de Chrome y el ffmpeg del sistema.

### 7 de diciembre de 2026 — Documentación de cierre y defensa (PR #11 y #12)

- **Responsable** — José Cobo, con Claude Code.
- **Encargo** — README, `docs/api.md`, retrospectiva, actualización de la arquitectura y la seguridad, trazabilidad de los 19 escenarios, cobertura, evidencias de CI y materiales de la defensa.
- **Verificaciones** — 101 pruebas con 97,5 % de cobertura de líneas en los archivos que cargan las pruebas. Los 43 paquetes de pub.dev coinciden con su hash y no tienen avisos. Se comprobó cada enlace a fuentes externas.

## 4. Errores detectados y correcciones

### Caso 1 — Búsqueda y filtro en BDD-18

- **Problema encontrado** — El borrador de la IA pedía buscar «cuad» y luego filtrar por Papelería. Esperaba que el filtro mostrara Lápiz, pero omitía el paso para limpiar el texto de búsqueda.
- **Cómo se detectó** — Al seguir los pasos del escenario, la búsqueda seguía activa. Lápiz pertenece a Papelería, pero su nombre no contiene «cuad».
- **Corrección aplicada** — Se añadió «limpio la búsqueda» antes de filtrar por categoría.
- **Evidencia de verificación** — La [especificación corregida](../spec/spec.md) recoge ese paso en BDD-18. La revisión fue documental. Falta ejecutarlo en la interfaz.
- **Aprendizaje** — Al probar filtros consecutivos, hay que indicar qué criterios permanecen activos en cada paso.

### Caso 2 — Git rechazó el nombre de un evento de prueba

- **Problema encontrado** — ChatGPT intentó ejecutar la prueba con `git hook run probar-hooks` como si se tratara de un evento estándar de Git.
- **Cómo se detectó** — Git 2.56.1 respondió `unknown hook event` en un repositorio temporal. La prueba ni siquiera llegó a ejecutarse.
- **Corrección aplicada** — Se dejó la prueba en un script independiente que se inicia con un alias temporal desde PowerShell. El script genera commits y envíos locales para que Git active sus eventos reales `pre-commit` y `pre-push`.
- **Evidencia de verificación** — El [registro de ejecución](../evidencias/hooks_git.txt) incluye el mensaje original y los siete casos que pasaron tras la corrección en Linux.
- **Aprendizaje** — Un comando que falla por un evento desconocido no demuestra que el hook haya bloqueado la acción. Por eso se comprueba el mensaje y el estado del repositorio.

### Caso 3 — El parche inicial cambió los saltos de línea de los scripts

- **Problema encontrado** — ChatGPT aplicó el parche con `git apply --index` en una copia de prueba con `core.autocrlf=true`. Los scripts quedaron con terminaciones CRLF y el intérprete se detuvo antes de la primera prueba.
- **Cómo se detectó** — Tras el error `Illegal option`, el comando `git ls-files --eol` mostró `w/crlf` en los tres scripts. La prueba se hizo en Linux simulando la conversión de Git que puede presentarse en Windows.
- **Corrección aplicada** — Se probó el parche en otra copia limpia con `git -c core.autocrlf=input apply --index`. Esta opción se limita a ese comando. El repositorio conserva la regla `eol=lf` para futuras descargas.
- **Evidencia de verificación** — Los tres archivos pasaron a `w/lf` y se superaron las siete pruebas. El [registro](../evidencias/hooks_git.txt) muestra la comparación.
- **Aprendizaje** — Además de verificar el código original, hay que probar cómo queda al instalarlo en otra copia del proyecto.

### Caso 4 — La afinidad de tipos de SQLite

- **Problema encontrado** — Claude escribió una prueba que esperaba que SQLite rechazara el texto `'5'` en `costo_centavos` gracias a `CHECK (typeof(costo_centavos) = 'integer')`.
- **Cómo se detectó** — En la fase roja, esa prueba falló por un motivo distinto al esperado: SQLite aceptó la fila.
- **Corrección aplicada** — Con afinidad `INTEGER`, SQLite convierte `'5'` en el entero 5 **antes** de evaluar el `CHECK`, así que el dato queda bien tipado. La prueba se cambió a `'cinco'` y `1.5`, que sí se rechazan.
- **Evidencia de verificación** — [`evidencias/tdd/03_repositorio_rojo.txt`](../evidencias/tdd/03_repositorio_rojo.txt) y la prueba «SQLite rechaza filas inválidas aunque se salte el modelo».
- **Aprendizaje** — Una prueba que falla también puede tener mal la expectativa. Hay que leer el motivo del fallo antes de cambiar el código.

### Caso 5 — Un refactor cambió el texto de un error

- **Problema encontrado** — Al unificar la lectura de textos del modelo, Claude armó el mensaje como `'$campo es obligatorio.'`, que produce «La categoría es obligatorio.».
- **Cómo se detectó** — La prueba de widgets del formulario buscaba «La categoría es obligatoria.» y falló.
- **Corrección aplicada** — Se restauró el mensaje original de Gabriel con dos funciones, `_leerNombre` y `_leerCategoria`.
- **Evidencia de verificación** — Commit del PR #8 y prueba «BDD-02 y BDD-17: los errores aparecen bajo cada campo».
- **Aprendizaje** — Las pruebas que comparan textos visibles protegen detalles que un refactor puede romper sin que lo note el analizador.

### Caso 6 — Aserciones que siempre pasaban

- **Problema encontrado** — En las pruebas de movimientos, Claude escribió `find.byType(DataRow)` y `find.widgetWithText(DataCell, …)` con `findsNothing`.
- **Cómo se detectó** — Al revisar el diff antes del commit: `DataRow` y `DataCell` no son widgets, así que esas búsquedas nunca encuentran nada y la aserción siempre pasa.
- **Corrección aplicada** — Se eliminaron y se comprobó la tabla con `find.descendant(of: find.byType(DataTable), …)`.
- **Aprendizaje** — Una prueba en verde no prueba nada si su aserción no puede fallar. Las mutaciones de la investigación aplican la misma idea.

### Caso 7 — `fill()` y `getByText` en Flutter Web

- **Problema encontrado** — La primera prueba E2E de Claude usó `fill()` para escribir y `getByText` para leer.
- **Cómo se detectó** — La captura del formulario mostró dos de cuatro campos vacíos, y la espera de «Stock: 0» agotó el tiempo aunque el texto estaba en pantalla.
- **Corrección aplicada** — Hacer clic y escribir con el teclado, y combinar `getByText` con `getByLabel`, porque Flutter agrupa los textos de una tarjeta en un `aria-label`.
- **Evidencia de verificación** — [`e2e/tests/stockeasy.mjs`](../e2e/tests/stockeasy.mjs) y la sección 4.4 de la [investigación](investigacion.md).
- **Segundo fallo, detectado por CI** — En GitHub Actions, la aserción de que «Stock bajo» había desaparecido falló, aunque en macOS pasaba. `getByLabel` compara por fragmento y sin distinguir mayúsculas, así que también coincidía con «Alertas de **stock bajo**». Ahora se comprueba el nombre accesible de la tarjeta de Cuaderno.

### Caso 8 — Hipótesis equivocada ante un clic bloqueado

- **Problema encontrado** — Playwright no podía pulsar «Registrar salida de Cuaderno» tras volver de Movimientos. La primera hipótesis de Claude fue que Playwright era demasiado estricto, y probó un clic forzado.
- **Cómo se detectó** — El clic forzado tampoco funcionó. Con `elementFromPoint` se vio que nodos semánticos vacíos de `ListView` cubrían la tarjeta.
- **Corrección aplicada** — `addSemanticIndexes: false` en los `ListView` y una prueba de regresión que cuenta esas capas. Una mutación confirmó que la prueba falla sin la corrección.
- **Evidencia de verificación** — [`evidencias/e2e/mutacion_3_capas_semanticas.txt`](../evidencias/e2e/mutacion_3_capas_semanticas.txt).
- **Aprendizaje** — Forzar la prueba habría ocultado un error real para quien usa lector de pantalla.

### Caso 9 — Código sin sentido en el resumen del inventario

- **Problema encontrado** — En la primera versión de la tarjeta «Productos activos», Claude escribió una expresión redundante y confusa en lugar de leer la cantidad de productos.
- **Cómo se detectó** — Al revisar el archivo antes de ejecutar el análisis.
- **Corrección aplicada** — Se agregó `totalActivos` al ViewModel y la vista lo muestra directamente.
- **Aprendizaje** — Se revisa todo el código generado, no solo el que falla en las pruebas.
