# Retrospectiva de StockEasy

Cierre del proyecto final de Programación Asistida de Aplicaciones · Gabriel Zambrano y José Cobo · diciembre de 2026.

## 1. Qué entregamos

- Aplicación Flutter Web con las tres pantallas del diseño: Inventario, formulario de producto y Movimientos e historial. Usa MVVM con `ChangeNotifier` y guarda los datos en SQLite (Drift y WebAssembly) dentro de Chrome.
- Los 11 requisitos funcionales y los 19 escenarios BDD cubiertos por pruebas ([trazabilidad](../evidencias/trazabilidad_bdd.md)).
- 101 pruebas de Flutter (unitarias, de widgets y de integración con SQLite real), con 97,5 % de cobertura de líneas, y 12 pruebas E2E en Chrome que automatizan RNF-01, 02, 04 y 05.
- CI con hooks, análisis, pruebas, cobertura, compilación web sin CDN y E2E. Servidor MCP de Dart y hooks de seguridad de Git como bloque avanzado.
- Investigación aplicada: pruebas E2E sobre el árbol semántico de Flutter Web ([investigacion.md](investigacion.md)).

## 2. Qué funcionó

| Práctica | Por qué funcionó |
| --- | --- |
| **Especificación antes del código (SDD)** | Los 19 escenarios BDD dieron nombre a las pruebas antes de escribir el código, y la matriz de trazabilidad mostró que BDD-16 solo estaba cubierto por un comentario. |
| **TDD con commits rojo y verde** | Las fases rojas detectaron una expectativa equivocada sobre SQLite (caso 4 de la bitácora). En el historial de Git se ve cada ciclo. |
| **Restricciones en la base además del modelo** | Si un error en Dart dejara pasar un dato inválido, SQLite lo rechaza igual. Lo probamos con inserciones directas. |
| **`AGENTS.md` como contrato con los agentes** | ChatGPT, Codex y Claude Code siguieron las mismas reglas de capas, TDD y seguridad. `CLAUDE.md` solo importa `AGENTS.md`. |
| **Pruebas que también generan las evidencias** | Las capturas y el video salen de la misma suite E2E, así que muestran comportamiento verificado y no montajes. |
| **Mutaciones a propósito** | Introducir errores confirmó que las pruebas fallan cuando deben, y una de ellas reveló que la compilación de CI dependía del CDN. |

## 3. Qué no funcionó o nos costó

- **Cambio de plataforma tardío.** Pasar de Android a Flutter Web por los problemas del emulador obligó a reescribir la propuesta, la especificación y la arquitectura.
- **PRs apilados y sin integrar.** Los PR #1 a #5 quedaron encadenados y sin revisar porque José tenía solo permiso de lectura. Los siguientes PRs se apilaron sobre ellos y se integran en orden.
- **La rama `main` no estaba protegida** al momento de la revisión, aunque el PDF lo exige. Lo detectó la revisión de José y lo corrige el propietario del repositorio.
- **La semántica de Flutter Web tiene particularidades.** `fill()` no funciona, los textos se agrupan en `aria-label` y los espaciadores de un `ListView` dejaban capas que bloqueaban clics. Cada una costó una iteración de diagnóstico.
- **Las pruebas E2E llegaron al final.** El error de las capas semánticas existía desde el PR #7 y se descubrió en el PR #10.

## 4. Vibe coding frente a agentic engineering

Con *vibe coding* habríamos aceptado lo primero que funcionara en la pantalla. En este proyecto, cada resultado del agente pasó por una verificación concreta:

- **Por una prueba:** el texto «La categoría es obligatorio» no llegó a integrarse porque una prueba de widgets lo detectó.
- **Por la revisión del diff:** dos aserciones que siempre pasaban se eliminaron.
- **Por la evidencia y no la intuición:** ante el clic bloqueado, la primera idea del agente fue forzar la prueba. Seguir la evidencia (`elementFromPoint`, el código del motor de Flutter) llevó a un error real de accesibilidad.
- **Por el control humano:** instalar herramientas fuera del proyecto y publicar en GitHub requirió aprobación explícita. Por eso el video se grabó con el ffmpeg del sistema en vez de descargar otro.

La lección: **el agente acelera la escritura, pero la calidad viene de las pruebas, la revisión y la evidencia**. Para que una afirmación como «funciona sin internet» valga, una prueba debe poder fallar si no es cierta.

## 5. Límites conocidos

| Límite | Consecuencia | Posible mejora |
| --- | --- | --- |
| Sin autenticación ni cifrado | Quien tenga el perfil de Chrome ve y modifica el inventario. | Cuentas locales con PIN o cifrado con SQLite3 Multiple Ciphers (`sqlite3mc.wasm`). |
| Sin copia de seguridad | Borrar los datos del sitio elimina el inventario. | Exportar e importar el inventario en JSON o CSV. |
| Arranque requiere el servidor local | Sin servidor no se puede abrir la app, aunque los datos estén guardados. | *Service worker* que guarde los recursos en caché (PWA). |
| Sin reactivación ni eliminación | Un producto archivado por error no se puede recuperar. | Ampliar el alcance con reglas y pruebas nuevas. |
| Accesibilidad verificada con Playwright | No se probó con NVDA ni VoiceOver. | Prueba manual con lector de pantalla antes de un uso real. |
| Solo Chrome | No se probaron Firefox ni Safari. | Agregar esos navegadores a la configuración de Playwright. |

## 6. Qué haríamos distinto

1. Pedir permisos de colaborador y proteger `main` desde la semana 1.
2. Integrar cada PR apenas tenga CI en verde y revisión, para no acumular una cadena de ramas.
3. Escribir la primera prueba E2E junto con la primera pantalla.
4. Medir la cobertura desde el primer PR de código y publicarla en el resumen de CI, como ya hace `tool/resumen_cobertura.dart`.
