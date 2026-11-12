import 'package:flutter/material.dart';
import '../models/occurrence_model.dart';

class OccurrenceCard extends StatelessWidget {
  final OccurrenceModel occurrence;
  final bool hasConfirmed;
  final VoidCallback onValidate;

  const OccurrenceCard({
    super.key,
    required this.occurrence,
    required this.hasConfirmed,
    required this.onValidate,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    IconData getIconForType(String type) {
      switch (type) {
        case 'buraco':
          return Icons.warning_amber_rounded;
        case 'calcada_irregular':
          return Icons.texture_outlined;
        case 'rampa_inexistente':
          return Icons.accessible_forward_outlined;
        default:
          return Icons.block_flipped;
      }
    }

    String getTypeLabel(String type) {
      switch (type) {
        case 'buraco':
          return 'Calçada danificada / Buraco';
        case 'calcada_irregular':
          return 'Calçada irregular';
        case 'rampa_inexistente':
          return 'Sem rampa ou rampa obstruída';
        default:
          return 'Obstáculo na via';
      }
    }

    return Semantics(
      label: "Alerta de obstáculo. Tipo: ${getTypeLabel(occurrence.type)}. Detalhes: ${occurrence.title}. "
          "Possui ${occurrence.confirmations} confirmações na região. "
          "${hasConfirmed ? 'Confirmado por você' : 'Toque no botão de ação para confirmar este alerta.'}",
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 16.0),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outline,
            width: 1.5,
          ),
        ),
        color: colorScheme.surface,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Ícone de alto contraste do obstáculo
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  getIconForType(occurrence.type),
                  color: colorScheme.secondary,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              
              // Informações do alerta
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      occurrence.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 16,
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          "${occurrence.confirmations} cidadãos confirmaram",
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              
              // Botão de Confirmação Silenciosa (Ação rápida)
              Semantics(
                button: true,
                label: hasConfirmed
                    ? "Remover minha confirmação para este alerta"
                    : "Confirmar a existência deste alerta",
                child: SizedBox(
                  height: 48, // Tamanho mínimo de toque 48dp
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: hasConfirmed 
                          ? colorScheme.outline 
                          : colorScheme.primary,
                      foregroundColor: hasConfirmed 
                          ? colorScheme.onSurface 
                          : colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onPressed: onValidate,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasConfirmed ? Icons.check_circle : Icons.add_circle_outline,
                          size: 18,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          hasConfirmed ? "Validado" : "Validar",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
