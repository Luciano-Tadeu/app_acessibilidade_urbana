import 'package:latlong2/latlong.dart';

import '../../../core/constants/obstacle_category.dart';
import 'models/obstacle.dart';
import 'obstacle_repository.dart';

/// "Banco de dados" de faz de conta, guardado na memória (some quando o app
/// fecha). O formulário de registro também grava aqui, então um obstáculo
/// novo aparece no mapa como apareceria vindo do servidor.
abstract final class MockObstacleStore {
  static final List<Obstacle> items = _seed();

  static List<Obstacle> _seed() {
    final now = DateTime.now();
    return [
      // Perto da UFMT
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

      // Mais longe (alguns km): servem para testar o raio ao arrastar o mapa.
      Obstacle(
        id: '6',
        category: ObstacleCategory.brokenSidewalk,
        latitude: -15.5990,
        longitude: -56.0960,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Obstacle(
        id: '7',
        category: ObstacleCategory.missingRamp,
        latitude: -15.6380,
        longitude: -56.0990,
        createdAt: now.subtract(const Duration(days: 4)),
      ),
      Obstacle(
        id: '8',
        category: ObstacleCategory.roadWork,
        latitude: -15.5700,
        longitude: -56.0800,
        createdAt: now.subtract(const Duration(hours: 12)),
      ),
    ];
  }
}

/// Faz de conta do servidor: filtra a lista em memória pelo raio.
/// A API real fará o mesmo no PostGIS.
class MockObstacleRepository implements ObstacleRepository {
  @override
  Future<List<Obstacle>> fetchNearby({
    required LatLng center,
    required int radiusMeters,
    required int limit,
  }) async {
    // Simula o tempo de uma chamada de rede.
    await Future<void>.delayed(const Duration(milliseconds: 300));

    const distance = Distance();
    double metersTo(Obstacle o) =>
        distance.as(LengthUnit.Meter, center, o.position);

    final inside = MockObstacleStore.items
        .where((o) => metersTo(o) <= radiusMeters)
        .toList()
      ..sort((a, b) => metersTo(a).compareTo(metersTo(b))); // mais perto antes

    return inside.take(limit).toList();
  }
}