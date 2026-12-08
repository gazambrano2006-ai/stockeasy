# Verificación final contra el PDF del proyecto final

Revisión del 7 de diciembre de 2026 sobre la rama `docs/defensa` (PR #12, que contiene los PR #1 a #11). Cada punto del documento de indicaciones se contrastó con el repositorio. **✓** = cumplido y verificado · **⏳** = depende del propietario del repositorio.

## Sección 2 — Equipos

| Requisito | Estado | Evidencia |
| --- | --- | --- |
| Commits de ambos integrantes | ✓ | Gabriel: PR #1 a #5. José (MarinoCobo): PR #6 a #12. |
| Pull requests de ambos | ✓ | #1 a #5 de Gabriel y #6 a #12 de José. |
| Revisiones de ambos | ⏳ | José aprobó con comentarios los PR #1 a #5. **Falta que Gabriel revise los PR #6 a #12.** |

## Sección 3 — Tema

| Requisito | Estado | Evidencia |
| --- | --- | --- |
| Problema concreto y MVP acotado | ✓ | [propuesta.md](../docs/propuesta.md) |
| Frontend, datos persistentes y un flujo completo | ✓ | Tres pantallas, SQLite en el navegador y BDD-15 de extremo a extremo |
| Gratis y sin datos personales reales | ✓ | Todo local. Pruebas, capturas y video con datos ficticios. |
| Tecnología documentada en arquitectura.md | ✓ | [arquitectura.md](../docs/arquitectura.md), secciones 2 y 11 |

## Sección 4.1 — Núcleo

| Semanas | Requisito | Estado | Evidencia |
| --- | --- | --- | --- |
| 1–2 | Bitácora con prompts, decisiones y errores del agente | ✓ | [bitacora_ia.md](../docs/bitacora_ia.md): 9 casos |
| 3 | AGENTS.md, ramas y PR | ✓ | [AGENTS.md](../AGENTS.md), [CLAUDE.md](../CLAUDE.md), 12 PR por funcionalidad |
| 4 | api.md o esquema de datos y operaciones asíncronas | ✓ | [api.md](../docs/api.md). Repositorio y ViewModels con `Future`, estados de carga y error. |
| 5–6 | Capas, patrón MVVM, SQLite, diagrama y decisiones | ✓ | [arquitectura.md](../docs/arquitectura.md) |
| 7 | spec/ antes del código | ✓ | [spec.md](../spec/spec.md) (commits `62e4b65` y `d98ae6a`, anteriores al código) |
| 8 | Pruebas unitarias y de un flujo principal, linter limpio, revisión y cobertura | ✓ | 101 pruebas de Flutter y 12 E2E. `flutter analyze` sin problemas. [cobertura.md](cobertura.md): 97,5 %. |
| 9 | Pipeline con análisis, pruebas y build en cada PR, artefacto y capturas | ✓ | [ci.yml](../.github/workflows/ci.yml), [ci_pr10_actions.png](ci_pr10_actions.png), artefacto `stockeasy-web` |
| 9 | **main protegida** | ⏳ | La API devolvía 404 en *branch protection*. **Gabriel debe activarla.** |
| 10 | MCP | ✓ | [mcp.md](../docs/mcp.md), [verificar_mcp.dart](../tool/verificar_mcp.dart), repetido en macOS |
| 13–14 | Secretos, validación, mínimo privilegio, dependencias y modelo de amenazas | ✓ | [seguridad.md](../docs/seguridad.md), [.env.example](../.env.example), [revision_dependencias.md](revision_dependencias.md) |
| 15–16 | README y presentación | ✓ | [README.md](../README.md), [defensa/](../docs/defensa) |
| 15–16 | **Tag v1.0 y release** | ⏳ | **Gabriel**, después de integrar. |

## Sección 4.2 — Bloque avanzado

| Opción | Estado | Evidencia |
| --- | --- | --- |
| Hooks de calidad o seguridad | ✓ | [hooks.md](../docs/hooks.md), 7 casos en [hooks_git.txt](hooks_git.txt) y en CI |

## Sección 5 — Ciclo de vida

| Fase | Estado | Entregable |
| --- | --- | --- |
| 1. Idea y alcance | ✓ | propuesta.md (una página) |
| 2. Especificación | ✓ | spec.md con 19 escenarios BDD |
| 3. Arquitectura | ✓ | arquitectura.md con diagrama |
| 4. Implementación asistida | ✓ | Historial de commits y PR, AGENTS.md |
| 5. Pruebas y calidad | ✓ | test/, e2e/, revisión de PR, TDD en evidencias/tdd |
| 6. Integración y entrega | ✓ ⏳ | Workflow en verde y artefacto. Falta integrar los PR en main (Gabriel). |
| 7. Seguridad | ✓ | seguridad.md |
| 8. Cierre | ✓ ⏳ | README y retrospectiva.md. Falta el release v1.0. |

## Sección 6 — Investigación

| Elemento pedido | Estado | Dónde |
| --- | --- | --- |
| Qué y por qué | ✓ | [investigacion.md](../docs/investigacion.md) §1 |
| Fuentes citadas | ✓ | §2 (17 enlaces comprobados con respuesta 200) |
| Cómo se aplicó, con commits y PR | ✓ | §3 y PR #10 |
| Resultados y límites | ✓ | §4 |
| Verificación y errores del agente | ✓ | §4.2 (3 mutaciones) y §5 |

## Sección 7 — Repositorio

| Requisito | Estado | Evidencia |
| --- | --- | --- |
| Estructura mínima (README, AGENTS, los 8 documentos de docs/, spec, lib, test, workflows, evidencias, .env.example) | ✓ | Los 8 documentos de `docs/` existen |
| Repositorio público | ✓ | `visibility: public` |
| Sin secretos en el historial | ✓ | En todas las ramas, `.env.example` es el único archivo cuyo nombre empieza por `.env`. No hay claves privadas ni tokens de GitHub, AWS, OpenAI, Slack o Google. |
| Dependencias verificadas | ✓ | 43 paquetes de pub.dev con hash y 0 avisos. 3 paquetes npm con 0 vulnerabilidades. |
| Licencia y créditos de terceros | ✓ | [LICENSE](../LICENSE) (MIT) y la sección de créditos del README |
| Release v1.0 con artefacto | ⏳ | Gabriel |

## Sección 8 — Uso responsable de IA

| Requisito | Estado |
| --- | --- |
| Herramientas, tareas y verificaciones declaradas | ✓ ChatGPT, Codex y Claude Code en la bitácora |
| Al menos tres errores del agente | ✓ 9 casos |
| Poder explicar y modificar el código en vivo | ✓ Guía en [guion.md](../docs/defensa/guion.md) y [preguntas.md](../docs/defensa/preguntas.md) (hay que estudiarlas) |
| Sin datos sensibles enviados a servicios externos | ✓ |

## Sección 10 — Defensa

| Requisito | Estado | Evidencia |
| --- | --- | --- |
| Demo en vivo y plan B grabado | ✓ | Guion, sección «Demo en vivo», y [video](video/demo_stockeasy.mp4) |
| Recorrido: spec, arquitectura, un PR real, pipeline y MCP | ✓ | Guion, sección «Recorrido» |
| Investigación y vibe coding frente a agentic engineering | ✓ | Diapositivas 12 a 14 y retrospectiva §4 |

## Pendiente (solo el propietario del repositorio)

1. Revisar y aprobar los PR #6 a #12 de José.
2. Integrar en orden: #1 → #2 → … → #12. Cada uno apunta al anterior. Al integrar uno, GitHub cambia la base del siguiente.
3. Activar la protección de `main`: exigir un PR con una aprobación y los checks **Flutter Web** y **E2E en Chrome**.
4. Crear el tag `v1.0` sobre `main` y el release, adjuntando la compilación (artefacto `stockeasy-web` del CI de `main`, o `flutter build web --release --no-web-resources-cdn` comprimido).
