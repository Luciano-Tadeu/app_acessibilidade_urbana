/// Limites do escalonamento de fonte ("Tamanho do texto" nas configurações).
///
/// 1.0 = tamanho normal. O fator é multiplicado pela configuração de fonte
/// do próprio sistema, então quem já aumentou o texto no celular continua
/// sendo respeitado.
abstract final class AppTextScale {
  static const double min = 0.85;
  static const double max = 1.6;
  static const double defaultScale = 1.0;

  /// Passos do slider: 0.85, 1.0, 1.15 ... 1.6
  static const int sliderDivisions = 5;
}
