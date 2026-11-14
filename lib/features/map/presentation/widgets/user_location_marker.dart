import 'package:flutter/material.dart';

/// Bolinha azul "você está aqui" (com halo translúcido).
///
/// Azul diferente do azul-marinho da marca de propósito: os pinos de
/// obstáculo são marinho, e a posição da pessoa precisa se destacar deles.
class UserLocationMarker extends StatelessWidget {
  const UserLocationMarker({super.key});

  static const Color _blue = Color(0xFF1A73E8);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Você está aqui',
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Halo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _blue.withAlpha(50),
            ),
          ),
          // Bolinha
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _blue,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: const [
                BoxShadow(color: Colors.black26, blurRadius: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
