/// Constantes gerais do app (mapa, imagens, tempo real).
abstract final class AppConstants {
  static const String appName = 'UrbInclusiva';

  // Mapa: centro de Cuiabá, usado só se o GPS for negado ou indisponível.
  static const double fallbackLat = -15.6014;
  static const double fallbackLng = -56.0979;
  static const double defaultZoom = 16;
  static const double minZoom = 14;
  static const double maxZoom = 19;

  /// Raio (em metros) das ocorrências buscadas ao redor do usuário.
  static const int nearbyRadiusMeters = 1500;

  /// Intervalo do polling do mapa ("tempo real").
  static const Duration mapRefreshInterval = Duration(seconds: 15);

  /// Tempo mínimo da Splash.
  static const Duration splashDuration = Duration(milliseconds: 1200);

  // Foto da ocorrência: reduz o tamanho antes de enviar (multipart).
  static const double maxImageDimension = 1600;
  static const int imageQuality = 80;

  /// Maior raio (em metros) que pedimos ao servidor de uma vez.
  static const int maxLoadRadiusMeters = 8000;

  /// Pedimos uma área 1,5x maior que a visível, para não pedir de novo a
  /// cada arrastadinha.
  static const double loadBufferFactor = 1.5;

  /// Quanto esperamos o mapa parar de mexer antes de buscar.
  static const Duration cameraSettleDelay = Duration(milliseconds: 500);

  /// Máximo de pinos pedidos ao servidor (e desenhados) de uma vez.
  static const int maxPinsOnMap = 300;
}
