import 'package:flutter/material.dart';

/// Coluna de botões flutuantes do mapa:
/// localização, zoom (+ e −) e novo registro.
///
/// Este widget é "burro" de propósito: ele só desenha os botões e avisa
/// quando alguém toca (callbacks). Quem sabe mexer no mapa é a tela.
class MapActionButtons extends StatelessWidget {
  const MapActionButtons({
    super.key,
    required this.onLocate,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onNewReport,
    this.isLocating = false,
  });

  final VoidCallback onLocate;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onNewReport;

  /// Enquanto `true`, o botão de localização mostra um indicador de carga.
  final bool isLocating;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- Minha localização ---
        _ButtonSurface(
          child: IconButton(
            tooltip:
                isLocating ? 'Obtendo sua localização' : 'Minha localização',
            onPressed: isLocating ? null : onLocate,
            icon: isLocating
                ? SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: onPrimary,
                    ),
                  )
                : const Icon(Icons.my_location),
          ),
        ),
        const SizedBox(height: 12),

        // --- Zoom: dois botões na mesma "pílula" ---
        _ButtonSurface(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                tooltip: 'Aumentar zoom',
                onPressed: onZoomIn,
                icon: const Icon(Icons.zoom_in),
              ),
              SizedBox(
                width: 56,
                child: Divider(
                  height: 1,
                  thickness: 1,
                  color: onPrimary.withAlpha(90),
                ),
              ),
              IconButton(
                tooltip: 'Diminuir zoom',
                onPressed: onZoomOut,
                icon: const Icon(Icons.zoom_out),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // --- Novo registro (cores vêm do floatingActionButtonTheme) ---
        FloatingActionButton(
          heroTag: 'novo_registro', // evita conflito se houver outros FABs
          tooltip: 'Novo registro de obstáculo',
          onPressed: onNewReport,
          child: const Icon(Icons.edit_document, size: 28),
        ),
      ],
    );
  }
}

/// Fundo azul arredondado com sombra, comum aos botões azuis.
///
/// Também define o estilo dos IconButtons filhos (56x56, ícone branco), então
/// não precisamos repetir isso em cada botão.
class _ButtonSurface extends StatelessWidget {
  const _ButtonSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: scheme.primary,
      elevation: 3,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias, // corta o "respingo" do toque nas bordas
      child: IconButtonTheme(
        data: IconButtonThemeData(
          style: IconButton.styleFrom(
            foregroundColor: scheme.onPrimary,
            disabledForegroundColor: scheme.onPrimary,
            fixedSize: const Size(56, 56), // alvo de toque grande
            iconSize: 28,
          ),
        ),
        child: child,
      ),
    );
  }
}
