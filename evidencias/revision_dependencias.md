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
