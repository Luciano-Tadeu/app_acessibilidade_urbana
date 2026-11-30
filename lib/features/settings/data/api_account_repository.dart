import 'package:dio/dio.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import 'account_repository.dart';

/// Chama DELETE /conta. O header X-Device-Id é anexado pelo ApiClient e o
/// backend calcula o hash antes de apagar o usuário.
class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._client);

  final ApiClient _client;

  @override
  Future<void> deleteAccount() async {
    try {
      await _client.dio.delete<void>(ApiConstants.account);
    } on DioException catch (error) {
      throw ApiException.from(error);
    } catch (error) {
      throw ApiException.from(error);
    }
  }
}
