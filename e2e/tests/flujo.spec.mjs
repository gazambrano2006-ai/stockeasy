// Flujos funcionales del MVP en Chrome con la compilación release.
import { expect, test } from '@playwright/test';

import {
  abrir,
  boton,
  campo,
  capturar,
  escribir,
  mover,
  pausa,
  registrarAqui,
  registrarProducto,
  texto,
  volver,
} from './stockeasy.mjs';

test('BDD-15: flujo completo de Cuaderno', async ({ page }) => {
  await abrir(page);
  await expect(texto(page, 'No hay productos activos en el inventario.')).toBeVisible();
  await capturar(page, '01_inventario_vacio');

  await boton(page, 'Nuevo producto').click();
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', 'Cuaderno');
  await escribir(page, 'Categoría', 'Papelería');
  await escribir(page, 'Costo unitario (USD)', '2,00');
  await escribir(page, 'Stock mínimo', '3');
  await capturar(page, '02_registro_producto');
  await boton(page, 'Guardar producto').click();
  await expect(texto(page, 'Stock: 0')).toBeVisible();

  await mover(page, 'entrada', 'Cuaderno', '10');
  await expect(texto(page, 'Entrada de 10 registrada para Cuaderno. Stock: 10.')).toBeVisible();
  await capturar(page, '05_entrada_registrada');
  await volver(page);
  await expect(texto(page, 'Stock: 10')).toBeVisible();
  // getByLabel compara sin distinguir mayúsculas y por fragmento: «Stock bajo»
  // también coincide con «Alertas de stock bajo». Se revisa la tarjeta exacta.
  await expect(texto(page, 'Stock bajo: Cuaderno')).toHaveCount(0);
  await expect(page.getByRole('group', { name: /^Cuaderno\b/ })).not.toHaveAccessibleName(/Stock bajo/);

  await mover(page, 'salida', 'Cuaderno', '7');
  await expect(texto(page, 'Salida de 7 registrada para Cuaderno. Stock: 3.')).toBeVisible();
  await capturar(page, '06_salida_registrada');

  await registrarAqui(page, 'salida', '4');
  await expect(texto(page, 'Stock insuficiente para registrar la salida.')).toBeVisible();
  await capturar(page, '07_salida_rechazada_stock_insuficiente');
  await expect(page.getByRole('row')).toHaveCount(3); // encabezado + 2 movimientos

  await volver(page);
  await expect(texto(page, 'Stock: 3')).toBeVisible();
  await expect(page.getByRole('group', { name: /^Cuaderno\b/ })).toHaveAccessibleName(/Stock bajo/);
  await expect(texto(page, 'Stock bajo: Cuaderno, 3 unidades (mínimo 3)')).toBeVisible();
  await expect(texto(page, 'USD 6,00')).toBeVisible();
  await capturar(page, '08_alerta_stock_bajo_y_total');
});

test('BDD-07, BDD-08 y BDD-18: búsqueda, filtro y archivo', async ({ page }) => {
  await abrir(page);
  await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '3' });
  await registrarProducto(page, { nombre: 'Lápiz', categoria: 'Papelería', costo: '1,25', minimo: '2' });
  await registrarProducto(page, { nombre: 'Jabón', categoria: 'Limpieza', costo: '0,80', minimo: '1' });
  await mover(page, 'entrada', 'Lápiz', '2');
  await volver(page);

  for (const busqueda of ['cuad', 'CUAD', 'der']) {
    await escribir(page, 'Buscar por nombre', busqueda);
    await pausa(page, 200);
    await expect(boton(page, 'Editar Cuaderno')).toBeVisible();
    await expect(boton(page, 'Editar Lápiz')).toHaveCount(0);
  }
  await capturar(page, '09_busqueda');
  await escribir(page, 'Buscar por nombre', 'Tijeras');
  await expect(texto(page, 'Ningún producto activo coincide con la búsqueda.')).toBeVisible();
  await boton(page, 'Limpiar búsqueda').click();
  await pausa(page, 200);

  await page.getByRole('button', { name: /Categoría/ }).click();
  await pausa(page);
  await page.getByRole('menuitem', { name: 'Papelería' }).click();
  await pausa(page);
  await expect(boton(page, 'Editar Jabón')).toHaveCount(0);
  await expect(boton(page, 'Editar Lápiz')).toBeVisible();
  await capturar(page, '10_filtro_categoria');

  // BDD-18: archivar Cuaderno (stock cero) y comprobar exclusiones.
  await boton(page, 'Archivar Cuaderno').click();
  await pausa(page);
  await capturar(page, '11_confirmar_archivo');
  await boton(page, 'Archivar').click();
  await expect(texto(page, 'Cuaderno quedó archivado. Su historial se conserva.')).toBeVisible();
  await expect(boton(page, 'Editar Cuaderno')).toHaveCount(0);
  await escribir(page, 'Buscar por nombre', 'cuad');
  await expect(texto(page, 'Ningún producto activo coincide con la búsqueda.')).toBeVisible();
  await boton(page, 'Limpiar búsqueda').click();
  await pausa(page, 200);
  await expect(texto(page, 'USD 2,50')).toBeVisible();
  await expect(texto(page, 'Stock bajo: Lápiz, 2 unidades (mínimo 2)')).toBeVisible();
  await expect(texto(page, 'Stock bajo: Cuaderno')).toHaveCount(0);
  await capturar(page, '12_archivado_excluido');

  // BDD-19: el archivado ya no aparece entre las opciones de movimiento.
  await boton(page, 'Registrar entrada').click();
  await pausa(page);
  await page.getByRole('button', { name: /^Producto/ }).click();
  await pausa(page);
  await expect(page.getByRole('menuitem', { name: /Cuaderno/ })).toHaveCount(0);
  await expect(page.getByRole('menuitem', { name: /Lápiz/ })).toBeVisible();
});

test('BDD-03 y BDD-14: editar el costo actualiza el total y conserva el stock', async ({ page }) => {
  await abrir(page);
  await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '1' });
  await registrarProducto(page, { nombre: 'Lápiz', categoria: 'Papelería', costo: '4', minimo: '1' });
  await mover(page, 'entrada', 'Cuaderno', '3');
  await volver(page);
  await mover(page, 'entrada', 'Lápiz', '2');
  await volver(page);
  await expect(texto(page, 'USD 14,00')).toBeVisible();

  await boton(page, 'Editar Cuaderno').click();
  await expect(campo(page, 'Costo unitario (USD)')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', '  Cuaderno A4 ');
  await escribir(page, 'Costo unitario (USD)', '3');
  await capturar(page, '03_edicion_producto');
  await boton(page, 'Guardar producto').click();
  await expect(texto(page, 'USD 17,00')).toBeVisible();
  await expect(boton(page, 'Editar Cuaderno A4')).toBeVisible();
  await expect(texto(page, 'Stock: 3')).toBeVisible();
});
