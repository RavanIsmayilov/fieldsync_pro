import 'package:fieldsync_pro/core/networking/dio_failure_mapper.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/authentication/data/datasources/auth_local_data_source.dart';
import 'package:fieldsync_pro/features/authentication/data/datasources/auth_remote_data_source.dart';
import 'package:fieldsync_pro/features/authentication/domain/entities/technician.dart';
import 'package:fieldsync_pro/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required AuthLocalDataSource localDataSource,
    required AuthTokenGateway tokenGateway,
  })  : _remoteDataSource = remoteDataSource,
        _localDataSource = localDataSource,
        _tokenGateway = tokenGateway;

  final AuthRemoteDataSource _remoteDataSource;
  final AuthLocalDataSource _localDataSource;
  final AuthTokenGateway _tokenGateway;

  Future<Result<Technician>> _completeLogin(Future<AuthSessionResult> Function() call) async {
    try {
      final AuthSessionResult session = await call();
      await _tokenGateway.persistSession(session.accessToken, session.refreshToken, session.technician.id);
      await _localDataSource.cacheTechnician(session.technician);
      return Result.success(session.technician);
    } catch (error) {
      return Result.failure(DioFailureMapper.map(error));
    }
  }

  @override
  Future<Result<Technician>> login({required String email, required String password}) =>
      _completeLogin(() => _remoteDataSource.login(email: email, password: password));

  @override
  Future<Result<Technician>> loginWithDemoAccount() =>
      _completeLogin(() => const DemoAuthRemoteDataSource().login(email: 'demo', password: 'demo'));

  @override
  Future<void> logout() async {
    await _tokenGateway.clearSession();
    await _localDataSource.clearTechnician();
  }

  @override
  Future<Technician?> restoreSession() async {
    final bool hasSession = await _tokenGateway.hasSession();
    if (!hasSession) {
      return null;
    }
    return _localDataSource.readCachedTechnician();
  }

  @override
  Future<bool> hasActiveSession() => _tokenGateway.hasSession();

  @override
  Future<void> setBiometricEnabled(bool enabled) => _localDataSource.setBiometricEnabled(enabled);

  @override
  Future<bool> isBiometricEnabled() => _localDataSource.isBiometricEnabled();
}
