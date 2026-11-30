import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_routes.dart';
import '../../../../core/theme/text_scale.dart';
import '../controllers/high_contrast_controller.dart';
import '../controllers/text_size_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TextSizeController>();
    final highContrast = context.watch<HighContrastController>();
    final percent = (controller.scale * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Configurações do App')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Tamanho do texto',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Slider(
            value: controller.scale,
            min: AppTextScale.min,
            max: AppTextScale.max,
            divisions: AppTextScale.sliderDivisions,
            label: '$percent%',
            semanticFormatterCallback: (value) =>
                'Tamanho do texto: ${(value * 100).round()} por cento',
            onChanged: controller.setScale,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Text(
              'Assim ficará o texto no aplicativo. '
              'Calçada Quebrada ou Irregular.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: controller.reset,
            child: const Text('Restaurar tamanho padrão'),
          ),
          const SizedBox(height: 16),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: highContrast.enabled,
            onChanged: (value) => highContrast.setEnabled(value),
            secondary: const Icon(Icons.contrast),
            title: const Text('Alto contraste'),
            subtitle: const Text(
              'Reforça as cores e as bordas para facilitar a leitura.',
            ),
          ),
          const Divider(),
          Text(
            'Conta e dados',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Apaga sua conta anônima, os pinos e as validações deste aparelho.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.deleteAccount),
            icon: const Icon(Icons.delete_forever_outlined),
            label: const Text('Excluir conta e dados'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.exitAction,
              side: const BorderSide(color: AppColors.exitAction, width: 2),
              minimumSize: const Size.fromHeight(56),
            ),
          ),
        ],
      ),
    );
  }
}
