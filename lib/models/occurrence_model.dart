class OccurrenceModel {
  final String id;
  final String deviceIdCreator;
  final String title;
  final String type; // 'buraco', 'calcada_irregular', 'rampa_inexistente', etc.
  final double latitude;
  final double longitude;
  final int confirmations;
  final List<String> confirmedByDeviceIds;

  OccurrenceModel({
    required this.id,
    required this.deviceIdCreator,
    required this.title,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.confirmations,
    required this.confirmedByDeviceIds,
  });

  factory OccurrenceModel.fromJson(Map<String, dynamic> json) {
    return OccurrenceModel(
      id: json['id'] ?? '',
      deviceIdCreator: json['deviceIdCreator'] ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      confirmations: json['confirmations'] ?? 0,
      confirmedByDeviceIds: List<String>.from(json['confirmedByDeviceIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deviceIdCreator': deviceIdCreator,
      'title': title,
      'type': type,
      'latitude': latitude,
      'longitude': longitude,
      'confirmations': confirmations,
      'confirmedByDeviceIds': confirmedByDeviceIds,
    };
  }

  OccurrenceModel copyWith({
    String? id,
    String? deviceIdCreator,
    String? title,
    String? type,
    double? latitude,
    double? longitude,
    int? confirmations,
    List<String>? confirmedByDeviceIds,
  }) {
    return OccurrenceModel(
      id: id ?? this.id,
      deviceIdCreator: deviceIdCreator ?? this.deviceIdCreator,
      title: title ?? this.title,
      type: type ?? this.type,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      confirmations: confirmations ?? this.confirmations,
      confirmedByDeviceIds: confirmedByDeviceIds ?? this.confirmedByDeviceIds,
    );
  }
}
