/// Formatação de datas em pt-BR, sem depender do pacote `intl`.
abstract final class DateFormatter {
  static String _two(int n) => n.toString().padLeft(2, '0');

  /// 10/11/2026
  static String date(DateTime value) {
    final d = value.toLocal();
    return '${_two(d.day)}/${_two(d.month)}/${d.year}';
  }

  /// 14:32
  static String time(DateTime value) {
    final d = value.toLocal();
    return '${_two(d.hour)}:${_two(d.minute)}';
  }

  /// 10/11/2026 • 14:32 (formato do detalhe do pino)
  static String dateTime(DateTime value) => '${date(value)} • ${time(value)}';
}
