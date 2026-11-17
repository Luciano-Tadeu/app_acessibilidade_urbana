import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// Campo "Localização*": só mostra as coordenadas, a pessoa não digita nada.
///
/// Tem três estados: buscando, com a posição, ou com erro (e botões para
/// tentar de novo ou abrir os ajustes).
class LocationField extends StatelessWidget {
  const LocationField({
    super.key,
    required this.location,
    required this.isLoading,
    required this.errorMessage,
    required this.onRetry,
    this.onOpenSettings,
    this.settingsLabel,
  });

  final LatLng? location;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback onRetry;

  /// Atalho opcional para os ajustes do aparelho (GPS desligado, etc.).
  final VoidCallback? onOpenSettings;
  final String? settingsLabel;

  String get _text {
    if (isLoading) return 'Obtendo localização...';
    final point = location;
    if (point == null) return 'Localização indisponível';
    return '${point.latitude.toStringAsFixed(6)}, '
        '${point.longitude.toStringAsFixed(6)}';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasValue = !isLoading && location != null;

    Widget? suffix;
    if (isLoading) {
      suffix = const Padding(
        padding: EdgeInsets.all(12),
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      );
    } else if (hasValue) {
      suffix = Icon(Icons.my_location, color: scheme.primary);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Localização: $_text',
          excludeSemantics: true,
          child: InputDecorator(
            decoration: InputDecoration(
              suffixIcon: suffix,
              errorText: errorMessage,
              errorMaxLines: 3,
            ),
            child: Text(
              _text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: hasValue
                        ? scheme.onSurface
                        : scheme.onSurface.withAlpha(170),
                  ),
            ),
          ),
        ),
        if (errorMessage != null)
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
              if (onOpenSettings != null && settingsLabel != null)
                TextButton(
                  onPressed: onOpenSettings,
                  child: Text(settingsLabel!),
                ),
            ],
          ),
      ],
    );
  }
}
