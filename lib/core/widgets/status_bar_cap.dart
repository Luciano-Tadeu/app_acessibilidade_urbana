import 'package:flutter/material.dart';

/// A faixa azul que cobre a barra de status (hora, bateria...): cantos de
/// baixo arredondados e uma sombra para baixo, como no Figma.
///
/// Fica POR CIMA do conteúdo (num Stack). Os cantos arredondados deixam
/// aparecer o que está embaixo (o mapa, ou o fundo claro das telas).
class StatusBarCap extends StatelessWidget {
  const StatusBarCap({super.key});

  /// Raio dos cantos de baixo.
  static const double cornerRadius = 16;

  /// Altura EXTRA da faixa, somada à da barra de status do aparelho.
  /// 0 = só a barra de status. Aumente (ex.: 16) para a faixa ficar mais alta.
  static const double extraHeight = 2;

  /// Altura total da faixa. Quem posiciona conteúdo logo abaixo dela (telas,
  /// barra do topo do mapa) deve usar este valor, não só o da barra de status.
  static double heightOf(BuildContext context) =>
      MediaQuery.paddingOf(context).top + extraHeight;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      // Não captura toques: o que estiver embaixo continua tocável.
      child: Container(
        // Altura = barra de status do aparelho + a altura extra.
        height: heightOf(context),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(cornerRadius),
          ),
        ),
      ),
    );
  }
}