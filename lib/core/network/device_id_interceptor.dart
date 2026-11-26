import 'package:dio/dio.dart';

import '../constants/api_constants.dart';

/// Função que devolve o ID do aparelho.
///
/// O `core` não conhece o módulo `auth`: quem fornece essa função é o
/// `main.dart` (injeção de dependência).
typedef DeviceIdProvider = Future<String> Function();

/// Anexa o ID do aparelho em toda requisição (header `X-Device-Id`).
class DeviceIdInterceptor extends Interceptor {
  DeviceIdInterceptor(this._getId);

  final DeviceIdProvider _getId;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      options.headers[ApiConstants.deviceIdHeader] = await _getId();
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
