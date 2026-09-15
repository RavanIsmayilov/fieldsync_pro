import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/authentication/domain/entities/technician.dart';

abstract class AuthRepository {
  Future<Result<Technician>> login({required String email, required String password});

  Future<Result<Technician>> loginWithDemoAccount();

  Future<void> logout();

  Future<Technician?> restoreSession();

  Future<bool> hasActiveSession();

  Future<void> setBiometricEnabled(bool enabled);

  Future<bool> isBiometricEnabled();
}
