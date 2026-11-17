import 'package:latlong2/latlong.dart';

import 'models/obstacle.dart';

/// Contrato: "de onde vêm os obstáculos".
///
/// A tela só conhece esta classe abstrata. Hoje quem a implementa são dados
/// de teste ([MockObstacleRepository]); depois será a API. Trocar um pelo
/// outro não exige mexer na tela.
abstract class ObstacleRepository {
  /// Obstáculos ao redor de [center], dentro de [radiusMeters] metros.
  Future<List<Obstacle>> fetchNearby({
    required LatLng center,
    required int radiusMeters,
  });
}
