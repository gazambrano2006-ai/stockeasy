import 'package:flutter/material.dart';

/// Indicador de stock bajo (RN-08) que el lector de pantalla lee como texto.
class AlertaStock extends StatelessWidget {
  const AlertaStock({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: colores.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16,
            color: colores.onErrorContainer,
          ),
          const SizedBox(width: 4),
          Text(
            'Stock bajo',
            style: TextStyle(
              color: colores.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
