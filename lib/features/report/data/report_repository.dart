import '../../map/data/models/obstacle.dart';
import 'models/new_report.dart';

/// Contrato: "como enviar um registro novo".
///
/// Igual ao repositório de obstáculos do mapa: a tela só conhece esta classe
/// abstrata. Hoje quem a implementa é o [MockReportRepository]; depois será
/// um repositório que envia foto + coordenadas + categoria (multipart) à API.
abstract class ReportRepository {
  /// Envia o registro e devolve o obstáculo criado.
  ///
  /// Pode lançar `ApiException` (ex.: limite de envios por dispositivo).
  Future<Obstacle> submit(NewReport report);
}