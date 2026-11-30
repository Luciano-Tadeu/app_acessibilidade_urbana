/// Configuração da API FastAPI (veja o README do backend).
///
/// O endereço NÃO fica no código: vem do `env.json`, o mesmo arquivo da chave
/// do CARTO, lido por `--dart-define-from-file=env.json`:
///
///   { "CARTO_KEY": "...", "API_BASE_URL": "https://seu-dominio.ngrok-free.app" }
///
/// Se o `API_BASE_URL` faltar, vale o endereço abaixo: 10.0.2.2 é o
/// "localhost" do computador visto pelo emulador Android (e é http, que o
/// Android bloqueia por padrão fora do emulador).
abstract final class ApiConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  /// Header que identifica o aparelho. O app manda o ID do aparelho como
  /// está; quem aplica o hash (SHA-256) antes de gravar é o backend.
  static const String deviceIdHeader = 'X-Device-Id';

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);
  static const Duration sendTimeout = Duration(seconds: 30); // upload de foto
  static const String votedObstacles = '/ocorrencias/validacoes';

  // Endpoints (conforme o README do backend)
  static const String health = '/saude/banco';
  static const String photos = '/fotos';
  static const String obstacles = '/ocorrencias';
  static const String account = '/conta';
  static String obstacleVote(String id) => '/ocorrencias/$id/validacoes';
  static const String webSocketPath = '/ws';

  /// Endereço do WebSocket: o mesmo da API, trocando https por wss.
  static String get webSocketUrl {
    final uri = Uri.parse(baseUrl);
    final scheme = uri.scheme == 'https' ? 'wss' : 'ws';
    return uri.replace(scheme: scheme, path: webSocketPath).toString();
  }
}
