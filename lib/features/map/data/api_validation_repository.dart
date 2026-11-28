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

  @override
  Future<Set<String>> fetchVotedIds() async {
    try {
      // O aparelho é identificado pelo header X-Device-Id (interceptador).
      final response = await _client.dio.get<dynamic>(
        ApiConstants.votedObstacles,
      );
      return _extractIds(response.data);
    } catch (error) {
      throw ApiException.from(error);
    }
  }

  /// Tira os IDs da resposta. Aceita uma lista de textos (["id1", "id2"]),
  /// uma lista de objetos ([{"ocorrencia_id": "..."}]) ou uma dessas listas
  /// dentro de um campo ({"ids": [...]}). Assim, pequenas diferenças no
  /// formato da resposta não quebram o app.
  static Set<String> _extractIds(dynamic data) {
    final items = data is Map
        ? (data['ids'] ?? data['ocorrencias'] ?? data['validacoes'])
        : data;
    if (items is! List) return <String>{};

    final ids = <String>{};
    for (final item in items) {
      if (item is Map) {
        final id = item['ocorrencia_id'] ?? item['id'];
        if (id != null) ids.add(id.toString());
      } else if (item != null) {
        ids.add(item.toString());
      }
    }
    return ids;
  }
}