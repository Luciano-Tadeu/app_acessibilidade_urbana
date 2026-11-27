/// A resposta da API a um voto de "Ainda está aí?".
class VoteResult {
  const VoteResult({
    required this.obstacleId,
    required this.stillExists,
    required this.obstacleActive,
  });

  final String obstacleId;

  /// O voto que acabamos de enviar.
  final bool stillExists;

  /// `false` = este voto fez o pino SAIR do mapa (2 aparelhos diferentes
  /// disseram "não está mais").
  final bool obstacleActive;

  /// Converte o JSON da API. Os nomes dos campos são os do README do backend.
  factory VoteResult.fromJson(Map<String, dynamic> json) {
    return VoteResult(
      obstacleId: json['ocorrencia_id'].toString(),
      stillExists: json['still_exists'] as bool,
      obstacleActive: json['ocorrencia_ativa'] as bool,
    );
  }
}
