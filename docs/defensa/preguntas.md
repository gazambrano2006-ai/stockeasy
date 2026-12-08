# Posibles preguntas del profesor

Respuestas cortas para estudiar. Cada una indica dónde está la evidencia. Las dos personas deben poder responder todas.

## Proceso y ciclo de vida

**¿Cómo demuestran que la especificación se escribió antes del código?**
Por el historial de Git: `spec/spec.md` llega en los commits `62e4b65` y `d98ae6a`, antes del primer código (`4be4f76`). Además, los nombres de las pruebas citan los escenarios BDD y la matriz `evidencias/trazabilidad_bdd.md` se genera a partir de ellos.

**¿Cómo aplicaron TDD? ¿No escribió el agente pruebas y código a la vez?**
Cada ciclo tiene dos commits. Primero las pruebas, con firmas que lanzan `UnimplementedError`, y su ejecución en rojo guardada en `evidencias/tdd/`. Después la implementación en verde. En la fase roja del repositorio una prueba falló por una razón distinta a la esperada: era la prueba la que estaba mal (caso 4 de la bitácora).

**¿Por qué los PR están apilados?**
José no tenía permiso de escritura cuando empezó, así que los PR #1 a #5 de Gabriel quedaron encadenados sin integrar, y los siguientes se apilaron sobre ellos. Se integran en orden. En la retrospectiva lo anotamos como algo a evitar.

**¿Qué es AGENTS.md y para qué sirve CLAUDE.md?**
`AGENTS.md` son las instrucciones persistentes para cualquier agente: capas, reglas de negocio, TDD, comandos de verificación, Git y seguridad. Claude Code lee `CLAUDE.md`, que solo importa `AGENTS.md`, para no duplicar reglas.

## Arquitectura

**¿Dónde está el MVVM?**
`views/` (widgets que solo muestran y delegan), `viewmodels/` (`ChangeNotifier` con el estado y las acciones), `models/` (datos y validación, sin Flutter ni SQL) y, debajo, `repositories/` y `services/`. Las vistas escuchan con `ListenableBuilder`.

**¿Por qué no usaron provider o Riverpod?**
`ChangeNotifier` ya es un `Listenable` y `ListenableBuilder` viene en el SDK. Una librería de inyección no aportaba nada en tres pantallas y era una dependencia más que revisar.

**¿Cómo se aplica la inversión de dependencias?**
Los ViewModels reciben el contrato `InventarioRepository`. La app usa `SqliteInventarioRepository` y las pruebas usan `RepositorioEnMemoria`, con las mismas reglas. Las vistas nunca reciben el repositorio: los ViewModels de las otras pantallas se crean con `InventarioViewModel.crearFormulario` y `crearMovimientos`.

**¿Dónde se valida y por qué en tantos lugares?**
En el modelo (`Producto.validar`, `Movimiento.leerCantidad`), en el ViewModel (no llama al repositorio si hay errores), en el repositorio (reglas que dependen del estado guardado, como stock suficiente o producto archivado) y en SQLite (`CHECK`). Es defensa en profundidad: si un error en Dart deja pasar un dato, la base lo rechaza. Una prueba inserta filas inválidas directamente para comprobarlo.

**¿Por qué el total usa BigInt?**
En Flutter Web los `int` son números de JavaScript y solo son exactos hasta 2⁵³ − 1. El costo por las existencias, sumado entre productos, puede superarlo. Por eso las cantidades y los costos se limitan a 2⁵³ − 1 y el total se calcula con `BigInt`.

## Persistencia

**¿Dónde se guardan los datos?**
En SQLite compilado a WebAssembly, dentro de un worker de Drift. El archivo vive en el almacenamiento del origen: Drift eligió IndexedDB (`sharedIndexedDb`), como muestra el pie del inventario. OPFS requiere cabeceras COOP/COEP que el servidor simple no envía.

**¿Qué pasa si se borran los datos del sitio, se cambia de puerto o se usa incógnito?**
Se pierde o no se ve el inventario. El almacenamiento depende del perfil y del origen (esquema, host y puerto). La prueba E2E RNF-02 borra los datos del sitio y comprueba que la app arranca vacía. RNF-05 comprueba que el puerto 7358 no ve los datos del 7357.

**¿Cómo evitan que el stock quede negativo o que dos salidas consuman lo mismo?**
Con una transacción: se lee el stock, se rechaza si no alcanza, se hace `UPDATE … WHERE stock_actual = <valor leído>` y se exige que cambie exactamente una fila antes de insertar el movimiento. Cualquier fallo revierte todo. Además, `CHECK (stock_actual >= 0)`.

**¿Cómo probaron que la transacción se revierte?**
Con un trigger `BEFORE INSERT ON movimientos` que lanza `RAISE(ABORT)`. Después del intento, el stock sigue igual y el historial no cambia.

**¿Por qué el esquema en SQL y no tablas generadas con drift_dev?**
Las reglas `CHECK` con `typeof` y `archivado = 0 OR stock_actual = 0` quedan legibles en un solo lugar. No hay miles de líneas generadas que explicar ni `build_runner` en CI. Las consultas siguen siendo parametrizadas con `Variable`.

**¿Funciona sin internet de verdad?**
Sí, si el servidor local está encendido. Se compila con `--no-web-resources-cdn`: el motor, las fuentes, `sqlite3.wasm` y el worker salen de `127.0.0.1`. La prueba E2E bloquea cualquier otra dirección y exige cero solicitudes externas. Abrir la app **sin** el servidor necesitaría un *service worker*, que no está en el MVP.

## Pruebas y CI

**¿Qué tipos de pruebas tienen?**
56 unitarias (modelos, formato y ViewModels), 23 de widgets (las tres vistas), 22 de integración con SQLite real (repositorio y BDD-15 completo por la interfaz) y 12 E2E en Chrome sobre la compilación release.

**¿Qué no cubre el 97,5 %?**
Ramas de error genéricas, el diseño para pantallas angostas y un `toString`. `main.dart` y la conexión web no entran en el `lcov` porque solo existen en el navegador. Esas partes las ejercitan las pruebas E2E (`evidencias/cobertura.md`).

**¿Cómo saben que las pruebas sirven?**
Con mutaciones: compilar con CDN, hacer la búsqueda sensible a mayúsculas y quitar la corrección de semántica. Las tres hicieron fallar la prueba esperada (`evidencias/e2e/mutacion_*.txt`).

**¿Qué hace el pipeline?**
En cada PR: prueba los hooks, `flutter analyze`, `flutter test --coverage` con el resumen en la página de la ejecución, `flutter build web --no-web-resources-cdn` y, en un segundo job, las pruebas E2E en Chromium. Produce los artefactos `stockeasy-web`, `cobertura` y `reporte-e2e`. Pide solo `contents: read` y fija cada acción por SHA.

**¿main está protegida?**
Al revisar no lo estaba (la API respondía 404) y lo señalamos en la reseña del PR #1. Hay que exigir PR, una aprobación y los checks «Flutter Web» y «E2E en Chrome». Antes de la defensa, confirmar que ya está activa.

## MCP y bloque avanzado

**¿Cómo usaron MCP?**
Con un cliente propio, `tool/verificar_mcp.dart`, que inicia `dart mcp-server` por stdio, negocia el protocolo, declara la raíz del proyecto, verifica que solo exista `analyze_files` y analiza `producto.dart` con `applyFixes: false`. Un error intencional en una copia devolvió `invalid_assignment`.

**¿Qué bloque avanzado eligieron y cómo prueban que funciona?**
Hooks de seguridad: `pre-commit` bloquea `.env` en cualquier carpeta y `pre-push` bloquea envíos con destino `main`. `tool/probar_hooks.sh` prueba 7 casos en repositorios temporales, también en CI. Un hook local se puede saltar con `--no-verify`, por eso también hace falta proteger `main`.

## Seguridad

**¿Cómo previenen la inyección SQL?**
Todos los valores pasan como parámetros `?` con `Variable` de Drift. La búsqueda se hace en Dart sobre la lista ya cargada. Una prueba guarda `Lápiz d'oro'); DROP TABLE productos; --` y lo lee de forma literal.

**¿Cómo revisaron las dependencias?**
Comparamos el `sha256` de cada paquete de `pubspec.lock` (43 paquetes) con `archive_sha256` de pub.dev y consultamos sus avisos de seguridad: ninguno tenía. Revisamos licencias y mantenimiento de `drift`, `sqlite3` y `web`, y el SHA-256 de `sqlite3.wasm` y `drift_worker.js` contra el release oficial. Descartamos `drift_flutter` porque traía unos 20 paquetes innecesarios.

**¿Qué riesgos aceptaron?**
No hay cuentas ni cifrado (quien tenga el perfil de Chrome ve los datos) ni copia de seguridad. Están fuera del alcance del MVP y documentados con una posible mejora.

## Investigación

**¿Qué investigaron y por qué no lo vimos en clase?**
Pruebas de extremo a extremo con Playwright sobre el árbol de accesibilidad de Flutter Web. En clase vimos pruebas de `flutter_test`, que corren sin navegador. Las E2E prueban lo que solo existe en Chrome: WebAssembly, IndexedDB, sin internet, reapertura del navegador y aislamiento por origen.

**¿Cómo encuentra Playwright un botón si Flutter dibuja en un canvas?**
`SemanticsBinding.instance.ensureSemantics()` hace que Flutter publique elementos ARIA para el lector de pantalla. Playwright los busca por rol y nombre, por ejemplo `getByRole('button', { name: 'Registrar entrada de Cuaderno' })`. Si lo encuentra la prueba, lo encuentra un lector de pantalla.

**¿Qué limitaciones encontraron?**
`fill()` no funciona porque Flutter cambia el input al enfocarlo, así que se escribe con el teclado. `getByText` no lee `aria-label`, y `getByLabel` compara por fragmento sin distinguir mayúsculas, lo que hizo fallar una prueba en CI. Además, no probamos con un lector real (NVDA o VoiceOver) ni con Firefox o Safari.

**¿Qué encontraron con la investigación?**
Que la compilación de CI no funcionaba sin internet (CDN) y un error de accesibilidad: nodos semánticos vacíos de `ListView` bloqueaban los clics al volver de otra pantalla. Se corrigió con `addSemanticIndexes: false` y una prueba de regresión.

## Uso de IA

**¿Qué hizo el agente y qué verificaron ustedes?**
Los agentes escribieron borradores de documentos, código y pruebas. Nosotros verificamos cada resultado con pruebas, revisión del diff y ejecución en Chrome. La bitácora detalla cada intervención y 9 errores, por ejemplo el mensaje «La categoría es obligatorio», aserciones que nunca fallaban y la hipótesis equivocada de forzar el clic.

**¿Pueden explicar este código sin el agente?**
Ensayar en voz alta: `registrarMovimiento` en el repositorio, `InventarioViewModel.productos` (búsqueda y filtro), `Producto._leerCosto` (expresión regular y centavos) y el esquema en `sqlite_service.dart`. Ver los cambios en vivo propuestos en el [guion](guion.md).

**¿Qué diferencia hay entre vibe coding y agentic engineering en su proyecto?**
En vibe coding se acepta lo que parece funcionar. Nosotros definimos la especificación, las reglas en `AGENTS.md` y las pruebas antes de pedir código. Revisamos cada diff y exigimos evidencia: rojo y verde, CI, mutaciones. Además, el agente necesitó aprobación humana para instalar herramientas y publicar en GitHub.
