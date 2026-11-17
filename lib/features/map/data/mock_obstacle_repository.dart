import 'package:latlong2/latlong.dart';

import '../../../core/constants/obstacle_category.dart';
import 'models/obstacle.dart';
import 'obstacle_repository.dart';

/// Dados de teste: 5 obstáculos perto da UFMT, sem precisar do backend.
class MockObstacleRepository implements ObstacleRepository {
  @override
  Future<List<Obstacle>> fetchNearby({
    required LatLng center,
    required int radiusMeters,
  }) async {
    // Simula o tempo de uma chamada de rede.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    final now = DateTime.now();
    return [
      Obstacle(
        id: '1',
        category: ObstacleCategory.badRamp,
        latitude: -15.60892,
        longitude: -56.06741,
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Obstacle(
        id: '2',
        category: ObstacleCategory.tactileFloor,
        latitude: -15.6102,
        longitude: -56.0652,
        createdAt: now.subtract(const Duration(days: 3)),
      ),
      Obstacle(
        id: '3',
        category: ObstacleCategory.highStep,
        latitude: -15.6075,
        longitude: -56.0660,
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      Obstacle(
        id: '4',
        category: ObstacleCategory.temporaryBlock,
        latitude: -15.6112,
        longitude: -56.0690,
        createdAt: now.subtract(const Duration(days: 7)),
      ),
      Obstacle(
        id: '5',
        category: ObstacleCategory.dangerousGrate,
        latitude: -15.6058,
        longitude: -56.0645,
        createdAt: now.subtract(const Duration(minutes: 40)),
      ),
    ];
  }
}
