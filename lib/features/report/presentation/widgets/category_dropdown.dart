import 'package:flutter/material.dart';

import '../../../../core/constants/obstacle_category.dart';

/// Menu suspenso com as 11 categorias (lista fechada).
class CategoryDropdown extends StatelessWidget {
  const CategoryDropdown({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final ObstacleCategory? value;
  final ValueChanged<ObstacleCategory?> onChanged;

  /// Mensagem de erro (ex.: "Escolha uma categoria"). `null` = sem erro.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    // O InputDecorator desenha a borda e a mensagem de erro no mesmo estilo
    // dos outros campos do formulário.
    return InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(errorText: errorText),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<ObstacleCategory>(
          value: value,
          isExpanded: true,
          hint: const Text('Selecione'),
          // null = cada item tem a altura que o texto precisar (rótulos
          // longos quebram em duas linhas em vez de serem cortados).
          itemHeight: null,
          menuMaxHeight: MediaQuery.sizeOf(context).height * 0.6,
          onChanged: onChanged,
          items: [
            for (final category in ObstacleCategory.values)
              DropdownMenuItem<ObstacleCategory>(
                value: category,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(category.label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
