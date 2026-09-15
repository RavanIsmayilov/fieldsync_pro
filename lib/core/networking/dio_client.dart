import 'package:dio/dio.dart';
import 'package:fieldsync_pro/core/networking/api_config.dart';
import 'package:fieldsync_pro/core/networking/interceptors/auth_interceptor.dart';
import 'package:fieldsync_pro/core/networking/interceptors/logging_interceptor.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:logger/logger.dart';

class DioClientFactory {
  const DioClientFactory._();

  static Dio create({required TokenStorage tokenStorage, required Logger logger}) {
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: Duration(milliseconds: ApiConfig.timeoutMs),
        receiveTimeout: Duration(milliseconds: ApiConfig.timeoutMs),
        sendTimeout: Duration(milliseconds: ApiConfig.timeoutMs),
        contentType: 'application/json',
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenStorage),
      LoggingInterceptor(logger),
    ]);

    return dio;
  }
}
