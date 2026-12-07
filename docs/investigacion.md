# Investigación: pruebas de extremo a extremo en Chrome sobre la semántica de Flutter Web

## 1. Qué investigamos y por qué

En clase vimos pruebas unitarias y de widgets con `flutter_test`. Esas pruebas corren en la máquina virtual de Dart, sin navegador. Dejan fuera justamente lo que diferencia a StockEasy de una app móvil:

- SQLite compilado a WebAssembly y el worker de Drift dentro de Chrome.
- El almacenamiento del origen (IndexedDB u OPFS), que debe sobrevivir al cierre del navegador (RNF-02).
- El arranque sin internet desde un servidor local (RNF-01).
- El aislamiento entre orígenes (RNF-05).
- El árbol de accesibilidad que Chrome expone al lector de pantalla (RNF-04).

La [especificación](../spec/spec.md) describía esas verificaciones como pasos manuales. Investigamos cómo automatizarlas con **[Playwright](https://playwright.dev/)**, una herramienta de pruebas de extremo a extremo (E2E) que no vimos en el curso.

El reto técnico es que Flutter Web **no genera HTML con botones y campos**: dibuja la interfaz en un `<canvas>`. Las herramientas E2E tradicionales buscan elementos del DOM y no encuentran nada que pulsar. La pregunta concreta fue:

> ¿Se puede probar una app de Flutter Web como lo haría una persona, por el nombre visible de cada control, sin agregar claves de prueba al código?

La respuesta fue sí. Para lograrlo usamos el **árbol semántico** que Flutter publica para los lectores de pantalla. Si la prueba encuentra «Registrar entrada de Cuaderno», un lector de pantalla también lo encuentra. Por eso una misma suite verifica la funcionalidad y la accesibilidad.

## 2. Fuentes consultadas

| Fuente | Qué tomamos de ella |
| --- | --- |
| [Flutter: accesibilidad en la web](https://docs.flutter.dev/ui/accessibility/web-accessibility) | Flutter Web crea un árbol paralelo de elementos ARIA (`flt-semantics`) cuando la semántica está activa. Por defecto se activa con un botón oculto. |
| [`SemanticsBinding.ensureSemantics`](https://api.flutter.dev/flutter/semantics/SemanticsBinding/ensureSemantics.html) | API para mantener el árbol semántico siempre activo desde `main.dart`. |
| [Playwright: localizadores](https://playwright.dev/docs/locators) y [prioridad de consultas de Testing Library](https://testing-library.com/docs/queries/about/) | Localizar por rol y nombre accesible (`getByRole`) es lo más cercano a cómo usa la app una persona. `getByText` lee el contenido de texto y `getByLabel` lee `aria-label`. |
| [WAI-ARIA 1.2](https://www.w3.org/TR/wai-aria-1.2/) | Significado de los roles `button`, `textbox`, `group`, `menuitem` y `row` que expone Flutter. |
| [Playwright: comprobaciones antes de actuar](https://playwright.dev/docs/actionability) | Antes de hacer clic, Playwright verifica que el elemento sea visible, estable y que reciba los eventos. Esto fue clave para encontrar el error de la sección 4.3. |
| [Playwright: red](https://playwright.dev/docs/network) y [emulación](https://playwright.dev/docs/emulation) | `context.route()` para bloquear solicitudes a internet y `context.setOffline()` para cortar la red. |
| [`BrowserType.launchPersistentContext`](https://playwright.dev/docs/api/class-browsertype) | Abrir Chrome con un perfil en disco, cerrarlo y volver a abrir el mismo perfil (RNF-02). |
| [Playwright: servidor web](https://playwright.dev/docs/test-webserver) | Levantar el servidor estático antes de las pruebas. |
| [Chrome DevTools Protocol: Page](https://chromedevtools.github.io/devtools-protocol/tot/Page/) y [Storage](https://chromedevtools.github.io/devtools-protocol/tot/Storage/) | `Page.startScreencast` para grabar la demo y `Storage.clearDataForOrigin` para borrar los datos del sitio. |
| [Flutter: despliegue web](https://docs.flutter.dev/deployment/web) e [inicialización](https://docs.flutter.dev/platform-integration/web/initialization) | El motor CanvasKit se descarga de un CDN salvo que se compile con `--no-web-resources-cdn`. |
| [`ListView`](https://api.flutter.dev/flutter/widgets/ListView/ListView.html), [`IndexedSemantics`](https://api.flutter.dev/flutter/widgets/IndexedSemantics-class.html) y [motor de semántica web](https://github.com/flutter/flutter/blob/master/engine/src/flutter/lib/web_ui/lib/src/engine/semantics/semantics.dart) | Por qué aparecían nodos semánticos vacíos que interceptaban clics (sección 4.3). |

Antes de instalar `@playwright/test` 1.65.2 verificamos su origen en npm (repositorio `microsoft/playwright`), su licencia (Apache-2.0) y su actividad (versión publicada el 7 de diciembre de 2026). `npm audit` reportó 0 vulnerabilidades en los 3 paquetes instalados. Se instala solo dentro de `e2e/node_modules`, fuera de la aplicación Flutter, y en la computadora de desarrollo usa el Google Chrome instalado sin descargar navegadores.

## 3. Cómo lo aplicamos

| Cambio | Archivo | Commit |
| --- | --- | --- |
| Activar el árbol semántico en Chrome. También mejora RNF-04 para quien usa lector de pantalla. | [`lib/main.dart`](../lib/main.dart) | `5dbabcb` (PR #7) |
| Etiquetas accesibles con contexto, como «Registrar entrada de Cuaderno», sin cambiar el texto visible «Entrada». | [`lib/views/inventario_view.dart`](../lib/views/inventario_view.dart) | `5dbabcb`, `41f06de` |
| Corregir las capas semánticas vacías que bloqueaban clics (sección 4.3). | tres vistas | `abf71ce` (PR #10) |
| Servidor estático sin dependencias que sirve `build/web` con `application/wasm` en dos puertos. | [`e2e/servidor.mjs`](../e2e/servidor.mjs) | `fb9bf35` |
| Acciones comunes por rol y nombre, con soluciones para las particularidades de Flutter. | [`e2e/tests/stockeasy.mjs`](../e2e/tests/stockeasy.mjs) | `fb9bf35` |
| 12 pruebas: flujos BDD, validaciones y RNF-01, 02, 04 y 05. | [`e2e/tests/`](../e2e/tests) | `fb9bf35` |
| Job «E2E en Chrome» en GitHub Actions y compilación sin CDN. | [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) | `fb9bf35` |
| Video de respaldo grabado por la misma prueba. | [`e2e/tests/demo.spec.mjs`](../e2e/tests/demo.spec.mjs), [`tool/grabar_demo.sh`](../tool/grabar_demo.sh) | PR #10 |

Cómo se automatiza cada requisito que antes era manual:

| Requisito | Técnica |
| --- | --- |
| **RNF-01 · Sin internet** | `context.route('**/*')` deja pasar solo `127.0.0.1` y aborta lo demás con `internetdisconnected`. Se registra cada URL externa y la prueba exige que la lista quede vacía. Una segunda prueba carga la app y luego activa `setOffline(true)` antes de operar. |
| **RNF-02 · Persistencia** | `launchPersistentContext` con un perfil temporal en disco: se registran datos, **se cierra Chrome**, se vuelve a abrir el mismo perfil y se comprueban las existencias, el archivado y el historial. Después, `Storage.clearDataForOrigin` borra los datos del sitio y la app arranca vacía. |
| **RNF-04 · Accesibilidad** | Todos los controles se localizan por rol y nombre. Un producto se registra solo con teclado (Tab y Enter) y la alerta de stock bajo se lee como texto. |
| **RNF-05 · Aislamiento** | La misma compilación se sirve en los puertos 7357 y 7358. El inventario creado en el primero no aparece en el segundo y no hay solicitudes a terceros. |

### Ejecutar

```sh
flutter build web --release --no-web-resources-cdn
cd e2e
npm ci --ignore-scripts
E2E_CANAL=chrome npx playwright test        # usa el Chrome instalado
CAPTURAS=1 E2E_CANAL=chrome npx playwright test   # además guarda evidencias/capturas
cd .. && sh tool/grabar_demo.sh             # video de respaldo en evidencias/video/
```

En CI se omite `E2E_CANAL` y Playwright usa su propio Chromium.

## 4. Resultados y límites

### 4.1 Qué funcionó

- **12 de 12 pruebas pasan** en Google Chrome en macOS ([salida](../evidencias/e2e/ejecucion_local.txt)) y en el Chromium del job de GitHub Actions.
- Ninguna prueba usa `Key` ni identificadores internos: todas usan lo que ve o escucha una persona.
- Las 22 capturas de [`evidencias/capturas/`](../evidencias/capturas) y el [video de respaldo](../evidencias/video/demo_stockeasy.mp4) se generan con estas mismas pruebas, así que siempre muestran el comportamiento verificado.

### 4.2 Las pruebas detectan errores reales (mutaciones)

Para comprobar que las pruebas fallan cuando deben, introdujimos tres errores a propósito, uno por vez, y luego deshicimos cada cambio.

| Mutación | Resultado | Evidencia |
| --- | --- | --- |
| Compilar con `flutter build web` por defecto, con el motor en el CDN | RNF-01 falla. La app no arranca sin internet y la prueba lista `canvaskit.wasm`, `canvaskit.js` y una fuente Roboto de `gstatic.com`. | [mutacion_1_cdn.txt](../evidencias/e2e/mutacion_1_cdn.txt) |
| Búsqueda sensible a mayúsculas en `InventarioViewModel` | BDD-07 falla: «cuad» ya no encuentra «Cuaderno». | [mutacion_2_busqueda.txt](../evidencias/e2e/mutacion_2_busqueda.txt) |
| Quitar la corrección de la sección 4.3 | RNF-04 falla: encuentra 6 capas semánticas vacías. | [mutacion_3_capas_semanticas.txt](../evidencias/e2e/mutacion_3_capas_semanticas.txt) |

La primera mutación mostró además que **el flujo de CI que teníamos generaba una compilación que no funcionaba sin internet**. El paso de compilación ahora usa `--no-web-resources-cdn`.

### 4.3 Hallazgo: un error de accesibilidad que las pruebas de widgets no veían

Al volver de «Movimientos» al inventario, Playwright no podía pulsar «Registrar salida de Cuaderno» y reportaba que otro `<flt-semantics>` interceptaba los eventos. Un clic forzado en las coordenadas del botón tampoco funcionaba, porque la capa realmente recibía el evento.

- **Diagnóstico.** Con `document.elementFromPoint` encontramos seis nodos semánticos vacíos, sin rol ni etiqueta, con `pointer-events: auto`. Sus alturas, 16, 12, 8 y 24 píxeles, coincidían con los `SizedBox` espaciadores de la página, y uno tenía el tamaño de la tarjeta.
- **Causa.** `ListView` envuelve cada hijo en `IndexedSemantics`. En el motor web, un nodo hoja no interactivo recibe `pointer-events: auto`. Al reconstruirse la página al volver de la otra ruta, esos nodos quedaban por encima de los botones.
- **Corrección.** `addSemanticIndexes: false` en los tres `ListView`. La página no es una lista homogénea, así que numerar sus hijos también confundía al lector de pantalla.
- **Por qué importa.** El problema solo ocurre con la semántica activa, que es la situación de una persona que usa lector de pantalla. Las 99 pruebas de widgets seguían pasando porque `flutter_test` no usa el DOM.

### 4.4 Límites y particularidades

- **`fill()` no funciona en los campos de Flutter.** Al recibir el foco, Flutter reemplaza el `<input>` semántico por su propio editor y el texto asignado se pierde. La función `escribir()` hace clic, espera 120 ms y escribe con el teclado.
- **Textos agrupados.** Flutter fusiona la tarjeta de un producto en un nodo `group` con `aria-label`. `getByText` no lo encuentra, por eso la función `texto()` combina `getByText` y `getByLabel`. `getByLabel` compara por fragmento y sin distinguir mayúsculas: en CI, «Stock bajo» coincidió con «Alertas de stock bajo». Para verificar la ausencia de un texto se usa el nombre accesible exacto del elemento.
- **Animaciones.** Las transiciones de Material duran unos 300 ms, así que se agregan pausas breves antes de las capturas. Hacen la suite más lenta, en torno a 1,5 minutos.
- **Sin ffmpeg de Playwright.** La grabación de video de Playwright requiere descargar su propio ffmpeg en `~/Library/Caches`. Para no instalar nada fuera del proyecto, grabamos con `Page.startScreencast` y unimos los cuadros con el ffmpeg del sistema. El video solo funciona en Chromium.
- **Lo que no prueba.** No hay un lector de pantalla real, como NVDA o VoiceOver, ni Firefox o Safari. «Sin internet» se simula bloqueando solicitudes. No se desconectó físicamente la red y el servidor local sigue encendido, como indica la especificación.
- **Qué haríamos distinto.** Escribir las pruebas E2E junto con cada pantalla y no al final. El error de la sección 4.3 se habría detectado en el PR #7.

## 5. Verificación y errores del agente corregidos

Claude Code escribió el primer borrador de las pruebas y nosotros verificamos cada resultado. Estos fueron sus errores:

1. **Usó `fill()` para los campos.** En la primera captura solo se llenaron dos de cuatro campos. Lo detectamos al revisar la imagen y lo corregimos con la función `escribir()`.
2. **Buscó textos con `getByText`.** La espera de «Stock: 0» agotó el tiempo aunque el texto estaba en pantalla. El volcado del DOM mostró el `aria-label` del grupo y se corrigió con `texto()`.
3. **Aserciones vacías en las pruebas de widgets.** Escribió `find.byType(DataRow)` y `find.widgetWithText(DataCell, …)` con `findsNothing`, pero `DataRow` y `DataCell` no son widgets, así que esas aserciones siempre pasan. Se eliminaron en el PR #9 antes de integrarlo.
4. **Su primera hipótesis para el error de la sección 4.3 fue que Playwright era demasiado estricto**, y probó un clic forzado (`click({ force: true })`). Si hubiera funcionado, habría ocultado un problema real de accesibilidad. No funcionó, lo que demostró que la capa sí bloqueaba los eventos, y se corrigió la causa en la app.

La verificación de que las pruebas detectan errores está en la sección 4.2. Las pruebas corren en cada pull request en el job «E2E en Chrome».
