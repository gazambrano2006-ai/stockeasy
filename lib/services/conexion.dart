// En Chrome se usa SQLite WebAssembly. Fuera de la web no hay conexión: la
// aplicación es solo web y las pruebas crean su propia base nativa.
export 'conexion_no_web.dart' if (dart.library.js_interop) 'conexion_web.dart';
