# Dependencias de StockEasy

Revisión del 7 de diciembre de 2026 sobre el [archivo de versiones del commit 02f3123](https://github.com/gazambrano2006-ai/stockeasy/blob/02f31234d1c5b391a2031f3f8ab6d6825c6c6022/pubspec.lock).

Se verificaron los 24 paquetes con origen `hosted` en pub.dev. Para cada fila, se comparó el campo `sha256` de `pubspec.lock` con `archive_sha256` de la versión publicada y se consultó la lista de avisos del paquete. El nombre abre los metadatos de la versión y la última columna abre la consulta de avisos, que puede cambiar con el tiempo.

| Paquete | Versión | Uso | SHA-256 | Avisos al revisar |
| --- | --- | --- | --- | ---: |
| [async](https://pub.dev/api/packages/async/versions/2.13.1) | 2.13.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/async/advisories) |
| [boolean_selector](https://pub.dev/api/packages/boolean_selector/versions/2.1.2) | 2.1.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/boolean_selector/advisories) |
| [characters](https://pub.dev/api/packages/characters/versions/1.4.1) | 1.4.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/characters/advisories) |
| [clock](https://pub.dev/api/packages/clock/versions/1.1.3) | 1.1.3 | Transitiva | Coincide | [0](https://pub.dev/api/packages/clock/advisories) |
| [collection](https://pub.dev/api/packages/collection/versions/1.19.1) | 1.19.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/collection/advisories) |
| [cupertino_icons](https://pub.dev/api/packages/cupertino_icons/versions/1.0.9) | 1.0.9 | Aplicación | Coincide | [0](https://pub.dev/api/packages/cupertino_icons/advisories) |
| [fake_async](https://pub.dev/api/packages/fake_async/versions/1.3.3) | 1.3.3 | Transitiva | Coincide | [0](https://pub.dev/api/packages/fake_async/advisories) |
| [flutter_lints](https://pub.dev/api/packages/flutter_lints/versions/6.0.0) | 6.0.0 | Desarrollo | Coincide | [0](https://pub.dev/api/packages/flutter_lints/advisories) |
| [leak_tracker](https://pub.dev/api/packages/leak_tracker/versions/11.0.2) | 11.0.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/leak_tracker/advisories) |
| [leak_tracker_flutter_testing](https://pub.dev/api/packages/leak_tracker_flutter_testing/versions/3.0.10) | 3.0.10 | Transitiva | Coincide | [0](https://pub.dev/api/packages/leak_tracker_flutter_testing/advisories) |
| [leak_tracker_testing](https://pub.dev/api/packages/leak_tracker_testing/versions/3.0.2) | 3.0.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/leak_tracker_testing/advisories) |
| [lints](https://pub.dev/api/packages/lints/versions/6.1.0) | 6.1.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/lints/advisories) |
| [matcher](https://pub.dev/api/packages/matcher/versions/0.12.20) | 0.12.20 | Transitiva | Coincide | [0](https://pub.dev/api/packages/matcher/advisories) |
| [material_color_utilities](https://pub.dev/api/packages/material_color_utilities/versions/0.13.0) | 0.13.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/material_color_utilities/advisories) |
| [meta](https://pub.dev/api/packages/meta/versions/1.18.3) | 1.18.3 | Transitiva | Coincide | [0](https://pub.dev/api/packages/meta/advisories) |
| [path](https://pub.dev/api/packages/path/versions/1.9.1) | 1.9.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/path/advisories) |
| [source_span](https://pub.dev/api/packages/source_span/versions/1.10.2) | 1.10.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/source_span/advisories) |
| [stack_trace](https://pub.dev/api/packages/stack_trace/versions/1.12.2) | 1.12.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/stack_trace/advisories) |
| [stream_channel](https://pub.dev/api/packages/stream_channel/versions/2.1.4) | 2.1.4 | Transitiva | Coincide | [0](https://pub.dev/api/packages/stream_channel/advisories) |
| [string_scanner](https://pub.dev/api/packages/string_scanner/versions/1.4.1) | 1.4.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/string_scanner/advisories) |
| [term_glyph](https://pub.dev/api/packages/term_glyph/versions/1.2.2) | 1.2.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/term_glyph/advisories) |
| [test_api](https://pub.dev/api/packages/test_api/versions/0.7.12) | 0.7.12 | Transitiva | Coincide | [0](https://pub.dev/api/packages/test_api/advisories) |
| [vector_math](https://pub.dev/api/packages/vector_math/versions/2.4.0) | 2.4.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/vector_math/advisories) |
| [vm_service](https://pub.dev/api/packages/vm_service/versions/15.4.0) | 15.4.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/vm_service/advisories) |

Los 24 valores coincidieron y las 24 listas de avisos estaban vacías. La comparación cubre los metadatos publicados y el archivo de versiones. No se recalculó el hash de los archivos instalados. Los componentes `flutter`, `flutter_test` y `sky_engine` provienen del SDK y quedan fuera de esta consulta.

Para repetir la revisión, filtrar las entradas de [pubspec.lock](../pubspec.lock) con `source: hosted`, abrir los enlaces de cada versión y revisar los avisos aplicables. Para nuevos paquetes, usar las mismas rutas de pub.dev con el nombre y la versión correspondientes. Si hay un aviso, verificar el rango de versiones afectadas y la corrección disponible antes de integrar el cambio.


## Actualización: Drift, SQLite WebAssembly y Playwright

Revisión del 7 de diciembre de 2026 sobre `pubspec.lock` de la rama `docs/cierre`, con el mismo método. Se verificaron los **43 paquetes `hosted`**: los 24 anteriores, ahora con `meta` 1.19.0, y **19 nuevos** que llegan con `drift` y `web`. Los 43 `sha256` coinciden con `archive_sha256` de pub.dev y las 43 listas de avisos estaban vacías.

| Paquete nuevo | Versión | Uso | SHA-256 | Avisos al revisar |
| --- | --- | --- | --- | ---: |
| [code_assets](https://pub.dev/api/packages/code_assets/versions/2.2.0) | 2.2.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/code_assets/advisories) |
| [convert](https://pub.dev/api/packages/convert/versions/3.1.2) | 3.1.2 | Transitiva | Coincide | [0](https://pub.dev/api/packages/convert/advisories) |
| [crypto](https://pub.dev/api/packages/crypto/versions/3.0.8) | 3.0.8 | Transitiva | Coincide | [0](https://pub.dev/api/packages/crypto/advisories) |
| [drift](https://pub.dev/api/packages/drift/versions/2.35.4) | 2.35.4 | Aplicación | Coincide | [0](https://pub.dev/api/packages/drift/advisories) |
| [ffi](https://pub.dev/api/packages/ffi/versions/2.2.0) | 2.2.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/ffi/advisories) |
| [file](https://pub.dev/api/packages/file/versions/7.0.1) | 7.0.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/file/advisories) |
| [glob](https://pub.dev/api/packages/glob/versions/2.2.0) | 2.2.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/glob/advisories) |
| [hooks](https://pub.dev/api/packages/hooks/versions/2.2.0) | 2.2.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/hooks/advisories) |
| [intl](https://pub.dev/api/packages/intl/versions/0.20.3) | 0.20.3 | Transitiva | Coincide | [0](https://pub.dev/api/packages/intl/advisories) |
| [logging](https://pub.dev/api/packages/logging/versions/1.3.0) | 1.3.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/logging/advisories) |
| [native_toolchain_c](https://pub.dev/api/packages/native_toolchain_c/versions/0.19.6) | 0.19.6 | Transitiva | Coincide | [0](https://pub.dev/api/packages/native_toolchain_c/advisories) |
| [platform](https://pub.dev/api/packages/platform/versions/3.2.0) | 3.2.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/platform/advisories) |
| [process](https://pub.dev/api/packages/process/versions/5.0.6) | 5.0.6 | Transitiva | Coincide | [0](https://pub.dev/api/packages/process/advisories) |
| [pub_semver](https://pub.dev/api/packages/pub_semver/versions/2.2.1) | 2.2.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/pub_semver/advisories) |
| [record_use](https://pub.dev/api/packages/record_use/versions/1.1.1) | 1.1.1 | Transitiva | Coincide | [0](https://pub.dev/api/packages/record_use/advisories) |
| [sqlite3](https://pub.dev/api/packages/sqlite3/versions/3.9.3) | 3.9.3 | Transitiva | Coincide | [0](https://pub.dev/api/packages/sqlite3/advisories) |
| [typed_data](https://pub.dev/api/packages/typed_data/versions/1.4.0) | 1.4.0 | Transitiva | Coincide | [0](https://pub.dev/api/packages/typed_data/advisories) |
| [web](https://pub.dev/api/packages/web/versions/1.1.2) | 1.1.2 | Aplicación | Coincide | [0](https://pub.dev/api/packages/web/advisories) |
| [yaml](https://pub.dev/api/packages/yaml/versions/3.1.4) | 3.1.4 | Transitiva | Coincide | [0](https://pub.dev/api/packages/yaml/advisories) |

**Dependencias directas nuevas**

| Paquete | Licencia | Publicador y repositorio | Último commit del repositorio |
| --- | --- | --- | --- |
| `drift` 2.35.4 | MIT | `simonbinder.eu`, [simolus3/drift](https://github.com/simolus3/drift) | 6 de diciembre de 2026 |
| `web` 1.1.2 | BSD-3-Clause | `dart.dev`, [dart-lang/web](https://github.com/dart-lang/web) | 2 de diciembre de 2026 |
| `flutter_localizations` | BSD-3-Clause | SDK de Flutter | — |
| `sqlite3` 3.9.3 (transitiva de `drift`) | MIT | `simonbinder.eu`, [simolus3/sqlite3.dart](https://github.com/simolus3/sqlite3.dart) | 6 de diciembre de 2026 |

`sqlite3` 3.x usa *build hooks* (`hooks`, `code_assets`, `native_toolchain_c`) para obtener la biblioteca nativa que usan las pruebas en la VM. En la aplicación web no se ejecuta código nativo.

**Archivos binarios en `web/`**

| Archivo | Origen | SHA-256 | Comprobación |
| --- | --- | --- | --- |
| `sqlite3.wasm` | Release [`drift-2.35.4`](https://github.com/simolus3/drift/releases/tag/drift-2.35.4) | `e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9` | Igual al *digest* publicado por GitHub para el asset. |
| `drift_worker.js` | Release `drift-2.35.4` | `48c950cd8e3bc3cddb34816c860e228be8832bef07a297c27e9907c057ff8162` | Igual al *digest* publicado. |

Para repetirlo: `shasum -a 256 web/sqlite3.wasm web/drift_worker.js` y comparar con `gh release view drift-2.35.4 -R simolus3/drift --json assets`.

**Pruebas E2E (npm, solo en `e2e/`)**

`@playwright/test` 1.65.2 (Apache-2.0, repositorio `microsoft/playwright`, publicado el 7 de diciembre de 2026) instala 3 paquetes: `@playwright/test`, `playwright` y `playwright-core`. `npm audit` reportó 0 vulnerabilidades. La versión está fijada sin rango en `e2e/package.json` y `package-lock.json` guarda los hashes de integridad. Se instala con `--ignore-scripts`. No forma parte de la compilación web.

Descartados: `drift_flutter`, porque aporta unos 20 paquetes que solo sirven en Android e iOS, y `provider`, porque `ListenableBuilder` del SDK es suficiente.
