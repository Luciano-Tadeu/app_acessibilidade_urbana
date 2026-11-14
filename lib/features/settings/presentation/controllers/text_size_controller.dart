import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/theme/text_scale.dart';

/// Estado global do "Tamanho do texto".
///
/// O `main.dart` observa o [scale] e reaplica o `MediaQuery`, então toda
/// mudança aqui se reflete no app inteiro na hora.
class TextSizeController extends ChangeNotifier {
  static const String _prefsKey = 'text_scale';

  double _scale = AppTextScale.defaultScale;

  double get scale => _scale;

  /// Lê o valor salvo. Chamado no `main()` antes do `runApp`.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(_prefsKey);
      if (saved != null) {
        _scale = saved.clamp(AppTextScale.min, AppTextScale.max).toDouble();
      }
    } catch (_) {
      // Sem preferência salva: segue com o tamanho padrão.
    }
  }

  Future<void> setScale(double value) async {
    final next = value.clamp(AppTextScale.min, AppTextScale.max).toDouble();
    if (next == _scale) return;

    _scale = next;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_prefsKey, next);
    } catch (_) {
      // Falha ao salvar não deve atrapalhar o uso.
    }
  }

  Future<void> reset() => setScale(AppTextScale.defaultScale);
}
