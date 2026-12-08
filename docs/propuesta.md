# StockEasy

Propuesta para Programación Asistida de Aplicaciones (USFQ).

**Integrantes** — Gabriel Zambrano y José Cobo.

## Problema

Cuando un pequeño negocio registra su inventario en papel o en archivos dispersos, puede ser difícil saber cuántas unidades quedan, qué productos deben reponerse y cómo cambiaron las existencias.

## Usuarios objetivo

Propietarios y empleados de pequeños negocios que registran los movimientos de mercadería y necesitan consultar las existencias durante la jornada.

## Objetivo general

Desarrollar una aplicación con Flutter Web para Google Chrome que permita gestionar el inventario de un pequeño negocio y consultar información para decidir qué productos reponer. El cambio de plataforma responde a dificultades con el emulador Android y a que el profesor permite aplicaciones web.

## Alcance del producto mínimo viable (MVP)

- Registrar, editar y archivar productos.
- Buscar productos y filtrar por categoría.
- Registrar entradas y salidas de inventario e impedir que una salida deje existencias negativas.
- Consultar el historial de movimientos.
- Mostrar alertas de stock bajo.
- Calcular el valor total del inventario.
- Guardar y consultar los datos en el almacenamiento local del navegador sin depender de internet.

Con almacenamiento persistente habilitado, los datos se conservarán al cerrar y volver a abrir StockEasy en el mismo perfil de Chrome y en el mismo origen web. Si se borran los datos del sitio, se perderá el inventario guardado. Para ejecutar la aplicación sin internet, sus archivos se servirán desde un servidor estático local.

## Tecnologías propuestas

- **Flutter Web** para construir la interfaz de inventario con componentes reutilizables. **Google Chrome** será el navegador principal de ejecución y verificación. [Flutter Web](https://docs.flutter.dev/platform-integration/web/building)
- **Dart** para programar la aplicación y aplicar las reglas del inventario.
- **SQLite mediante Drift y WebAssembly** para guardar productos y movimientos de forma local en el navegador y mantener las transacciones de inventario. [Drift en la web](https://drift.simonbinder.eu/platforms/web/)
- **MVVM** para separar la interfaz de la lógica del inventario y facilitar el mantenimiento.
- **ChangeNotifier** para actualizar las vistas cuando cambie el estado del ViewModel.

## Fuera del alcance

Quedan fuera del MVP la autenticación, los pagos, la facturación, el backend, la sincronización en la nube y los servicios externos de datos.
