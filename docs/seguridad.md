# Seguridad de StockEasy

La primera revisión, del 7 de diciembre de 2026, se hizo sobre el commit `02f3123` del [PR #4](https://github.com/gazambrano2006-ai/stockeasy/pull/4). Este documento se actualizó al terminar la implementación (PR #6 a #11) con el estado y la evidencia de cada medida.

StockEasy protege las existencias, los costos y el historial de movimientos. Esos datos se guardan en Chrome, en el equipo del negocio. El MVP carece de cuentas y roles: quien tenga acceso al mismo perfil desbloqueado puede consultar o modificar el inventario. Para la demostración se usa un perfil de prueba con datos ficticios.

## Modelo de amenazas

| Riesgo y consecuencia | Medida adoptada | Estado y evidencia |
| --- | --- | --- |
| Una persona registra un costo o una cantidad incorrectos y altera el valor del inventario. | **Tres capas.** (1) El modelo valida nombre, categoría, costo (hasta dos decimales, sin redondear), mínimo y cantidad, y rechaza enteros mayores que 2⁵³ − 1. (2) El ViewModel no llama al repositorio si hay errores. (3) SQLite repite las reglas con `CHECK` y `typeof`. | **Verificado.** [Pruebas del modelo](../test/models), [del formulario](../test/views/producto_form_view_test.dart) y una [prueba que inserta filas inválidas directamente en SQLite](../test/integration/sqlite_inventario_repository_test.dart). En Chrome: captura `21_validaciones_formulario.png`. |
| Dos salidas consumen las mismas unidades o una escritura deja el historial incompleto. | La transacción lee el stock vigente, actualiza con `WHERE stock_actual = <leído> AND archivado = 0`, comprueba que cambió una fila e inserta el movimiento. Cualquier error revierte todo. | **Verificado.** Prueba «un fallo al insertar el movimiento revierte el stock», que usa un trigger para hacer fallar el `INSERT`. BDD-11 y BDD-15 comprueban que una salida excesiva no cambia ni el stock ni el historial. |
| Un nombre o una búsqueda modifica el sentido de una consulta SQL (inyección). | Todas las consultas usan parámetros `?` con `Variable` de Drift. La búsqueda se hace en Dart sobre la lista ya cargada. | **Verificado.** El producto `Lápiz d'oro'); DROP TABLE productos; --` se guarda y se lee literalmente ([prueba](../test/integration/sqlite_inventario_repository_test.dart)). `grep` sobre `lib/` no encuentra SQL con interpolación de datos del usuario. |
| Se comparte un perfil de Chrome o se borran los datos del sitio, con acceso indebido o pérdida del inventario. | Reservar un perfil para el negocio y bloquear el equipo al ausentarse. Mantener un origen fijo. La app pide almacenamiento persistente (`navigator.storage.persist()`) y avisa si Drift solo pudo abrir la base en memoria. | **Verificado en Chrome** con Playwright: los datos se conservan al cerrar y reabrir el perfil (RNF-02), y borrar los datos del sitio deja el inventario vacío. Capturas `13` a `16`. **Riesgo aceptado:** sin cuentas ni copia de seguridad en el MVP. |
| Otro sitio o servicio lee el inventario, o la app envía datos a terceros. | Almacenamiento aislado por origen. Sin backend, analítica ni CDN: el motor, las fuentes, `sqlite3.wasm` y el worker se sirven desde el mismo origen. | **Verificado.** RNF-05: el origen `:7358` no ve los datos de `:7357`. RNF-01: cero solicitudes fuera de `127.0.0.1` durante los flujos. Capturas `17` a `19`. |
| Un archivo de WebAssembly o JavaScript de terceros alterado. | `sqlite3.wasm` y `drift_worker.js` descargados del release oficial con el SHA-256 comparado con el *digest* publicado. | **Verificado.** Ver [revisión de dependencias](../evidencias/revision_dependencias.md). |
| Un integrante o un agente incluye credenciales en un commit o envía cambios a `main` por error. | Hooks locales `pre-commit` y `pre-push`. Revisión de PRs entre integrantes y CI. | Siete casos superados en [pruebas de Git](../evidencias/hooks_git.txt), repetidos en macOS el 7 de diciembre. **Pendiente del propietario:** activar la protección de `main` en GitHub (la API devolvía 404 en *branch protection* al revisar). |

## Secretos y permisos

La aplicación funciona sin claves. La [plantilla de entorno](../.env.example) contiene solo comentarios. El hook revisa nombres de archivos, por lo que una credencial escrita en código o en una captura podría pasar inadvertida. Antes de publicar se revisa el contenido de los cambios y de las imágenes. Las 22 capturas de `evidencias/capturas/` muestran solo datos ficticios de la app, sin barra de direcciones ni datos de cuentas.

- **Agente y MCP.** El [cliente de Dart](../tool/verificar_mcp.dart) solo habilita `analyze_files` con `applyFixes: false`. Se repitió en macOS con el servidor 1.2.2 y la respuesta fue `No errors`.
- **Claude Code.** Trabajó en una copia local con los permisos de la cuenta de José. Instalar herramientas fuera del proyecto requirió aprobación explícita: Playwright quedó en `e2e/node_modules` y no se descargó el ffmpeg de Playwright. Publicar reseñas en los PR también requirió aprobación. Ver la [bitácora](bitacora_ia.md).
- **GitHub Actions.** Ambos jobs piden solo `contents: read`, hacen el checkout sin conservar credenciales y fijan cada acción por SHA de commit, incluidas `setup-node` y `download-artifact` del nuevo job E2E. Playwright se instala con `npm ci --ignore-scripts` desde el lockfile.
- **Servidor de pruebas.** [`e2e/servidor.mjs`](../e2e/servidor.mjs) escucha solo en `127.0.0.1`, normaliza la ruta y rechaza con 403 cualquier intento de salir de `build/web` con `..`.

## Dependencias

| Dependencia directa | Licencia | Para qué |
| --- | --- | --- |
| `drift` 2.35.4 | MIT | SQLite, transacciones y conexión WebAssembly. |
| `web` 1.1.2 | BSD-3-Clause | Pedir almacenamiento persistente al navegador. |
| `flutter_localizations` | BSD-3-Clause (SDK) | Textos y semántica de Material en español. |
| `cupertino_icons` 1.0.9, `flutter_lints` 6.0.0 | MIT, BSD-3-Clause | Desde la inicialización. |
| `@playwright/test` 1.65.2 (solo `e2e/`) | Apache-2.0 | Pruebas E2E. |

Los 43 paquetes de pub.dev del `pubspec.lock` final coinciden con su hash publicado y no tenían avisos el 7 de diciembre de 2026. El detalle y cómo repetir la revisión están en [revision_dependencias.md](../evidencias/revision_dependencias.md).

## Validación de entradas

| Entrada | Regla | Dónde se aplica |
| --- | --- | --- |
| Nombre y categoría | Se recortan los extremos y no pueden quedar vacíos. | `Producto` y `CHECK (nombre <> '' AND nombre = trim(nombre))` |
| Costo | `^[0-9]*([.,][0-9]{1,2})?$`, como mucho 2⁵³ − 1 centavos. | `Producto._leerCosto` y `CHECK (typeof = 'integer' AND >= 0)` |
| Stock mínimo | Entero de 0 a 2⁵³ − 1. | `Producto._leerStockMinimo` y `CHECK` |
| Cantidad | Entero de 1 a 2⁵³ − 1. El stock resultante no puede superar 2⁵³ − 1. | `Movimiento.leerCantidad`, repositorio y `CHECK (cantidad > 0)` |
| Tipo | `entrada` o `salida`. | `TipoMovimiento` y `CHECK (tipo IN (...))` |

## Riesgos aceptados y límites

- No hay autenticación ni cifrado de la base: cualquier persona con acceso al perfil de Chrome ve los datos. Está fuera del alcance del MVP según la [propuesta](propuesta.md).
- No hay copia de seguridad ni exportación: borrar los datos del sitio elimina el inventario.
- Con la app ya cargada funciona sin red, pero para abrirla se necesita el servidor estático local. No hay *service worker* de caché.
- La revisión de secretos se limita a patrones conocidos en archivos de texto.

## Referencias

[Alertas de seguridad de Dart](https://dart.dev/tools/pub/security-advisories) · [Consultas parametrizadas de OWASP](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html) · [Origen web en MDN](https://developer.mozilla.org/en-US/docs/Web/Security/Defenses/Same-origin_policy) · [Almacenamiento web en Chrome](https://web.dev/articles/storage-for-the-web) · [Respuesta de GitHub ante credenciales expuestas](https://docs.github.com/en/code-security/tutorials/remediate-leaked-secrets/remediating-a-leaked-secret)
