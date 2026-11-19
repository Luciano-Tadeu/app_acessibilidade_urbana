import '../../../core/network/api_exception.dart';
import '../../map/data/mock_obstacle_repository.dart';
import '../../map/data/models/obstacle.dart';
import 'models/new_report.dart';
import 'report_repository.dart';

/// Faz de conta: não envia nada para lugar nenhum, só simula uma resposta.
class MockReportRepository implements ReportRepository {
  /// Mude para `true` para testar a mensagem de limite de envios.
  static const bool simulateRateLimit = false;

  @override
  Future<Obstacle> submit(NewReport report) async {
    // Simula o tempo de envio.
    await Future<void>.delayed(const Duration(seconds: 1));

    if (simulateRateLimit) {
      throw const ApiException(
        ApiErrorType.rateLimited,
        'Você atingiu o limite de envios deste dispositivo. '
        'Tente novamente mais tarde.',
        statusCode: 429,
      );
    }

    final obstacle = Obstacle(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      category: report.category,
      latitude: report.latitude,
      longitude: report.longitude,
      createdAt: DateTime.now(),
      // Sem URL: a foto só existe no aparelho. Na API real virá uma URL.
    );

    // Grava no "banco" de faz de conta: o mapa vai encontrá-lo na próxima
    // busca, como encontraria um obstáculo vindo do servidor.
    MockObstacleStore.items.add(obstacle);
    return obstacle;
  }
}