import 'package:fieldsync_pro/core/networking/api_config.dart';
import 'package:fieldsync_pro/core/networking/dio_client.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_controller.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_state.dart';
import 'package:fieldsync_pro/features/authentication/data/datasources/auth_local_data_source.dart';
import 'package:fieldsync_pro/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:fieldsync_pro/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:fieldsync_pro/features/authentication/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

final Provider<AuthLocalDataSource> authLocalDataSourceProvider =
    Provider<AuthLocalDataSource>((ref) => AuthLocalDataSource());

final Provider<AuthRemoteDataSource> authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  if (ApiConfig.demoMode) {
    return const DemoAuthRemoteDataSource();
  }
  final TokenStorage tokenStorage = ref.watch(tokenStorageProvider);
  return RestAuthRemoteDataSource(DioClientFactory.create(tokenStorage: tokenStorage, logger: Logger()));
});

final Provider<AuthRepository> authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDataSource: ref.watch(authRemoteDataSourceProvider),
    localDataSource: ref.watch(authLocalDataSourceProvider),
    tokenGateway: AuthTokenGateway(ref.watch(tokenStorageProvider)),
  );
});

final NotifierProvider<AuthController, AuthState> authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
