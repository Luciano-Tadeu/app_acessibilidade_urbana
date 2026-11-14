/// Configuração da API FastAPI.
///
/// Troque a URL sem mexer no código:
///   flutter run --dart-define=API_BASE_URL=https://seu-servidor
///
/// 10.0.2.2 é o "localhost" do computador visto pelo emulador Android.
///
/// ATENÇÃO: os caminhos abaixo são um palpite. Alinhe com o backend.
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Header que identifica o dispositivo (hash SHA-256 do device_id).
  static const String deviceHashHeader = 'X-Device-Hash';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 30); // upload de foto

  // Endpoints
  static const String obstacles = '/obstacles';
  static String obstacleById(String id) => '/obstacles/$id';
  static String obstacleVote(String id) => '/obstacles/$id/vote';
}
