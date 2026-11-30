import 'package:flutter/material.dart';

/// As 11 categorias fixas de obstáculo (lista fechada, slides 4 e 5).
///
/// Fonte única: usada no filtro do mapa, no formulário de registro e no
/// detalhe do pino. [apiValue] é o que trafega para a API (alinhar com o
/// backend); [label] é o texto exibido ao usuário.
enum ObstacleCategory {
  brokenSidewalk('calcada_quebrada', 'Calçada Quebrada ou Irregular'),
  tactileFloor('piso_tatil', 'Piso Tátil Ausente ou Danificado'),
  missingRamp('rampa_ausente', 'Ausência de Rampa de Acesso'),
  badRamp('rampa_inadequada', 'Rampa Inadequada ou Danificada'),
  highStep('degrau_elevado', 'Degrau Elevado'),
  fixedObstacle('obstaculo_fixo', 'Obstáculo Fixo na Passagem'),
  temporaryBlock('bloqueio_temporario', 'Bloqueio Temporário'),
  soundSignal('semaforo_sonoro', 'Semáforo Sonoro Inoperante/Ausente'),
  dangerousGrate('boca_de_lobo', 'Boca de Lobo / Grelha Perigosa'),
  roadWork('obra_sem_rota', 'Obra Sem Rota Alternativa'),
  other('outra_barreira', 'Outra Barreira Física');

  const ObstacleCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  /// Ícone que representa a categoria (usado no filtro).
  IconData get icon => switch (this) {
        brokenSidewalk => Icons.texture,
        tactileFloor => Icons.grid_on,
        missingRamp => Icons.accessible,
        badRamp => Icons.ramp_right,
        highStep => Icons.stairs,
        fixedObstacle => Icons.block,
        temporaryBlock => Icons.construction,
        soundSignal => Icons.traffic,
        dangerousGrate => Icons.grid_4x4,
        roadWork => Icons.engineering,
        other => Icons.report_problem,
      };

  /// Converte o valor vindo da API; retorna `null` se for desconhecido.
  static ObstacleCategory? fromApiValue(String? value) {
    for (final category in ObstacleCategory.values) {
      if (category.apiValue == value) return category;
    }
    return null;
  }
}
