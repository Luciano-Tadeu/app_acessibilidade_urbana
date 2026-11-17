import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Esqueleto das telas internas, como no Figma: barra de status azul e o
/// resto da tela com o fundo claro, SEM barra de título (cada tela põe a sua
/// seta de voltar no conteúdo).
///
/// Existe para não repetir esse mesmo arranjo em cada tela.
class StatusBarScaffold extends StatelessWidget {
  const StatusBarScaffold({super.key, required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones claros (hora, bateria) sobre a barra de status azul.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        // Aparece atrás da barra de status.
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: SafeArea(
          bottom: false, // o fundo claro vai até o fim da tela
          child: ColoredBox(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: body,
          ),
        ),
      ),
    );
  }
}
