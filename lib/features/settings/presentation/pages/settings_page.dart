import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/text_scale.dart';
import '../controllers/text_size_controller.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TextSizeController>();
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
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: const Text(
              'Assim ficará o texto no aplicativo. '
              'Calçada Quebrada ou Irregular.',
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: controller.reset,
            child: const Text('Restaurar tamanho padrão'),
          ),
        ],
      ),
    );
  }
}
