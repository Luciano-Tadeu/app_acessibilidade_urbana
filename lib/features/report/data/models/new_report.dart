import '../../../../core/constants/obstacle_category.dart';

/// O que a pessoa preenche no formulário e enviamos para registrar um
/// obstáculo novo.
class NewReport {
  const NewReport({
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.photoPath,
  });

  final double latitude;
  final double longitude;
  final ObstacleCategory category;

  /// Caminho da foto no aparelho (já reduzida pelo image_picker).
  final String photoPath;
}
