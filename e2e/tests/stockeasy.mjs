// Acciones comunes sobre StockEasy usando el árbol de accesibilidad de
// Flutter Web. Flutter dibuja la interfaz en un canvas; con la semántica
// activa (ensureSemantics en main.dart) publica botones, campos y textos
// como elementos ARIA, que Playwright localiza por rol y nombre.
import { expect } from '@playwright/test';
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';

const carpetaCapturas = resolve(import.meta.dirname, '..', '..', 'evidencias', 'capturas');

/** Abre la aplicación y espera a que el inventario termine de cargar. */
export async function abrir(page, url = '/') {
  await page.goto(url);
  await expect(boton(page, 'Nuevo producto')).toBeVisible({ timeout: 30_000 });
  await pausa(page);
}

export const boton = (page, nombre) =>
  page.getByRole('button', { name: nombre, exact: true });

export const campo = (page, nombre) =>
  page.getByRole('textbox', { name: nombre, exact: true });

/**
 * Localiza un texto visible. Flutter agrupa algunos textos (por ejemplo, la
 * tarjeta de un producto) en un nodo con aria-label, que getByText no lee.
 */
export const texto = (page, contenido) =>
  page.getByText(contenido).or(page.getByLabel(contenido)).first();

/** Deja terminar las animaciones de Material (rutas, avisos, menús). */
export const pausa = (page, ms = 450) => page.waitForTimeout(ms);

/**
 * Escribe en un campo de texto. fill() no sirve aquí: Flutter reemplaza el
 * input semántico por su propio editor al recibir el foco, así que se hace
 * clic y se escribe con el teclado.
 */
export async function escribir(page, nombre, valor) {
  await campo(page, nombre).click();
  await page.waitForTimeout(120);
  await page.keyboard.press('ControlOrMeta+A');
  await page.keyboard.press('Backspace');
  if (valor) await page.keyboard.type(valor, { delay: 15 });
}

export async function registrarProducto(page, { nombre, categoria, costo, minimo }) {
  await boton(page, 'Nuevo producto').click();
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', nombre);
  await escribir(page, 'Categoría', categoria);
  await escribir(page, 'Costo unitario (USD)', costo);
  await escribir(page, 'Stock mínimo', minimo);
  await boton(page, 'Guardar producto').click();
  await expect(texto(page, 'Producto guardado.')).toBeVisible();
  await pausa(page);
}

/** Abre Movimientos desde la tarjeta del producto y registra la cantidad. */
export async function mover(page, tipo, producto, cantidad) {
  await boton(page, `Registrar ${tipo} de ${producto}`).click();
  await expect(campo(page, 'Cantidad')).toBeVisible();
  await pausa(page);
  await registrarAqui(page, tipo, cantidad);
}

/** Registra un movimiento en la pantalla de Movimientos ya abierta. */
export async function registrarAqui(page, tipo, cantidad) {
  await escribir(page, 'Cantidad', cantidad);
  await boton(page, `Registrar ${tipo}`).click();
  await pausa(page, 300);
}

export async function volver(page) {
  await page.getByRole('button', { name: /^(Atrás|Back)$/ }).click();
  await pausa(page);
}

/** Guarda una captura en evidencias/capturas si se pidió con CAPTURAS=1. */
export async function capturar(page, nombre) {
  if (!process.env.CAPTURAS) return;
  mkdirSync(carpetaCapturas, { recursive: true });
  await pausa(page, 300);
  await page.screenshot({ path: resolve(carpetaCapturas, `${nombre}.png`) });
}
