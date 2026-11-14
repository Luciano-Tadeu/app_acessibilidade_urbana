import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Função que devolve o hash do dispositivo.
///
/// O `core` não conhece o módulo `auth`: quem fornece essa função é o
/// `main.dart` (injeção de dependência).
typedef DeviceHashProvider = Future<String> Function();

/// Anexa o hash do dispositivo em toda requisição.
class DeviceHashInterceptor extends Interceptor {
  DeviceHashInterceptor(this._getHash);

  final DeviceHashProvider _getHash;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      options.headers[ApiConstants.deviceHashHeader] = await _getHash();
      handler.next(options);
    } catch (e) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: e,
          message: 'Não foi possível identificar o dispositivo.',
        ),
      );
    }
  }
}
