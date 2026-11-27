import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../data/models/obstacle.dart';

/// Quem pode responder "Ainda está aí?" sobre um pino.
enum VoteAccess {
  /// Pode responder: a seção de voto aparece.
  canVote,

  /// Registrou este pino: não responde sobre o próprio obstáculo.
  isAuthor,

  /// Já respondeu: a seção de voto some.
  alreadyVoted,
}

/// Conteúdo do painel de detalhes de um obstáculo (PIN CARD do Figma).
///
/// Este widget desenha só o CONTEÚDO. A "casca" (fundo branco, cantos
/// arredondados, alça no topo e o arrastar para baixo para fechar) vem do
/// `showBottomSheet` do Flutter, chamado na tela do mapa.
///
/// É um widget "burro": recebe o obstáculo e avisa por callbacks o que a
/// pessoa fez. Quem decide o que fazer é a tela do mapa.
class PinBottomSheet extends StatelessWidget {
  const PinBottomSheet({
    super.key,
    required this.obstacle,
    required this.onClose,
    required this.onStillThere,
    required this.onNotThere,
    this.isVoting = false,
    this.voteAccess = VoteAccess.canVote,
    this.bottomInset = 0,
  });

  final Obstacle obstacle;
  final VoidCallback onClose;
  final VoidCallback onStillThere; // "Ainda está"
  final VoidCallback onNotThere; // "Não está mais"

  /// `true` enquanto o voto está sendo enviado: desliga os botões e mostra
  /// uma barra de progresso.
  final bool isVoting;

  /// Define se a seção de voto aparece (veja [VoteAccess]).
  final VoteAccess voteAccess;

  /// Espaço que a barra de navegação do Android ocupa embaixo. É somado ao
  /// fim do conteúdo para os botões não ficarem atrás dos botões do sistema.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final muted = scheme.onSurface.withAlpha(170);

    // Com a fonte bem ampliada, os botões e as coordenadas não cabem lado a
    // lado: passamos a empilhá-los.
    final isLargeText = MediaQuery.textScalerOf(context).scale(1.0) > 1.3;

    // O SingleChildScrollView faz o conteúdo rolar se a fonte for enorme.
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ObstaclePhoto(obstacle: obstacle, onClose: onClose),
          const SizedBox(height: 16),

          Text(
            'CATEGORIA',
            style: textTheme.labelMedium?.copyWith(
              color: muted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            obstacle.category.label,
            style: textTheme.headlineSmall?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),

          _InfoCard(obstacle: obstacle, stackCoords: isLargeText),
          const SizedBox(height: 16),

          // Seção de voto: só para quem pode responder.
          if (voteAccess == VoteAccess.canVote) ...[
            // O SizedBox dá ao texto a largura TODA. Sem ele, o texto teria só
            // a largura das próprias letras (a coluna alinha tudo à esquerda)
            // e o `textAlign: center` não teria onde centralizar.
            SizedBox(
              width: double.infinity,
              child: Text(
                'Este obstáculo ainda está aí?',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ),
            const SizedBox(height: 12),
            if (isVoting) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 12),
            ],
            _VoteButtons(
              stacked: isLargeText,
              isVoting: isVoting,
              onStillThere: onStillThere,
              onNotThere: onNotThere,
            ),
          ] else
            // Sem voto: uma frase curta explica por quê. Para tirá-la, apague
            // este SizedBox (deixando só o `else` sem nada).
            SizedBox(
              width: double.infinity,
              child: Text(
                voteAccess == VoteAccess.isAuthor
                    ? 'Você registrou este obstáculo.'
                    : 'Você já respondeu sobre este obstáculo.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(color: muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Foto + seta de voltar + selo "OBSTÁCULO".
class _ObstaclePhoto extends StatelessWidget {
  const _ObstaclePhoto({required this.obstacle, required this.onClose});

  final Obstacle obstacle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildImage(),
            Positioned(
              top: 8,
              left: 8,
              child: Material(
                color: Colors.white,
                shape: const CircleBorder(),
                elevation: 2,
                child: IconButton(
                  tooltip: 'Fechar detalhes',
                  color: scheme.primary,
                  onPressed: onClose,
                  icon: const Icon(Icons.arrow_back),
                ),
              ),
            ),
            const Positioned(left: 12, bottom: 12, child: _ObstacleBadge()),
          ],
        ),
      ),
    );
  }

  Widget _buildImage() {
    final url = obstacle.photoUrl;
    if (url == null || url.isEmpty) return const _PhotoPlaceholder();

    return Image.network(
      url,
      fit: BoxFit.cover,
      semanticLabel: 'Foto do obstáculo: ${obstacle.category.label}',
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CircularProgressIndicator()),
      errorBuilder: (context, error, stackTrace) => const _PhotoPlaceholder(),
    );
  }
}

/// Mostrado quando o obstáculo não tem foto (ou ela não carregou).
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: scheme.primary.withAlpha(25),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 48,
              color: scheme.primary,
            ),
            const SizedBox(height: 8),
            Text('Sem foto', style: TextStyle(color: scheme.primary)),
          ],
        ),
      ),
    );
  }
}

/// Selo azul "OBSTÁCULO" com o cone laranja.
class _ObstacleBadge extends StatelessWidget {
  const _ObstacleBadge();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset('assets/images/cone_icon.svg', width: 18, height: 18),
          const SizedBox(width: 6),
          const Text(
            'OBSTÁCULO',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cartão com a data do registro e as coordenadas.
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.obstacle, required this.stackCoords});

  final Obstacle obstacle;

  /// `true` = latitude e longitude uma embaixo da outra (fonte grande).
  final bool stackCoords;

  void _copyCoordinates(BuildContext context, String lat, String lng) {
    Clipboard.setData(ClipboardData(text: '$lat, $lng'));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Coordenadas copiadas')));
  }

  @override
  Widget build(BuildContext context) {
    final lat = obstacle.latitude.toStringAsFixed(6);
    final lng = obstacle.longitude.toStringAsFixed(6);

    final latWidget = _LabeledValue(label: 'LATITUDE', value: lat);
    final lngWidget = _LabeledValue(label: 'LONGITUDE', value: lng);

    final Widget coords = stackCoords
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [latWidget, const SizedBox(height: 8), lngWidget],
          )
        : IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: latWidget),
                const VerticalDivider(width: 24, thickness: 1),
                Expanded(child: lngWidget),
              ],
            ),
          );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor, width: 2),
      ),
      child: Column(
        children: [
          // Data e hora
          Row(
            children: [
              const _CircleIcon(Icons.calendar_month),
              const SizedBox(width: 12),
              Expanded(
                child: _LabeledValue(
                  label: 'REPORTADO EM',
                  value: DateFormatter.dateTime(obstacle.createdAt),
                ),
              ),
            ],
          ),
          const Divider(height: 24),

          // Coordenadas + botão de copiar
          Row(
            children: [
              const _CircleIcon(Icons.location_on),
              const SizedBox(width: 12),
              Expanded(child: coords),
              IconButton(
                tooltip: 'Copiar coordenadas',
                onPressed: () => _copyCoordinates(context, lat, lng),
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Círculo azul-marinho com ícone laranja.
class _CircleIcon extends StatelessWidget {
  const _CircleIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(color: scheme.primary, shape: BoxShape.circle),
      child: Icon(icon, color: scheme.secondary, size: 24),
    );
  }
}

/// Rótulo pequeno em cima, valor em destaque embaixo.
class _LabeledValue extends StatelessWidget {
  const _LabeledValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: scheme.onSurface.withAlpha(170),
            letterSpacing: 0.5,
          ),
        ),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

/// "Não está mais" (contorno) e "Ainda está" (azul, com check laranja).
class _VoteButtons extends StatelessWidget {
  const _VoteButtons({
    required this.stacked,
    required this.isVoting,
    required this.onStillThere,
    required this.onNotThere,
  });

  final bool stacked;
  final bool isVoting;
  final VoidCallback onStillThere;
  final VoidCallback onNotThere;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final notThere = OutlinedButton.icon(
      onPressed: isVoting ? null : onNotThere,
      icon: const Icon(Icons.close),
      label: const Text('Não está mais', textAlign: TextAlign.center),
    );
    final stillThere = ElevatedButton.icon(
      onPressed: isVoting ? null : onStillThere,
      icon: Icon(Icons.check, color: scheme.secondary),
      label: const Text('Ainda está', textAlign: TextAlign.center),
    );

    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [stillThere, const SizedBox(height: 12), notThere],
      );
    }

    return Row(
      children: [
        Expanded(child: notThere),
        const SizedBox(width: 12),
        Expanded(child: stillThere),
      ],
    );
  }
}