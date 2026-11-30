import 'package:flutter/material.dart';

import '../../../../core/constants/obstacle_category.dart';
import 'filter_bar.dart';

/// Lista que abre embaixo da barra do topo com "Todas as categorias" e as 11
/// categorias. Tocar numa delas escolhe o filtro.
class CategoryFilterList extends StatelessWidget {
  const CategoryFilterList({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// Categoria escolhida. `null` = todas.
  final ObstacleCategory? selected;

  /// Chamado com a categoria tocada (ou `null` para "todas").
  final ValueChanged<ObstacleCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    const categories = ObstacleCategory.values;

    return Material(
      color: scheme.primary,
      elevation: 6,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        // No máximo 60% da altura; passou disso, a lista rola.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.6,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          // +1 porque o primeiro item é "Todas as categorias".
          itemCount: categories.length + 1,
          separatorBuilder: (context, index) => Divider(
            height: 1,
            indent: 16,
            endIndent: 16,
            color: scheme.onPrimary.withAlpha(60),
          ),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _Option(
                icon: Icons.apps,
                label: FilterBar.allCategoriesLabel,
                isSelected: selected == null,
                onTap: () => onSelected(null),
              );
            }
            final category = categories[index - 1];
            return _Option(
              icon: category.icon,
              label: category.label,
              isSelected: category == selected,
              onTap: () => onSelected(category),
            );
          },
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48), // alvo de toque
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, color: scheme.onPrimary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: scheme.onPrimary,
                      fontWeight:
                          isSelected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                ),
                if (isSelected) ...[
                  const SizedBox(width: 12),
                  Icon(Icons.check, color: scheme.secondary),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
