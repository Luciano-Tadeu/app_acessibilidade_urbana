import 'package:dio/dio.dart';

enum ApiErrorType {
  noConnection,
  timeout,
  rateLimited, // 429: limite de envios por dispositivo
  unauthorized, // 401: aparelho não identificado
  forbidden, // 403: ação não permitida (ex.: autor votando no próprio pino)
  validation, // 400 / 422
  notFound, // 404
  server, // 5xx
  unknown,
}

/// Erro de API já traduzido para algo que a UI pode mostrar.
class ApiException implements Exception {
  const ApiException(this.type, this.message, {this.statusCode});

  final ApiErrorType type;
  final String message;
  final int? statusCode;

  /// Converte qualquer erro capturado em um repositório.
  ///
  ///   try { ... } catch (e) { throw ApiException.from(e); }
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return const ApiException(
            ApiErrorType.timeout,
            'O servidor demorou para responder. Tente novamente.',
          );
        case DioExceptionType.connectionError:
          return const ApiException(
            ApiErrorType.noConnection,
            'Sem conexão com a internet.',
          );
        case DioExceptionType.badResponse:
          return ApiException._fromStatus(error.response?.statusCode);
        default:
          return const ApiException(
            ApiErrorType.unknown,
            'Algo deu errado. Tente novamente.',
          );
      }
    }

    return const ApiException(
      ApiErrorType.unknown,
      'Algo deu errado. Tente novamente.',
    );
  }

  factory ApiException._fromStatus(int? status) {
    if (status == 429) {
      return ApiException(
        ApiErrorType.rateLimited,
        'Você atingiu o limite de 3 envios por hora neste aparelho. '
        'Tente novamente mais tarde.',
        statusCode: status,
      );
    }
    if (status == 401) {
      return ApiException(
        ApiErrorType.unauthorized,
        'Não foi possível identificar o aparelho. Tente novamente.',
        statusCode: status,
      );
    }
    if (status == 403) {
      return ApiException(
        ApiErrorType.forbidden,
        'Esta ação não é permitida.',
        statusCode: status,
      );
    }
    if (status == 400 || status == 422) {
      return ApiException(
        ApiErrorType.validation,
        'Dados inválidos. Confira a foto, a categoria e a localização.',
        statusCode: status,
      );
    }
    if (status == 404) {
      return ApiException(
        ApiErrorType.notFound,
        'Ocorrência não encontrada. Ela pode já ter sido removida.',
        statusCode: status,
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        ApiErrorType.server,
        'Erro no servidor. Tente novamente em instantes.',
        statusCode: status,
      );
    }
    return ApiException(
      ApiErrorType.unknown,
      'Algo deu errado. Tente novamente.',
      statusCode: status,
    );
  }

  @override
  String toString() => 'ApiException($type, $statusCode): $message';
}