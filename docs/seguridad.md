# Seguridad de StockEasy

Revisión del 7 de diciembre de 2026 sobre el commit `02f3123` del [PR #4](https://github.com/gazambrano2006-ai/stockeasy/pull/4).

StockEasy protege las existencias, los costos y el historial de movimientos. El diseño prevé guardar esos datos en Chrome, en el equipo del negocio. El MVP carece de cuentas y roles. Quien tenga acceso al mismo perfil desbloqueado podrá consultar o modificar el inventario. Para la demostración se usará un perfil de prueba con datos ficticios.

## Modelo de amenazas

| Riesgo y consecuencia | Medida adoptada o prevista | Estado y evidencia |
| --- | --- | --- |
| Una persona registra un costo incorrecto y altera el valor del inventario. | El modelo exige nombre y categoría, rechaza costos negativos o con más de dos decimales y exige un mínimo entero no negativo. Convierte el costo a centavos. | Comprobado en el [modelo de registro](../lib/models/producto.dart) y sus [pruebas](../test/models/producto_test.dart). Falta verificar la edición desde la interfaz. |
| Dos salidas consumen las mismas unidades o una escritura deja el historial incompleto. | Leer el saldo vigente, comprobar que el producto siga activo y guardar el nuevo saldo y el movimiento en una transacción. Revertir ambos cambios ante un fallo. | Pendiente de implementar y probar en SQLite. Ver [arquitectura](arquitectura.md). |
| Un nombre o una búsqueda modifica el sentido de una consulta SQL. | Pasar los valores como parámetros de Drift. Evitar concatenar texto ingresado por el usuario dentro del SQL. | Pendiente. Verificar que un nombre como `Lápiz d'oro` se guarde y se encuentre literalmente. |
| Se comparte un perfil de Chrome o se borran los datos del sitio. Puede haber acceso indebido o pérdida del inventario. | Reservar un perfil para el negocio y bloquear el equipo al ausentarse. Mantener un origen fijo. El MVP carece de recuperación en la nube. | Pendiente de comprobar en Chrome con los requisitos RNF-02 y RNF-05. |
| Un integrante o un agente incluye credenciales en un commit o envía cambios a `main` por error. | Excluir archivos de entorno y revisar los cambios preparados. Los hooks bloquean archivos de entorno y envíos directos a `main` en las copias donde están activos. | Siete casos superados en [pruebas de Git](../evidencias/hooks_git.txt). Ver [captura del PR #4](../evidencias/hooks_ci.png) y [ejecución de CI](https://github.com/gazambrano2006-ai/stockeasy/actions/runs/47770214868). |

## Secretos y permisos

La aplicación actual funciona sin claves. La [plantilla de entorno](../.env.example) contiene solo comentarios. El hook revisa nombres de archivos, por lo que una credencial escrita en código o en una captura podría pasar inadvertida. Antes de publicar, revisar el contenido de los cambios y las imágenes. Si se expone una clave, revocarla en el proveedor, sustituirla si se necesita y revisar dónde se utilizó.

En los 13 commits que conducen a `02f3123` solo apareció `.env.example` entre las rutas cuyo nombre empieza por `.env`. En los archivos de texto se buscaron cabeceras de claves privadas, prefijos comunes de tokens y asignaciones de credenciales. No hubo coincidencias. Esta revisión excluyó imágenes y puede omitir formatos desconocidos.

- **Agente y MCP.** El [cliente de Dart](../tool/verificar_mcp.dart) declara la raíz del proyecto, comprueba que solo se ofrezca `analyze_files` y pide revisar `producto.dart` con `applyFixes: false`. La [evidencia](../evidencias/mcp_dart.txt) incluye un error de tipo detectado en una copia. Las sugerencias externas se revisan antes de ejecutar comandos o dar permisos.
- **GitHub Actions.** El [flujo](../.github/workflows/ci.yml) solicita lectura del contenido, evita conservar las credenciales del checkout y fija las acciones por identificador de commit. Los [hooks locales](hooks.md) se pueden omitir. La revisión entre integrantes y los controles de la rama principal siguen siendo necesarios.

## Dependencias

Las dos dependencias directas externas son [cupertino_icons 1.0.9](https://pub.dev/packages/cupertino_icons/versions/1.0.9), con licencia MIT, y [flutter_lints 6.0.0](https://pub.dev/packages/flutter_lints/versions/6.0.0), con licencia BSD-3-Clause. Ambas están publicadas por `flutter.dev`. El [registro de revisión](../evidencias/revision_dependencias.md) cubre también las 22 dependencias transitivas de pub.dev. No había avisos publicados para los 24 paquetes en la fecha de consulta.

Antes de incorporar Drift, SQLite WebAssembly y el worker, revisar su procedencia, licencia, mantenimiento, compatibilidad y avisos. Registrar las versiones utilizadas y repetir la revisión tras modificar `pubspec.lock`.

## Verificación pendiente del inventario

1. Repetir [BDD-15](../spec/spec.md) con Cuaderno. Tras ingresar diez unidades y retirar siete, intentar retirar cuatro. Deben quedar tres unidades y únicamente dos movimientos. Forzar después un fallo de escritura en una base de prueba para verificar que se revierta la operación completa.
2. Cerrar y abrir Chrome en el mismo perfil y origen. Comprobar que se conservan los datos. Cambiar de puerto y comprobar que el otro origen no muestra ese inventario. Revisar en la pestaña Red que las operaciones no envíen datos a terceros.
3. Usar un perfil desechable con datos ficticios para comprobar qué ocurre al borrar los datos del sitio. Documentar el resultado antes de la entrega.

## Referencias

[Alertas de seguridad de Dart](https://dart.dev/tools/pub/security-advisories) · [Consultas parametrizadas de OWASP](https://cheatsheetseries.owasp.org/cheatsheets/SQL_Injection_Prevention_Cheat_Sheet.html) · [Origen web en MDN](https://developer.mozilla.org/en-US/docs/Web/Security/Defenses/Same-origin_policy) · [Respuesta de GitHub ante credenciales expuestas](https://docs.github.com/en/code-security/tutorials/remediate-leaked-secrets/remediating-a-leaked-secret)
