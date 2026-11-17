import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/models/obstacle.dart';

/// O pino de um obstáculo no mapa (desenho do Figma) + toque.
class ObstacleMarker extends StatelessWidget {
  const ObstacleMarker({
    super.key,
    required this.obstacle,
    required this.onTap,
  });

  final Obstacle obstacle;
  final VoidCallback onTap;

  static const String _asset = 'assets/images/pin_marker.svg';

  // Tamanho na tela. O desenho original tem 224 x 307, então mantemos a
  // proporção. Largura 48 também garante um alvo de toque confortável.
  static const double width = 48;
  static const double height = width * 307 / 224;

  /// Onde a PONTA do pino fica dentro do desenho.
  ///
  /// No SVG, a ponta está em (111,5 ; 240) de um desenho 224 x 307, ou seja,
  /// um pouco acima do rodapé (o resto é o brilho laranja). O `Marker` usa
  /// este alinhamento para fazer a ponta tocar a coordenada exata.
  /// Se a ponta parecer deslocada no mapa, ajuste os números daqui.
  static const Alignment anchor = Alignment(
    1 - 2 * (111.5 / 224),
    1 - 2 * (240 / 307),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Obstáculo: ${obstacle.category.label}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SvgPicture.asset(_asset, width: width, height: height),
      ),
    );
  }
}
