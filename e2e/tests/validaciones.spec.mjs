// Rechazos de datos inválidos vistos por la persona usuaria.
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

test('BDD-02 y BDD-17: el formulario marca cada campo inválido', async ({ page }) => {
  await abrir(page);
  await boton(page, 'Nuevo producto').click();
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', '   ');
  await escribir(page, 'Categoría', '');
  await escribir(page, 'Costo unitario (USD)', '0,101');
  await escribir(page, 'Stock mínimo', '1,5');
  await boton(page, 'Guardar producto').click();
  await pausa(page);

  for (const mensaje of [
    'El nombre es obligatorio.',
    'La categoría es obligatoria.',
    'El costo debe ser no negativo y tener hasta dos decimales.',
    'El stock mínimo debe ser un entero no negativo.',
  ]) {
    await expect(texto(page, mensaje)).toBeVisible();
  }
  await capturar(page, '21_validaciones_formulario');

  await boton(page, 'Cancelar').click();
  await pausa(page);
  await expect(texto(page, 'No hay productos activos en el inventario.')).toBeVisible();
});

test('BDD-02: una edición con costo -1 conserva los datos', async ({ page }) => {
  await abrir(page);
  await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '3' });
  await boton(page, 'Editar Cuaderno').click();
  await expect(campo(page, 'Costo unitario (USD)')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Costo unitario (USD)', '-1');
  await boton(page, 'Guardar producto').click();
  await expect(texto(page, 'El costo debe ser no negativo y tener hasta dos decimales.')).toBeVisible();
  await boton(page, 'Cancelar').click();
  await pausa(page);
  await expect(texto(page, 'Costo unitario USD 2,00')).toBeVisible();
});

test('BDD-11: cantidades 0, -1 y 1,5 se rechazan sin cambiar el stock', async ({ page }) => {
  await abrir(page);
  await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '3' });
  await mover(page, 'entrada', 'Cuaderno', '3');
  for (const cantidad of ['0', '-1', '1,5']) {
    await registrarAqui(page, 'entrada', cantidad);
    await expect(texto(page, /La cantidad debe ser/)).toBeVisible();
  }
  await capturar(page, '22_cantidad_invalida');
  await expect(page.getByRole('row')).toHaveCount(2);
  await volver(page);
  await expect(texto(page, 'Stock: 3')).toBeVisible();
});

test('BDD-05: no se archiva un producto con existencias', async ({ page }) => {
  await abrir(page);
  await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '0' });
  await mover(page, 'entrada', 'Cuaderno', '1');
  await volver(page);
  await boton(page, 'Archivar Cuaderno').click();
  await pausa(page);
  await boton(page, 'Archivar').click();
  await expect(texto(page, 'Solo se puede archivar un producto con stock cero.')).toBeVisible();
  await capturar(page, '23_archivo_rechazado');
  await expect(texto(page, 'Stock: 1')).toBeVisible();
});
