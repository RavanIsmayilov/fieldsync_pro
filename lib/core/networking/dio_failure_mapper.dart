import 'package:dio/dio.dart';
import 'package:fieldsync_pro/core/errors/failure.dart';

class DioFailureMapper {
  const DioFailureMapper._();

  static Failure map(Object error) {
    if (error is! DioException) {
      return Failure.unexpected(error.toString());
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const Failure.timeout('The request timed out. Please try again.');
      case DioExceptionType.connectionError:
        return const Failure.network('No connection to the server. Your changes are saved and will sync later.');
      case DioExceptionType.badResponse:
        final int? code = error.response?.statusCode;
        if (code == 401 || code == 403) {
          return const Failure.unauthorized('Your session is no longer valid. Please sign in again.');
        }
        if (code == 404) {
          return const Failure.notFound('The requested resource was not found.');
        }
        if (code == 409) {
          return const Failure.conflict('This record was changed elsewhere and needs to be resolved.');
        }
        if (code != null && code >= 500) {
          return const Failure.network('The server is temporarily unavailable.');
        }
        return Failure.validation(_extractMessage(error) ?? 'The request could not be processed.');
      case DioExceptionType.cancel:
        return const Failure.unexpected('The request was cancelled.');
      case DioExceptionType.badCertificate:
        return const Failure.network('A secure connection could not be established.');
      case DioExceptionType.unknown:
        return const Failure.network('No connection to the server. Your changes are saved and will sync later.');
    }
  }

  static String? _extractMessage(DioException error) {
    final Object? data = error.response?.data;
    if (data is Map<String, dynamic> && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }
}
