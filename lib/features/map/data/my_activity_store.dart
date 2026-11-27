import 'package:shared_preferences/shared_preferences.dart';

/// O que ESTE aparelho já fez: quais obstáculos registrou e em quais já votou.
///
/// Serve para a tela esconder a seção "Ainda está aí?" de quem registrou o
/// pino e de quem já respondeu. Fica guardado só no aparelho (nenhum dado
/// pessoal, só os IDs dos pinos).
///
/// Limite: se a pessoa limpar os dados do app, a lista se perde. Quem decide
/// de verdade é o servidor: ele recusa o voto do autor (403) e mantém um voto
/// por aparelho. O ideal é o próprio servidor informar, em cada pino, se ele
/// é do aparelho e qual foi o voto; aí este arquivo deixa de ser necessário.
class MyActivityStore {
  static const String _mineKey = 'my_obstacle_ids';
  static const String _votedKey = 'voted_obstacle_ids';

  // Guarda só os mais recentes, para a lista não crescer para sempre.
  static const int _maxItems = 500;

  final Set<String> _mine = <String>{};
  final Set<String> _voted = <String>{};

  /// Lê o que foi salvo. Chamado uma vez, ao abrir o mapa.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _mine
        ..clear()
        ..addAll(prefs.getStringList(_mineKey) ?? const <String>[]);
      _voted
        ..clear()
        ..addAll(prefs.getStringList(_votedKey) ?? const <String>[]);
    } catch (_) {
      // Sem acesso ao armazenamento: segue com as listas vazias.
    }
  }

  /// Este aparelho registrou o obstáculo?
  bool isMine(String obstacleId) => _mine.contains(obstacleId);

  /// Este aparelho já respondeu "Ainda está aí?" sobre o obstáculo?
  bool hasVoted(String obstacleId) => _voted.contains(obstacleId);

  Future<void> markMine(String obstacleId) =>
      _add(_mine, _mineKey, obstacleId);

  Future<void> markVoted(String obstacleId) =>
      _add(_voted, _votedKey, obstacleId);

  Future<void> _add(Set<String> ids, String key, String obstacleId) async {
    ids.add(obstacleId);
    // O Set mantém a ordem de inserção: o primeiro é o mais antigo.
    while (ids.length > _maxItems) {
      ids.remove(ids.first);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(key, ids.toList());
    } catch (_) {
      // Falha ao salvar não deve atrapalhar o uso.
    }
  }
}
