// Servidor estático mínimo para las pruebas E2E. Sirve build/web en
// 127.0.0.1 con el tipo correcto para WebAssembly. No usa dependencias.
// Uso: node servidor.mjs <puerto>
import { createReadStream, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { extname, join, normalize, resolve } from 'node:path';

const raiz = resolve(import.meta.dirname, '..', 'build', 'web');
const puerto = Number(process.argv[2] ?? 7357);
const tipos = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.mjs': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.otf': 'font/otf',
  '.ttf': 'font/ttf',
  '.bin': 'application/octet-stream',
  '.frag': 'application/octet-stream',
};

createServer((peticion, respuesta) => {
  const ruta = decodeURIComponent(new URL(peticion.url, 'http://x').pathname);
  // normalize + comprobación de prefijo: impide salir de build/web con "..".
  let archivo = normalize(join(raiz, ruta));
  if (!archivo.startsWith(raiz)) {
    respuesta.writeHead(403).end();
    return;
  }
  try {
    if (statSync(archivo).isDirectory()) archivo = join(archivo, 'index.html');
    statSync(archivo);
  } catch {
    respuesta.writeHead(404).end();
    return;
  }
  respuesta.writeHead(200, {
    'Content-Type': tipos[extname(archivo)] ?? 'application/octet-stream',
    'Cache-Control': 'no-store',
  });
  createReadStream(archivo).pipe(respuesta);
}).listen(puerto, '127.0.0.1', () => {
  console.log(`StockEasy en http://127.0.0.1:${puerto}`);
});
