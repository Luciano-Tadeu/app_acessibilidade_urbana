import 'package:flutter/material.dart';

import '../../../../core/constants/obstacle_category.dart';

/// Barra do topo: botão de menu + barra de filtro por categoria.
///
/// Widget "burro": só desenha e avisa por callbacks. Quem guarda o filtro
/// escolhido e abre a lista é a tela do mapa.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.selectedCategory,
    required this.isOpen,
    required this.onMenuTap,
    required this.onFilterTap,
  });

  /// Categoria escolhida. `null` = todas.
  final ObstacleCategory? selectedCategory;

  /// A lista de categorias está aberta?
  final bool isOpen;

  final VoidCallback onMenuTap;
  final VoidCallback onFilterTap;

  static const String allCategoriesLabel = 'Todas as categorias';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = selectedCategory?.label ?? allCategoriesLabel;
    final icon = selectedCategory?.icon ?? Icons.apps;

    return Row(
      children: [
        // --- Botão de menu ---
        Material(
          color: scheme.primary,
          elevation: 3,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: IconButton(
            tooltip: 'Abrir menu',
            onPressed: onMenuTap,
            color: scheme.onPrimary,
            iconSize: 28,
            style: IconButton.styleFrom(fixedSize: const Size(56, 56)),
            icon: const Icon(Icons.menu),
          ),
        ),
        const SizedBox(width: 12),

        // --- Barra de filtro: mostra a categoria escolhida ---
        Expanded(
          child: Material(
            color: scheme.primary,
            elevation: 3,
            borderRadius: BorderRadius.circular(28),
            clipBehavior: Clip.antiAlias,
            child: Semantics(
              button: true,
              label: 'Filtrar por categoria. Selecionado: $label',
              excludeSemantics: true,
              onTap: onFilterTap,
              child: InkWell(
                onTap: onFilterTap,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 16),
                    child: Row(
                      children: [
                        Icon(icon, color: scheme.onPrimary, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: scheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(
                          isOpen ? Icons.close : Icons.tune,
                          color: scheme.onPrimary,
                          size: 28,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
