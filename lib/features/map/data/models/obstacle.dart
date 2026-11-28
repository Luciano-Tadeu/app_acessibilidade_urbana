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
    this.deviceHash,
    this.mine,
  });

  final String id;
  final ObstacleCategory category;
  final double latitude;
  final double longitude;
  final DateTime createdAt;

  /// Pode ser nulo nos dados de teste. Na API real sempre haverá foto.
  final String? photoUrl;

  /// Hash (SHA-256) do aparelho que CRIOU o pino. Vem da API (`device_hash`).
  /// A tela o compara com o hash deste aparelho para saber se o pino é dele.
  final String? deviceHash;

  /// Se a API disser diretamente que o pino é deste aparelho (`mine`), vale
  /// o que ela disser. Hoje a API não manda esse campo: fica nulo.
  final bool? mine;

  /// Latitude + longitude juntas, no formato que o mapa entende.
  LatLng get position => LatLng(latitude, longitude);

  /// Converte o JSON da API em [Obstacle].
  ///
  /// Os nomes dos campos são os do README do backend (FastAPI).
  factory Obstacle.fromJson(Map<String, dynamic> json) {
    return Obstacle(
      id: json['id'].toString(),
      category: ObstacleCategory.fromApiValue(json['category'] as String?) ??
          ObstacleCategory.other,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      photoUrl: json['photo_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      deviceHash: json['device_hash'] as String?,
      mine: json['mine'] as bool?,
    );
  }
}