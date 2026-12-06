# StockEasy

Propuesta para Programación Asistida de Aplicaciones (USFQ).

**Integrantes** — Gabriel Zambrano y José Cobo.

## Problema

Cuando un pequeño negocio registra su inventario en papel o en archivos dispersos, puede ser difícil saber cuántas unidades quedan, qué productos deben reponerse y cómo cambiaron las existencias.

## Usuarios objetivo

Propietarios y empleados de pequeños negocios que registran los movimientos de mercadería y necesitan consultar las existencias durante la jornada.

## Objetivo general

Desarrollar una aplicación móvil para Android que permita gestionar el inventario de un pequeño negocio y consultar información para decidir qué productos reponer.

## Alcance del producto mínimo viable (MVP)

- Registrar, editar y archivar productos.
- Buscar productos y filtrar por categoría.
- Registrar entradas y salidas de inventario e impedir que una salida deje existencias negativas.
- Consultar el historial de movimientos.
- Mostrar alertas de stock bajo.
- Calcular el valor total del inventario.
- Guardar y consultar los datos en el dispositivo sin conexión a internet.

## Tecnologías propuestas

- **Flutter** para construir la interfaz de la aplicación Android con componentes reutilizables.
- **Dart** para programar la aplicación en Flutter y aplicar las reglas del inventario.
- **SQLite** para guardar productos y movimientos en el dispositivo y consultarlos sin conexión.
- **MVVM** para separar la interfaz de la lógica del inventario y facilitar el mantenimiento.

## Fuera del alcance

Quedan fuera del MVP la autenticación, los pagos, la facturación, la sincronización en la nube y el uso de servicios externos.
