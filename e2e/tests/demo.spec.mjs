// Demostración grabada para la defensa (plan B si falla la demo en vivo).
// Solo corre con DEMO=1. Guarda los cuadros que envía Chrome por el
// protocolo DevTools (Page.startScreencast) y tool/grabar_demo.sh los une
// en un MP4 con ffmpeg.
import { expect, test } from '@playwright/test';
import { mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

import {
  abrir,
  boton,
  campo,
  escribir,
  mover,
  pausa,
  registrarAqui,
  registrarProducto,
  texto,
  volver,
} from './stockeasy.mjs';

test.skip(!process.env.DEMO, 'La demo grabada se ejecuta con DEMO=1');
test.setTimeout(240_000);

const carpetaCuadros = resolve(import.meta.dirname, '..', 'demo-cuadros');

/** Graba la pestaña con Page.startScreencast hasta llamar a detener(). */
async function grabar(page) {
  rmSync(carpetaCuadros, { recursive: true, force: true });
  mkdirSync(carpetaCuadros, { recursive: true });
  const cdp = await page.context().newCDPSession(page);
  const tiempos = [];
  cdp.on('Page.screencastFrame', async ({ data, metadata, sessionId }) => {
    const n = tiempos.length;
    writeFileSync(resolve(carpetaCuadros, `${String(n).padStart(5, '0')}.jpg`), Buffer.from(data, 'base64'));
    tiempos.push(metadata.timestamp);
    await cdp.send('Page.screencastFrameAck', { sessionId }).catch(() => {});
  });
  await cdp.send('Page.startScreencast', { format: 'jpeg', quality: 85, everyNthFrame: 1 });
  return async function detener() {
    await cdp.send('Page.stopScreencast');
    // Duración de cada cuadro para ffmpeg (formato concat).
    const lineas = ['ffconcat version 1.0'];
    tiempos.forEach((t, i) => {
      lineas.push(`file '${String(i).padStart(5, '0')}.jpg'`);
      const siguiente = tiempos[i + 1] ?? t + 2;
      lineas.push(`duration ${Math.max(0.01, siguiente - t).toFixed(3)}`);
    });
    lineas.push(`file '${String(tiempos.length - 1).padStart(5, '0')}.jpg'`);
    writeFileSync(resolve(carpetaCuadros, 'cuadros.ffconcat'), lineas.join('\n') + '\n');
  };
}

/** Muestra un subtítulo sobre la aplicación durante la grabación. */
async function subtitulo(page, mensaje, ms = 2600) {
  await page.evaluate((m) => {
    let caja = document.getElementById('demo-subtitulo');
    if (!caja) {
      caja = document.createElement('div');
      caja.id = 'demo-subtitulo';
      caja.setAttribute('aria-hidden', 'true');
      Object.assign(caja.style, {
        position: 'fixed', left: '50%', bottom: '24px', transform: 'translateX(-50%)',
        background: 'rgba(0, 54, 48, 0.92)', color: 'white', padding: '12px 22px',
        borderRadius: '10px', font: '600 20px system-ui, sans-serif',
        zIndex: 2147483647, pointerEvents: 'none', maxWidth: '1100px', textAlign: 'center',
      });
      document.body.appendChild(caja);
    }
    caja.textContent = m;
  }, mensaje);
  await page.waitForTimeout(ms);
}

test('Demo StockEasy: flujo principal BDD-15 y reglas clave', async ({ page }) => {
  await abrir(page);
  const detener = await grabar(page);
  await subtitulo(page, 'StockEasy · Flutter Web + SQLite WebAssembly (Drift) · inventario vacío');

  await subtitulo(page, '1. Registro de Cuaderno: Papelería, USD 2,00, stock mínimo 3', 1800);
  await boton(page, 'Nuevo producto').click();
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', 'Cuaderno');
  await escribir(page, 'Categoría', 'Papelería');
  await escribir(page, 'Costo unitario (USD)', '2,00');
  await escribir(page, 'Stock mínimo', '3');
  await page.waitForTimeout(900);
  await boton(page, 'Guardar producto').click();
  await expect(texto(page, 'Stock: 0')).toBeVisible();
  await subtitulo(page, 'Empieza con 0 unidades y ya aparece la alerta: 0 ≤ mínimo 3');

  await subtitulo(page, '2. Entrada de 10 unidades', 1500);
  await mover(page, 'entrada', 'Cuaderno', '10');
  await subtitulo(page, 'El movimiento y el nuevo stock se guardan en una sola transacción');
  await volver(page);
  await subtitulo(page, 'Stock 10: sin alerta. Valor total USD 20,00');

  await subtitulo(page, '3. Salida de 7 unidades', 1500);
  await mover(page, 'salida', 'Cuaderno', '7');
  await page.waitForTimeout(1200);
  await subtitulo(page, '4. Intento de retirar 4 más: solo quedan 3', 1500);
  await registrarAqui(page, 'salida', '4');
  await expect(texto(page, 'Stock insuficiente para registrar la salida.')).toBeVisible();
  await subtitulo(page, 'Rechazada: el stock nunca queda negativo y el historial no cambia', 3200);
  await volver(page);
  await subtitulo(page, 'Quedan 3 unidades: alerta de stock bajo y total USD 6,00', 3200);

  await subtitulo(page, '5. Validaciones: datos inválidos no se guardan', 1500);
  await boton(page, 'Nuevo producto').click();
  await expect(campo(page, 'Stock mínimo')).toBeVisible();
  await pausa(page);
  await escribir(page, 'Nombre', '   ');
  await escribir(page, 'Categoría', 'Papelería');
  await escribir(page, 'Costo unitario (USD)', '0,101');
  await escribir(page, 'Stock mínimo', '1,5');
  await boton(page, 'Guardar producto').click();
  await subtitulo(page, 'Nombre vacío, costo con 3 decimales y mínimo fraccionario se rechazan', 3200);
  await boton(page, 'Cancelar').click();
  await pausa(page);

  await subtitulo(page, '6. Búsqueda sin distinguir mayúsculas y filtro por categoría', 1500);
  await registrarProducto(page, { nombre: 'Jabón', categoria: 'Limpieza', costo: '0,80', minimo: '1' });
  await escribir(page, 'Buscar por nombre', 'CUAD');
  await subtitulo(page, '«CUAD» encuentra Cuaderno', 2200);
  await boton(page, 'Limpiar búsqueda').click();
  await pausa(page);
  await page.getByRole('button', { name: /Categoría/ }).click();
  await pausa(page);
  await page.getByRole('menuitem', { name: 'Limpieza' }).click();
  await subtitulo(page, 'Filtro Limpieza: solo Jabón. El total sigue incluyendo todos los activos', 3000);

  await subtitulo(page, '7. Archivar Jabón (stock 0); su historial se conserva', 1500);
  await boton(page, 'Archivar Jabón').click();
  await pausa(page, 900);
  await boton(page, 'Archivar').click();
  await expect(texto(page, 'Jabón quedó archivado. Su historial se conserva.')).toBeVisible();
  await subtitulo(page, 'Archivado: fuera del inventario, alertas, búsqueda y total', 2600);

  await subtitulo(page, '8. Historial de movimientos', 1200);
  await boton(page, 'Movimientos e historial').click();
  await pausa(page);
  await subtitulo(page, 'Entrada de 10 y salida de 7, con fecha y hora; la salida rechazada no aparece', 3500);
  await volver(page);

  await subtitulo(page, '9. Recargar la página: los datos siguen en SQLite del navegador', 1800);
  await page.reload();
  await abrir(page);
  await expect(texto(page, 'Stock: 3')).toBeVisible();
  await subtitulo(page, 'Persistencia local: 3 unidades, alerta y USD 6,00 tras recargar', 3500);
  await detener();
});
