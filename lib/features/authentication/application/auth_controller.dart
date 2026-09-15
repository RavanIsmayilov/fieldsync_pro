import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/security/biometric_service.dart';
import 'package:fieldsync_pro/core/utilities/result.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_state.dart';
import 'package:fieldsync_pro/features/authentication/domain/entities/technician.dart';
import 'package:fieldsync_pro/features/authentication/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthController extends Notifier<AuthState> {
  late AuthRepository _repository;
  late BiometricService _biometricService;

  @override
  AuthState build() {
    _repository = ref.watch(authRepositoryProvider);
    _biometricService = ref.watch(biometricServiceProvider);
    return const AuthState.unknown();
  }

  Future<void> restoreSession() async {
    final Technician? technician = await _repository.restoreSession();
    if (technician == null) {
      state = const AuthState.unauthenticated();
      return;
    }

    final bool biometricEnabled = await _repository.isBiometricEnabled();
    if (!biometricEnabled) {
      state = AuthState.authenticated(technician);
      return;
    }

    final bool deviceSupportsBiometrics = await _biometricService.isDeviceSupported();
    if (!deviceSupportsBiometrics) {
      state = AuthState.authenticated(technician);
      return;
    }

    final BiometricAuthResult result = await _biometricService.authenticate(
      reason: 'Unlock FieldSync Pro to view your work orders',
    );
    if (result.success) {
      state = AuthState.authenticated(technician);
    } else {
      state = AuthState.unauthenticated(message: result.message);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AuthState.authenticating();
    final Result<Technician> result = await _repository.login(email: email, password: password);
    state = result.fold(
      (technician) => AuthState.authenticated(technician),
      (failure) => AuthState.unauthenticated(message: failure.userMessage),
    );
  }

  Future<void> loginWithDemoAccount() async {
    state = const AuthState.authenticating();
    final Result<Technician> result = await _repository.loginWithDemoAccount();
    state = result.fold(
      (technician) => AuthState.authenticated(technician),
      (failure) => AuthState.unauthenticated(message: failure.userMessage),
    );
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState.unauthenticated();
  }

  Future<void> setBiometricEnabled(bool enabled) => _repository.setBiometricEnabled(enabled);

  Future<bool> isBiometricEnabled() => _repository.isBiometricEnabled();
}
