import 'package:latlong2/latlong.dart';

import 'models/obstacle.dart';

/// Contrato: "de onde vêm os obstáculos".
///
/// A tela só conhece esta classe abstrata. Hoje quem a implementa são dados
/// de teste ([MockObstacleRepository]); depois será a API. Trocar um pelo
/// outro não exige mexer na tela.
abstract class ObstacleRepository {
  /// Os obstáculos num círculo: ao redor de [center], até [radiusMeters]
  /// metros, no máximo [limit] deles (os mais próximos do centro primeiro).
  ///
  /// Quem filtra por área é o SERVIDOR (no PostGIS). O app nunca baixa tudo.
  Future<List<Obstacle>> fetchNearby({
    required LatLng center,
    required int radiusMeters,
    required int limit,
  });
}