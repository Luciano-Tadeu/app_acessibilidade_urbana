import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'device_id_interceptor.dart';

/// Cliente HTTP único do app. Os repositórios recebem este objeto.
class ApiClient {
  ApiClient({required DeviceIdProvider deviceIdProvider, Dio? dio})
      : dio = dio ?? _buildDio() {
    this.dio.interceptors.add(DeviceIdInterceptor(deviceIdProvider));
    if (kDebugMode) {
      this.dio.interceptors.add(
            LogInterceptor(requestBody: false, responseBody: false),
          );
    }
  }

  final Dio dio;

  static Dio _buildDio() {
    return Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        sendTimeout: ApiConstants.sendTimeout,
        headers: {'Accept': 'application/json'},
      ),
    );
  }

  void dispose() => dio.close();
}