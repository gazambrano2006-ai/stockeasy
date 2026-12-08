# Evidencias de StockEasy

Capturas y salidas que no se ven desde el código. Todas usan datos ficticios. Las de `capturas/` y el video las generan las pruebas E2E: `CAPTURAS=1 E2E_CANAL=chrome npx playwright test` y `sh tool/grabar_demo.sh` (ver [investigación](../docs/investigacion.md)).

| Evidencia | Archivos |
| --- | --- |
| **Aplicación funcionando en Chrome** | [`inventario_vacio_chrome.png`](inventario_vacio_chrome.png), [`capturas/08_alerta_stock_bajo_y_total.png`](capturas/08_alerta_stock_bajo_y_total.png) |
| **Las tres pantallas** | Inventario [`capturas/12`](capturas/12_archivado_excluido.png) · Formulario [`capturas/02`](capturas/02_registro_producto.png) · Movimientos e historial [`capturas/07`](capturas/07_salida_rechazada_stock_insuficiente.png) |
| **Registro y edición de productos** | [`capturas/02_registro_producto.png`](capturas/02_registro_producto.png), [`capturas/03_edicion_producto.png`](capturas/03_edicion_producto.png), [`capturas/20_registro_con_teclado.png`](capturas/20_registro_con_teclado.png) |
| **Entradas y salidas** | [`capturas/05_entrada_registrada.png`](capturas/05_entrada_registrada.png), [`capturas/06_salida_registrada.png`](capturas/06_salida_registrada.png) |
| **Validaciones y errores** | [`capturas/21_validaciones_formulario.png`](capturas/21_validaciones_formulario.png), [`capturas/22_cantidad_invalida.png`](capturas/22_cantidad_invalida.png), [`capturas/07_salida_rechazada_stock_insuficiente.png`](capturas/07_salida_rechazada_stock_insuficiente.png), [`capturas/23_archivo_rechazado.png`](capturas/23_archivo_rechazado.png) |
| **Alertas e historial** | [`capturas/08_alerta_stock_bajo_y_total.png`](capturas/08_alerta_stock_bajo_y_total.png), [`capturas/15_historial_tras_reabrir.png`](capturas/15_historial_tras_reabrir.png) |
| **Búsqueda, filtro y archivo** | [`capturas/09`](capturas/09_busqueda.png) a [`capturas/12`](capturas/12_archivado_excluido.png) |
| **Persistencia de datos** | [`capturas/13_antes_de_cerrar_chrome.png`](capturas/13_antes_de_cerrar_chrome.png) → [`capturas/14_despues_de_reabrir_chrome.png`](capturas/14_despues_de_reabrir_chrome.png) y [`15`](capturas/15_historial_tras_reabrir.png). Borrado de datos del sitio: [`16`](capturas/16_datos_del_sitio_borrados.png). Otro origen: [`19`](capturas/19_otro_origen_vacio.png). |
| **Funcionamiento sin internet** | [`capturas/17_sin_internet_bdd16.png`](capturas/17_sin_internet_bdd16.png) (toda solicitud externa bloqueada, 0 intentos), [`capturas/18_modo_sin_conexion_de_chrome.png`](capturas/18_modo_sin_conexion_de_chrome.png), [`e2e/mutacion_1_cdn.txt`](e2e/mutacion_1_cdn.txt) |
| **Pruebas y cobertura** | [`pruebas_y_cobertura.png`](pruebas_y_cobertura.png), [`cobertura.md`](cobertura.md), [`trazabilidad_bdd.md`](trazabilidad_bdd.md), TDD rojo y verde en [`tdd/`](tdd) |
| **GitHub Actions en verde** | [`ci_pr10_actions.png`](ci_pr10_actions.png) (dos jobs y tres artefactos), [`ci_pr10_checks.png`](ci_pr10_checks.png), [`ci_pr1.png`](ci_pr1.png), [`ci_pr2.png`](ci_pr2.png), [`hooks_ci.png`](hooks_ci.png) |
| **Investigación aplicada** | [`e2e/reporte_playwright.png`](e2e/reporte_playwright.png), [`e2e/ejecucion_local.txt`](e2e/ejecucion_local.txt), mutaciones en [`e2e/`](e2e) |
| **Verificación final contra el PDF** | [`verificacion_final.md`](verificacion_final.md) |
| **Uso de Claude** | [`uso_claude_commit.png`](uso_claude_commit.png) (commit con coautoría «MarinoCobo and claude»), [bitácora](../docs/bitacora_ia.md) con los casos 4 a 9 |
| **MCP y hooks** | [`mcp_dart.txt`](mcp_dart.txt), [`hooks_git.txt`](hooks_git.txt) |
| **Dependencias** | [`revision_dependencias.md`](revision_dependencias.md) |
| **Video de respaldo de la demo** | [`video/demo_stockeasy.mp4`](video/demo_stockeasy.mp4) (66 s, con subtítulos) |
