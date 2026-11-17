import 'package:latlong2/latlong.dart';

import '../../../../core/constants/obstacle_category.dart';

/// Um obstáculo registrado por alguém e mostrado como pino no mapa.
class Obstacle {
  const Obstacle({
    required this.id,
    required this.category,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.photoUrl,
  });

  final String id;
  final ObstacleCategory category;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  /// Pode ser nulo nos dados de teste. Na API real sempre haverá foto.
  final String? photoUrl;

  /// Latitude + longitude juntas, no formato que o mapa entende.
  LatLng get position => LatLng(latitude, longitude);

  /// Converte o JSON da API em [Obstacle].
  ///
  /// ATENÇÃO: os nomes dos campos abaixo são um palpite. Alinhe com o
  /// backend (FastAPI) quando o endpoint existir.
  factory Obstacle.fromJson(Map<String, dynamic> json) {
    return Obstacle(
      id: json['id'].toString(),
      category: ObstacleCategory.fromApiValue(json['category'] as String?) ??
          ObstacleCategory.other,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      photoUrl: json['photo_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
