# Bitácora de uso de IA de StockEasy

## 1. Objetivo de la bitácora

Documentar cómo usamos la inteligencia artificial durante el desarrollo de StockEasy. En cada intervención registraremos qué pedimos, qué resultado obtuvimos, qué decisiones tomamos y qué comprobamos.

## 2. Herramientas utilizadas

- **ChatGPT** para comparar ideas, definir el alcance, planificar el desarrollo y recibir orientación.
- **Codex en VS Code** para elaborar documentos. En las siguientes fases se usará como apoyo en la implementación y las pruebas.

## 3. Registro de intervenciones

### 5 de diciembre de 2026 — Definición del proyecto y elaboración de la propuesta

- **Responsable** — Gabriel Zambrano.
- **Objetivo** — Definir StockEasy como una aplicación Android para gestionar el inventario de pequeños negocios y delimitar su primera versión.
- **Resumen del prompt** — Se pidió redactar una propuesta breve en español con el nombre del proyecto y sus integrantes, el problema, los usuarios, el objetivo, el alcance del MVP, las tecnologías y las exclusiones. El encargo se limitó a la documentación.
- **Resultado generado** — Se creó `docs/propuesta.md` con los siete apartados solicitados y la justificación de Flutter, Dart, SQLite y MVVM.
- **Decisiones sobre el MVP** — Incluir el registro, la edición y el archivado de productos, la búsqueda y el filtro por categoría, las entradas y salidas con historial, las alertas de stock bajo y el cálculo del valor total del inventario. Los datos se guardarán en el dispositivo para usarlos sin conexión y las salidas que dejarían existencias negativas se bloquearán. Quedaron fuera la autenticación, los pagos, la facturación, la sincronización en la nube y los servicios externos.
- **Verificaciones realizadas** — Se confirmó la rama `docs/propuesta`, se comprobó que el documento incluye los siete apartados y se verificó que su contenido coincide con el archivo añadido en `f8a2829`.
- **Verificaciones pendientes** — Una vez implementado el MVP, probar sus funciones, incluida la prevención de existencias negativas y el almacenamiento local sin conexión.
- **Referencia en Git** — `f8a2829` · `docs: definir propuesta y alcance del MVP de StockEasy`.

## 4. Errores detectados y correcciones

Completar estos campos por cada error que se detecte.

- **Problema encontrado**
- **Cómo se detectó**
- **Corrección aplicada**
- **Evidencia de verificación**
- **Aprendizaje obtenido**
