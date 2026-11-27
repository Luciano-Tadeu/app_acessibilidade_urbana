import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'models/vote_result.dart';
import 'validation_repository.dart';

/// Envia o voto para a API: POST /ocorrencias/{id}/validacoes.
///
/// O aparelho é identificado pelo header X-Device-Id, que o interceptador
/// do ApiClient já anexa. Cada aparelho tem um voto por ocorrência: votar de
/// novo troca o voto anterior.
class ApiValidationRepository implements ValidationRepository {
  ApiValidationRepository(this._client);

  final ApiClient _client;

  @override
  Future<VoteResult> vote({
    required String obstacleId,
    required bool stillExists,
  }) async {
    try {
      final response = await _client.dio.post<Map<String, dynamic>>(
        ApiConstants.obstacleVote(obstacleId),
        data: {'still_exists': stillExists},
      );

      final data = response.data;
      if (data == null) {
        throw const ApiException(
          ApiErrorType.unknown,
          'O servidor não confirmou o seu voto.',
        );
      }
      return VoteResult.fromJson(data);
    } on DioException catch (error) {
      // Neste endpoint, 403 significa uma coisa só: o autor do pino tentou
      // votar nele. Uma mensagem específica explica melhor que a genérica.
      if (error.response?.statusCode == 403) {
        throw const ApiException(
          ApiErrorType.forbidden,
          'Você não pode responder sobre um obstáculo que você mesmo registrou.',
          statusCode: 403,
        );
      }
      throw ApiException.from(error);
    } catch (error) {
      throw ApiException.from(error);
    }
  }
}
