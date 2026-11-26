import 'package:latlong2/latlong.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'models/obstacle.dart';
import 'obstacle_repository.dart';

/// Busca os obstáculos na API de verdade (GET /ocorrencias).
///
/// Implementa o MESMO contrato do repositório de teste, então a tela do mapa
/// não precisa saber de onde os dados vêm.
class ApiObstacleRepository implements ObstacleRepository {
  ApiObstacleRepository(this._client);

  final ApiClient _client;

  @override
  Future<List<Obstacle>> fetchNearby({
    required LatLng center,
    required int radiusMeters,
    required int limit,
  }) async {
    try {
      final response = await _client.dio.get<List<dynamic>>(
        ApiConstants.obstacles,
        queryParameters: {
          'lat': center.latitude,
          'lng': center.longitude,
          'raio_m': radiusMeters,
        },
      );

      // A API devolve uma lista JSON: cada item vira um Obstacle. Ela já
      // vem ordenada (mais perto primeiro) e limitada a 300 itens.
      final items = response.data ?? const <dynamic>[];
      return items
          .map((item) => Obstacle.fromJson(item as Map<String, dynamic>))
          .take(limit)
          .toList();
    } catch (error) {
      // Traduz o erro (sem internet, 422, 5xx...) para uma mensagem pronta.
      throw ApiException.from(error);
    }
  }
}