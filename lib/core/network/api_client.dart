import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'device_hash_interceptor.dart';

/// Cliente HTTP único do app. Os repositórios recebem este objeto.
class ApiClient {
  ApiClient({required DeviceHashProvider deviceHashProvider, Dio? dio})
      : dio = dio ?? _buildDio() {
    this.dio.interceptors.add(DeviceHashInterceptor(deviceHashProvider));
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
