import 'package:flutter/material.dart';

import '../utils/formato.dart';

/// Muestra un importe en USD con dos decimales (RN-09).
class ImporteUsd extends StatelessWidget {
  const ImporteUsd(this.centavos, {super.key, this.estilo});

  final BigInt centavos;
  final TextStyle? estilo;

  @override
  Widget build(BuildContext context) =>
      Text(formatearUsd(centavos), style: estilo);
}
