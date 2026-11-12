import 'package:flutter/material.dart';

class CustomSearchBar extends StatelessWidget {
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterPressed;

  const CustomSearchBar({
    super.key,
    this.onSubmitted,
    this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      label: "Painel de busca de rotas acessíveis. Digite seu destino.",
      child: Container(
        height: 56, // Tamanho de 56dp confortável para toque e visualização
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.outline,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const SizedBox(width: 16),
            Icon(
              Icons.search,
              color: colorScheme.primary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Semantics(
                textField: true,
                label: "Digite um endereço de destino para buscar uma rota segura",
                child: TextField(
                  onSubmitted: onSubmitted,
                  decoration: InputDecoration(
                    hintText: "Para onde deseja ir?",
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  style: textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(width: 8),
            VerticalDivider(
              color: colorScheme.outline,
              width: 1,
              indent: 14,
              endIndent: 14,
            ),
            const SizedBox(width: 8),
            Semantics(
              button: true,
              label: "Filtros de acessibilidade da rota",
              child: SizedBox(
                width: 48,
                height: 48, // Área de toque de 48dp garantida
                child: IconButton(
                  icon: Icon(
                    Icons.tune,
                    color: colorScheme.primary,
                  ),
                  onPressed: onFilterPressed,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
