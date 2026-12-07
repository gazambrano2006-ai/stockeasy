# StockEasy

Inventario para pequeños negocios que funciona en Google Chrome **sin internet y sin servidor de datos**. Permite registrar productos, entradas y salidas, consultar el historial, recibir alertas de stock bajo y conocer el valor total del inventario. Los datos se guardan en SQLite dentro del navegador.

Proyecto final de **Programación Asistida de Aplicaciones** (USFQ, 2026) · Gabriel Zambrano y José Cobo.

![Inventario con alerta de stock bajo y valor total](evidencias/capturas/08_alerta_stock_bajo_y_total.png)

## Funcionalidades

| Requisito | Qué hace |
| --- | --- |
| RF-01, RF-02 | Registrar y editar productos: nombre, categoría, costo en USD con hasta dos decimales y stock mínimo. El producto empieza con 0 unidades. |
| RF-03 | Archivar un producto con stock cero. Sale del inventario activo y conserva su historial. |
| RF-04 a RF-06 | Consultar existencias, buscar por parte del nombre sin distinguir mayúsculas y filtrar por categoría. |
| RF-07, RF-08 | Registrar entradas y salidas. Una salida nunca deja stock negativo («Stock insuficiente…»). |
| RF-09 | Historial con producto, fecha y hora, tipo y cantidad, incluidos los productos archivados. |
| RF-10 | Alerta de stock bajo cuando las existencias son menores o iguales al mínimo. |
| RF-11 | Valor total del inventario calculado en centavos enteros y mostrado en USD con dos decimales. |

La especificación completa, con 19 escenarios BDD, está en [spec/spec.md](spec/spec.md).

| Registro | Movimientos e historial | Validaciones |
| --- | --- | --- |
| ![Formulario](evidencias/capturas/02_registro_producto.png) | ![Movimientos](evidencias/capturas/07_salida_rechazada_stock_insuficiente.png) | ![Errores](evidencias/capturas/21_validaciones_formulario.png) |

## Tecnologías

Flutter Web 3.47 y Dart 3.13 · Drift 2.35 con SQLite en WebAssembly (IndexedDB u OPFS del navegador) · MVVM con `ChangeNotifier` · `flutter_test` para pruebas unitarias, de widgets y de integración · Playwright para pruebas de extremo a extremo en Chrome · GitHub Actions.

```mermaid
flowchart LR
    V[Views] -->|acciones| VM[ViewModels<br/>ChangeNotifier]
    VM -->|estado| V
    VM --> R[InventarioRepository]
    R --> S[StockEasyDatabase<br/>Drift]
    S --> W[(SQLite WASM<br/>en Chrome)]
```

Detalle en [docs/arquitectura.md](docs/arquitectura.md) y contrato de datos en [docs/api.md](docs/api.md).

## Instalación

Requisitos: [Flutter](https://docs.flutter.dev/get-started/install) 3.47 o superior con Dart 3.13, Google Chrome y Git. Para las pruebas E2E también se necesita Node.js 20 o superior.

```sh
git clone https://github.com/gazambrano2006-ai/stockeasy.git
cd stockeasy
flutter pub get
sh tool/probar_hooks.sh --activar      # opcional: hooks de seguridad de Git
```

## Ejecución

**Desarrollo** (recarga en caliente):

```sh
flutter run -d chrome
```

**Compilación definitiva y uso sin internet:**

```sh
flutter build web --release --no-web-resources-cdn
cd build/web && python3 -m http.server 7357 --bind 127.0.0.1
```

Abrir `http://127.0.0.1:7357` en Chrome. `--no-web-resources-cdn` incluye el motor de Flutter y las fuentes en `build/web`, así que la aplicación se carga y opera sin internet mientras el servidor local esté encendido. Los datos se conservan al cerrar Chrome si se vuelve a abrir el **mismo perfil y la misma dirección**, incluido el puerto. El pie del inventario indica dónde guardó Drift la base. La compilación de cada PR también se publica como artefacto `stockeasy-web` en GitHub Actions.

## Pruebas

```sh
flutter analyze
flutter test                                   # 101 pruebas: unitarias, widgets e integración
flutter test --coverage && dart tool/resumen_cobertura.dart

flutter build web --release --no-web-resources-cdn
cd e2e && npm ci --ignore-scripts
E2E_CANAL=chrome npx playwright test           # 12 pruebas E2E en Chrome
```

| Nivel | Dónde | Qué cubre |
| --- | --- | --- |
| Unitarias | `test/models`, `test/utils`, `test/viewmodels` | Validaciones, formato USD y estado de cada pantalla. |
| Widgets | `test/views` | Las tres pantallas con un repositorio en memoria. |
| Integración | `test/integration` | Repositorio con SQLite real: transacciones, restricciones, inyección SQL y reapertura. BDD-15 completo a través de la interfaz. |
| E2E | `e2e/tests` | La compilación release en Chrome: flujos BDD, sin internet, cierre y reapertura de Chrome, aislamiento por origen y teclado. |

- **Cobertura:** 97,5 % de las líneas de los archivos que cargan las pruebas ([reporte](evidencias/cobertura.md)).
- **Trazabilidad:** cada escenario BDD con sus pruebas en [evidencias/trazabilidad_bdd.md](evidencias/trazabilidad_bdd.md).
- **CI:** en cada PR, el [flujo](.github/workflows/ci.yml) prueba los hooks, analiza, ejecuta las pruebas con cobertura, compila la versión web sin CDN y ejecuta la suite E2E en Chromium.

## Documentación

| Documento | Contenido |
| --- | --- |
| [docs/propuesta.md](docs/propuesta.md) | Problema, usuarios y alcance del MVP. |
| [spec/spec.md](spec/spec.md) | Requisitos, reglas de negocio, criterios de aceptación y escenarios BDD. |
| [docs/arquitectura.md](docs/arquitectura.md) | Capas, diagrama, base de datos y decisiones de implementación. |
| [docs/api.md](docs/api.md) | Contrato del repositorio y esquema SQLite. No hay API REST. |
| [docs/seguridad.md](docs/seguridad.md) | Modelo de amenazas, secretos, dependencias y validación de entradas. |
| [docs/mcp.md](docs/mcp.md) | Uso del servidor MCP de Dart. |
| [docs/hooks.md](docs/hooks.md) | Bloque avanzado: hooks de seguridad de Git. |
| [docs/investigacion.md](docs/investigacion.md) | Investigación: pruebas E2E con Playwright sobre la semántica de Flutter Web. |
| [docs/bitacora_ia.md](docs/bitacora_ia.md) | Uso de ChatGPT, Codex y Claude Code, con 9 casos de errores del agente. |
| [docs/retrospectiva.md](docs/retrospectiva.md) | Lecciones aprendidas y límites conocidos. |
| [AGENTS.md](AGENTS.md) y [CLAUDE.md](CLAUDE.md) | Instrucciones persistentes para los agentes. |
| [evidencias/](evidencias/README.md) | Capturas, salidas de pruebas, CI, cobertura y video de la demo. |
| [docs/defensa/](docs/defensa) | Presentación, guion y preguntas para la defensa. |

## Equipo

| Integrante | Aportes principales |
| --- | --- |
| Gabriel Zambrano ([@gazambrano2006-ai](https://github.com/gazambrano2006-ai)) | Propuesta, especificación y escenarios BDD, arquitectura, `AGENTS.md`, CI, modelo `Producto` con TDD, MCP, hooks de seguridad y primera revisión de seguridad. |
| José Cobo ([@MarinoCobo](https://github.com/MarinoCobo)) | Revisión de los PR iniciales, persistencia con Drift, las tres pantallas y sus ViewModels, pruebas de integración y E2E, investigación, documentación de cierre y materiales de la defensa. |

## Licencia y créditos

Código bajo licencia [MIT](LICENSE). Componentes de terceros:

- [Flutter](https://github.com/flutter/flutter) y Dart (BSD-3-Clause). Incluyen la fuente Roboto y los íconos de Material (Apache-2.0), que se empaquetan en la compilación.
- [Drift](https://github.com/simolus3/drift) (MIT): `sqlite3.wasm` y `drift_worker.js` en `web/` provienen del release `drift-2.35.4`.
- [sqlite3.dart](https://github.com/simolus3/sqlite3.dart) (MIT) y [SQLite](https://sqlite.org/copyright.html) (dominio público).
- [package:web](https://github.com/dart-lang/web) (BSD-3-Clause) y [Playwright](https://github.com/microsoft/playwright) (Apache-2.0, solo para pruebas).

Todos los datos de las pruebas, las capturas y el video son ficticios.
