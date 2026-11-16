/// De onde vêm os "quadradinhos" (tiles) do mapa.
///
/// A chave do CARTO NÃO fica no código nem no Git: ela entra na hora de rodar
/// o app, com `--dart-define-from-file=env.json` (veja o env.example.json).
///
/// - Com chave:  CARTO Voyager (estilo claro, parecido com o Figma).
/// - Sem chave:  OpenStreetMap padrão, para o mapa nunca ficar em branco.
abstract final class MapTiles {
  // Lida em tempo de compilação, a partir do `--dart-define`.
  static const String _cartoKey = String.fromEnvironment('CARTO_KEY');

  static bool get hasCartoKey => _cartoKey.isNotEmpty;

  /// {z} = zoom, {x}/{y} = qual tile, {r} = "@2x" para telas de alta densidade.
  static String get urlTemplate => hasCartoKey
      ? 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png'
          '?key=$_cartoKey'
      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

  /// Só o CARTO tem tiles @2x (o {r} da URL). No OSM padrão, não usar.
  static bool get supportsRetina => hasCartoKey;

  /// Último zoom em que o servidor tem tiles de verdade. Acima disso o
  /// flutter_map só amplia o tile do último nível.
  static int get maxNativeZoom => hasCartoKey ? 18 : 19;

  /// Crédito obrigatório, sempre visível no mapa.
  static String get attribution => hasCartoKey
      ? '© OpenStreetMap contributors © CARTO'
      : '© OpenStreetMap contributors';
}
