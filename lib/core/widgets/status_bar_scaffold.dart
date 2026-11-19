import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'status_bar_cap.dart';

/// Esqueleto das telas internas, como no Figma: faixa azul arredondada na
/// barra de status e o resto da tela com o fundo claro, SEM barra de título
/// (cada tela põe a sua seta de voltar no conteúdo).
///
/// Existe para não repetir esse mesmo arranjo em cada tela.
///
/// A faixa azul em si é desenhada UMA vez, na raiz do app (veja o `builder`
/// do MaterialApp no main.dart). Aqui só reservamos o espaço dela no topo.
class StatusBarScaffold extends StatelessWidget {
  const StatusBarScaffold({super.key, required this.body});

  final Widget body;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Ícones claros (hora, bateria) sobre a faixa azul.
      value: SystemUiOverlayStyle.light
          .copyWith(statusBarColor: Colors.transparent),
      // O fundo do Scaffold é o claro do tema: aparece nos cantos
      // arredondados da faixa e na tela inteira, mesmo se o conteúdo for curto.
      child: Scaffold(
        body: Stack(
          children: [
            // O conteúdo começa abaixo da faixa (barra de status + altura extra)...
            Positioned.fill(
              top: StatusBarCap.heightOf(context),
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true, // o topo já foi reservado acima
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}