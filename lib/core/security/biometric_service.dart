import 'package:local_auth/local_auth.dart';

class BiometricAuthResult {
  const BiometricAuthResult({required this.success, this.message});

  final bool success;
  final String? message;
}

class BiometricService {
  BiometricService({LocalAuthentication? localAuth}) : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  Future<bool> isDeviceSupported() async {
    try {
      final bool canCheck = await _localAuth.canCheckBiometrics;
      final bool supported = await _localAuth.isDeviceSupported();
      return canCheck && supported;
    } catch (_) {
      return false;
    }
  }

  Future<List<BiometricType>> availableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (_) {
      return const [];
    }
  }

  Future<BiometricAuthResult> authenticate({String reason = 'Unlock FieldSync Pro'}) async {
    try {
      final bool authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      if (authenticated) {
        return const BiometricAuthResult(success: true);
      }
      return const BiometricAuthResult(success: false, message: 'Authentication was cancelled.');
    } on Exception catch (e) {
      return BiometricAuthResult(success: false, message: e.toString());
    }
  }
}
