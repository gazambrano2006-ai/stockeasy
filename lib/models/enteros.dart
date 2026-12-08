/// Mayor entero que Dart compilado a JavaScript representa sin redondear.
///
/// En Flutter Web los `int` son números de JavaScript. Por encima de este
/// valor, dos enteros distintos pueden quedar iguales, así que los importes y
/// las existencias se rechazan antes de superarlo.
const maximoEnteroSeguroWeb = 9007199254740991;

final _maximoEnteroSeguroWebBig = BigInt.from(maximoEnteroSeguroWeb);

/// Convierte una cadena de dígitos ya validada en un entero exacto.
///
/// Devuelve `null` si el valor supera [maximoEnteroSeguroWeb].
int? leerEnteroSeguro(String digitos) {
  final entero = BigInt.parse(digitos, radix: 10);
  if (entero > _maximoEnteroSeguroWebBig) return null;
  return entero.toInt();
}
