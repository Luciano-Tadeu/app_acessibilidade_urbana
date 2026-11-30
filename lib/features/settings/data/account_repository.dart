/// Exclusão da conta anônima deste aparelho.
abstract class AccountRepository {
  /// Apaga a conta, os pinos e as validações do aparelho no backend.
  Future<void> deleteAccount();
}
