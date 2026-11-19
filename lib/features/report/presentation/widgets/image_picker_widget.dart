import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_constants.dart';

/// Área "Adicionar Foto": toque para tirar uma foto ou escolher da galeria.
///
/// Sem foto: caixa tracejada com "Upload". Com foto: prévia e botões para
/// trocar ou remover. Quem guarda a foto é a tela; este widget só escolhe e
/// avisa por [onChanged].
class ImagePickerWidget extends StatelessWidget {
  const ImagePickerWidget({
    super.key,
    required this.image,
    required this.onChanged,
    this.errorText,
  });

  final XFile? image;

  /// Chamado com a foto escolhida, ou `null` quando a pessoa remove.
  final ValueChanged<XFile?> onChanged;

  /// Mensagem de erro (ex.: "A foto é obrigatória"). `null` = sem erro.
  final String? errorText;

  /// Pergunta de onde vem a foto e então abre a câmera ou a galeria.
  Future<void> _chooseSource(BuildContext context) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Tirar foto'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Escolher da galeria'),
              onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    // Depois de um `await`, a tela pode já ter sido fechada.
    if (source == null || !context.mounted) return;
    await _pick(context, source);
  }

  Future<void> _pick(BuildContext context, ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        // Reduz a foto antes de enviar (menos dados, envio mais rápido).
        maxWidth: AppConstants.maxImageDimension,
        maxHeight: AppConstants.maxImageDimension,
        imageQuality: AppConstants.imageQuality,
      );
      if (picked != null) onChanged(picked);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível abrir a câmera ou a galeria. '
              'Confira as permissões do app.',
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final picked = image;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (picked == null)
          _EmptyState(
            hasError: errorText != null,
            onTap: () => _chooseSource(context),
          )
        else
          _Preview(
            path: picked.path,
            onChange: () => _chooseSource(context),
            onRemove: () => onChanged(null),
          ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8, left: 4),
            child: Text(
              errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}

/// Caixa tracejada "Upload / Adicionar Foto".
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasError, required this.onTap});

  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = hasError ? scheme.error : scheme.primary;

    return Semantics(
      button: true,
      label: 'Adicionar foto do obstáculo. Obrigatório.',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: CustomPaint(
          painter: _DashedBorderPainter(color: color),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 280),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.upload, size: 64, color: scheme.primary),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Text(
                        'Upload',
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Adicionar Foto',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: scheme.onSurface.withAlpha(170),
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Prévia da foto escolhida + botões "Trocar foto" e "Remover".
class _Preview extends StatelessWidget {
  const _Preview({
    required this.path,
    required this.onChange,
    required this.onRemove,
  });

  final String path;
  final VoidCallback onChange;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
              semanticLabel: 'Foto do obstáculo escolhida',
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(Icons.broken_image_outlined, size: 48),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Largura total + centralizado: o Wrap só ocupa o espaço dos botões;
        // sem o SizedBox, o `alignment` não teria onde centralizar.
        SizedBox(
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: onChange,
                icon: const Icon(Icons.photo_camera),
                label: const Text('Trocar foto'),
              ),
              TextButton.icon(
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remover'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Desenha uma borda tracejada com cantos arredondados (o Flutter não tem
/// isso pronto).
class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});

  final Color color;

  static const double _radius = 16;
  static const double _dash = 12;
  static const double _gap = 8;
  static const double _strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(_radius),
        ),
      );

    // Percorre o contorno e desenha um traço, pula um espaço, e assim por diante.
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}