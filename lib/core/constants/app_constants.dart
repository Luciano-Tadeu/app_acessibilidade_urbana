/// Constantes gerais do app (mapa, imagens, tempo real).
abstract final class AppConstants {
  static const String appName = 'UrbInclusiva';

  // Mapa: centro de Cuiabá, usado só se o GPS for negado ou indisponível.
  static const double fallbackLat = -15.6014;
  static const double fallbackLng = -56.0979;
  static const double defaultZoom = 16;

  /// Lado (em pixels lógicos) de cada tile do mapa. Serve para calcular o
  /// zoom mínimo em que o mundo ainda cobre a tela sem repetir o mapa.
  static const double tileSize = 256;

  /// Limites do mundo Web Mercator. A câmera é presa a eles para o mapa não
  /// repetir o planeta ao lado quando a pessoa afasta demais o zoom.
  static const double worldMinLatitude = -85.05112878;
  static const double worldMaxLatitude = 85.05112878;
  static const double worldMinLongitude = -180;
  static const double worldMaxLongitude = 180;

  /// Raio (em metros) das ocorrências buscadas ao redor do usuário.
  static const int nearbyRadiusMeters = 1500;

  /// Intervalo do polling do mapa ("tempo real").
  static const Duration mapRefreshInterval = Duration(seconds: 15);

  /// Tempo mínimo da Splash.
  static const Duration splashDuration = Duration(milliseconds: 1200);

  // Foto da ocorrência: reduz o tamanho antes de enviar (multipart).
  static const double maxImageDimension = 1600;
  static const int imageQuality = 80;

  /// Pedimos uma área 1,5x maior que a visível, para não pedir de novo a
  /// cada arrastadinha.
  static const double loadBufferFactor = 1.5;

  /// Só renderizamos pinos até este fator do raio visível.
  static const double renderBufferFactor = 1.1;

  /// Mantemos no cache pinos até este fator do raio visível.
  static const double cacheBufferFactor = 2.5;

  /// Raio mínimo de retenção do cache (metros).
  static const double minCacheRadiusMeters = 2000;

  /// Teto de pinos mantidos no cache (os mais próximos ficam).
  static const int maxCachedPins = 1500;

  /// Distância mínima (fração do raio visível) para refazer a busca.
  static const double refetchMoveFactor = 0.25;

  /// Teto da distância que ainda evita nova busca (metros).
  static const double maxRefetchMoveMeters = 1000;

  /// Quanto esperamos o mapa parar de mexer antes de buscar.
  static const Duration cameraSettleDelay = Duration(milliseconds: 500);

  /// Máximo de pinos pedidos ao servidor (e desenhados) de uma vez.
  static const int maxPinsOnMap = 300;
}
