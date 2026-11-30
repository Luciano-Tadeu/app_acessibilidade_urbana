import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Estado global do "Alto contraste".
///
/// O `main.dart` observa [enabled] e troca o tema do app inteiro na hora.
class HighContrastController extends ChangeNotifier {
  static const String _prefsKey = 'high_contrast';

  bool _enabled = false;

  bool get enabled => _enabled;

  /// Lê o valor salvo. Chamado no `main()` antes do `runApp`.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _enabled = prefs.getBool(_prefsKey) ?? false;
    } catch (_) {
      // Sem preferência salva: segue com o contraste padrão.
    }
  }

  Future<void> setEnabled(bool value) async {
    if (value == _enabled) return;

    _enabled = value;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsKey, value);
    } catch (_) {
      // Falha ao salvar não deve atrapalhar o uso.
    }
  }
}
