// RNF-01, RNF-02, RNF-04 y RNF-05 verificados en Chrome de forma automática.
import { chromium, expect, test } from '@playwright/test';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

import {
  abrir,
  boton,
  campo,
  capturar,
  mover,
  pausa,
  registrarProducto,
  texto,
  volver,
} from './stockeasy.mjs';

const esLocal = (url) => {
  const { protocol, hostname } = new URL(url);
  return !protocol.startsWith('http') || hostname === '127.0.0.1' || hostname === 'localhost';
};

test('RNF-02: los datos se conservan al cerrar y volver a abrir Chrome', async () => {
  // Perfil propio en disco: equivale a cerrar Chrome y abrir el mismo perfil.
  const perfil = mkdtempSync(join(tmpdir(), 'stockeasy-perfil-'));
  const opciones = {
    channel: process.env.E2E_CANAL || undefined,
    viewport: { width: 1280, height: 860 },
  };
  try {
    let chrome = await chromium.launchPersistentContext(perfil, opciones);
    let page = chrome.pages()[0] ?? (await chrome.newPage());
    await abrir(page, 'http://127.0.0.1:7357/');
    await registrarProducto(page, { nombre: 'Cuaderno', categoria: 'Papelería', costo: '2', minimo: '3' });
    await registrarProducto(page, { nombre: 'Etiqueta', categoria: 'Papelería', costo: '0,10', minimo: '0' });
    await mover(page, 'entrada', 'Cuaderno', '10');
    await volver(page);
    await mover(page, 'salida', 'Cuaderno', '7');
    await volver(page);
    await boton(page, 'Archivar Etiqueta').click();
    await pausa(page);
    await boton(page, 'Archivar').click();
    await expect(texto(page, 'Etiqueta quedó archivado. Su historial se conserva.')).toBeVisible();
    await capturar(page, '13_antes_de_cerrar_chrome');
    await chrome.close();

    chrome = await chromium.launchPersistentContext(perfil, opciones);
    page = chrome.pages()[0] ?? (await chrome.newPage());
    await abrir(page, 'http://127.0.0.1:7357/');
    await expect(texto(page, 'Stock: 3')).toBeVisible();
    await expect(texto(page, 'USD 6,00')).toBeVisible();
    await expect(boton(page, 'Editar Etiqueta')).toHaveCount(0);
    await capturar(page, '14_despues_de_reabrir_chrome');
    await boton(page, 'Movimientos e historial').click();
    await pausa(page);
    await expect(page.getByRole('row')).toHaveCount(3);
    await capturar(page, '15_historial_tras_reabrir');

    // En el perfil de prueba, borrar los datos del sitio vacía el inventario.
    const cdp = await chrome.newCDPSession(page);
    await cdp.send('Storage.clearDataForOrigin', {
      origin: 'http://127.0.0.1:7357',
      storageTypes: 'all',
    });
    await chrome.close();
    chrome = await chromium.launchPersistentContext(perfil, opciones);
    page = chrome.pages()[0] ?? (await chrome.newPage());
    await abrir(page, 'http://127.0.0.1:7357/');
    await expect(texto(page, 'No hay productos activos en el inventario.')).toBeVisible();
    await capturar(page, '16_datos_del_sitio_borrados');
    await chrome.close();
  } finally {
    rmSync(perfil, { recursive: true, force: true });
  }
});

test('RNF-01 y BDD-16: funciona sin internet con el servidor local', async ({ context, page }) => {
  // Simula la desconexión: toda solicitud fuera de 127.0.0.1 falla.
  const externas = [];
  await context.route('**/*', (ruta) => {
    if (esLocal(ruta.request().url())) return ruta.continue();
    externas.push(ruta.request().url());
    return ruta.abort('internetdisconnected');
  });

  try {
    await abrir(page);
    await registrarProducto(page, { nombre: 'Etiqueta', categoria: 'Papelería', costo: '0,10', minimo: '0' });
    await mover(page, 'entrada', 'Etiqueta', '3');
    await volver(page);
    // BDD-16: 10 centavos por 3 unidades = USD 0,30.
    await expect(texto(page, 'USD 0,30')).toBeVisible();
    await expect(texto(page, 'Costo unitario USD 0,10')).toBeVisible();
    await capturar(page, '17_sin_internet_bdd16');
  } finally {
    // Si algo falla, este mensaje muestra qué recurso se pidió a internet.
    expect(externas, 'Solicitudes a orígenes externos').toEqual([]);
  }
});

test('RNF-01: con la página cargada sigue operando aunque se corte la red', async ({ context, page }) => {
  await abrir(page);
  await context.setOffline(true);
  await registrarProducto(page, { nombre: 'Jabón', categoria: 'Limpieza', costo: '1', minimo: '1' });
  await mover(page, 'entrada', 'Jabón', '5');
  await expect(texto(page, 'Entrada de 5 registrada para Jabón. Stock: 5.')).toBeVisible();
  await capturar(page, '18_modo_sin_conexion_de_chrome');
  await context.setOffline(false);
});

test('RNF-05: otro origen no ve el inventario y nada sale a terceros', async ({ context, page }) => {
  const enviadas = [];
  page.on('request', (r) => {
    if (!esLocal(r.url())) enviadas.push(r.url());
  });
  await abrir(page);
  await registrarProducto(page, { nombre: 'Producto ficticio', categoria: 'Prueba', costo: '9,99', minimo: '0' });

  const otra = await context.newPage();
  await abrir(otra, 'http://127.0.0.1:7358/');
  await expect(texto(otra, 'No hay productos activos en el inventario.')).toBeVisible();
  await capturar(otra, '19_otro_origen_vacio');

  expect(enviadas).toEqual([]);
});

test('RNF-04: controles con nombre accesible y alerta legible como texto', async ({ page }) => {
  await abrir(page);
  for (const nombre of ['Nuevo producto', 'Registrar entrada', 'Registrar salida', 'Movimientos e historial']) {
    await expect(boton(page, nombre)).toBeVisible();
  }
  await expect(campo(page, 'Buscar por nombre')).toBeVisible();

  // Registro completo solo con teclado: Tab entre campos y Enter para guardar.
  await boton(page, 'Nuevo producto').focus();
  await page.keyboard.press('Enter');
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await campo(page, 'Nombre').focus();
  await pausa(page, 150);
  for (const [i, valor] of ['Lápiz', 'Papelería', '0', '0'].entries()) {
    await page.keyboard.type(valor, { delay: 15 });
    if (i < 3) {
      await page.keyboard.press('Tab');
      await pausa(page, 150);
    }
  }
  await capturar(page, '20_registro_con_teclado');
  await page.keyboard.press('Enter');
  await expect(texto(page, 'Producto guardado.')).toBeVisible();

  // BDD-01 y BDD-13: stock y mínimo en cero generan la alerta como texto.
  await expect(page.getByText('Stock bajo: Lápiz, 0 unidades (mínimo 0)')).toBeVisible();
  await expect(boton(page, 'Registrar entrada de Lápiz')).toBeVisible();
  await expect(boton(page, 'Archivar Lápiz')).toBeVisible();

  // Regresión: al volver de otra pantalla no deben quedar nodos semánticos
  // vacíos que intercepten los clics sobre las tarjetas (ver investigacion.md).
  await boton(page, 'Registrar entrada de Lápiz').click();
  await pausa(page);
  await volver(page);
  await pausa(page, 800);
  const capasVacias = await page.evaluate(() =>
    [...document.querySelectorAll('flt-semantics')].filter(
      (n) =>
        getComputedStyle(n).pointerEvents !== 'none' &&
        !n.children.length &&
        !n.getAttribute('role') &&
        !n.getAttribute('aria-label') &&
        !n.textContent.trim(),
    ).length,
  );
  expect(capasVacias).toBe(0);
  await boton(page, 'Registrar salida de Lápiz').click();
  await expect(campo(page, 'Cantidad')).toBeVisible();
});
