import 'models/vote_result.dart';

/// Contrato: "como enviar um voto de Ainda está aí?".
///
/// A tela só conhece esta classe abstrata; quem a implementa de verdade é o
/// [ApiValidationRepository].
abstract class ValidationRepository {
  /// Envia o voto do aparelho sobre um obstáculo.
  ///
  /// Pode lançar `ApiException`: o autor não pode votar no próprio pino
  /// (403), o obstáculo pode já ter sido removido (404), etc.
  Future<VoteResult> vote({
    required String obstacleId,
    required bool stillExists,
  });

  /// Os IDs de TODOS os obstáculos em que este aparelho já votou
  /// (GET /ocorrencias/validacoes).
  Future<Set<String>> fetchVotedIds();
}