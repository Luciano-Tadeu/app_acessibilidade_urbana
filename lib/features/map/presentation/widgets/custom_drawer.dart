import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/widgets/status_bar_cap.dart';

/// Menu lateral: logo, "Configurações do App" e "Sair".
///
/// Widget "burro": ele só fecha o menu e avisa qual item foi tocado. Quem faz
/// o que cada item faz (abrir a tela, sair do app) é a tela do mapa.
class CustomDrawer extends StatelessWidget {
  const CustomDrawer({
    super.key,
    required this.onSettingsTap,
    required this.onExitTap,
  });

  final VoidCallback onSettingsTap;
  final VoidCallback onExitTap;

  // Laranja ESCURO para o "Sair". O laranja claro do Figma tem contraste de
  // cerca de 3:1 sobre o fundo claro; o mínimo recomendado é 4,5:1.
  static const Color _exitColor = Color(0xFFB8470A);

  /// Fecha o menu e depois executa a ação do item.
  void _closeThen(BuildContext context, VoidCallback action) {
    Navigator.of(context).pop();
    action();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        );

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A faixa azul da barra de status é desenhada na raiz do app, POR
          // CIMA do menu (como no Figma). Por isso o conteúdo do menu só
          // precisa começar abaixo dela.
          Expanded(
            child: SafeArea(
              top: true, // desce o tamanho da barra de status
              child: ListView(
                // + a altura extra da faixa (StatusBarCap.extraHeight)
                padding: const EdgeInsets.only(top: StatusBarCap.extraHeight),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: IconButton(
                      tooltip: 'Fechar menu',
                      color: scheme.primary,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                  const Center(child: _Logo()),
                  const SizedBox(height: 24),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    minVerticalPadding: 16,
                    leading: Icon(Icons.settings, color: scheme.primary),
                    title: Text(
                      'Configurações do App',
                      style: titleStyle?.copyWith(color: scheme.primary),
                    ),
                    onTap: () => _closeThen(context, onSettingsTap),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                    minVerticalPadding: 16,
                    leading:
                        const Icon(Icons.power_settings_new, color: _exitColor),
                    title: Text(
                      'Sair',
                      style: titleStyle?.copyWith(color: _exitColor),
                    ),
                    onTap: () => _closeThen(context, onExitTap),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// O pino do app dentro de um círculo branco com borda azul-marinho.
class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 144,
      height: 144,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: scheme.primary, width: 3),
      ),
      child: SvgPicture.asset(
        'assets/images/logo_app.svg',
        fit: BoxFit.contain,
        semanticsLabel: 'Logo do UrbInclusiva',
      ),
    );
  }
}