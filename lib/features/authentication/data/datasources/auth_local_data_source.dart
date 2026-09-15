import 'dart:convert';

import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/security/secure_token_storage.dart';
import 'package:fieldsync_pro/features/authentication/domain/entities/technician.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthLocalDataSource {
  AuthLocalDataSource({FlutterSecureStorage? storage}) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _technicianKey = 'fs_technician_profile';
  static const String _biometricEnabledKey = 'fs_biometric_enabled';

  Future<void> cacheTechnician(Technician technician) => _storage.write(
        key: _technicianKey,
        value: jsonEncode({
          'id': technician.id,
          'fullName': technician.fullName,
          'email': technician.email,
          'avatarUrl': technician.avatarUrl,
          'phone': technician.phone,
          'skills': technician.skills,
          'status': technician.status.name,
        }),
      );

  Future<Technician?> readCachedTechnician() async {
    final String? raw = await _storage.read(key: _technicianKey);
    if (raw == null) {
      return null;
    }
    final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
    return Technician(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      phone: json['phone'] as String?,
      skills: (json['skills'] as List<dynamic>).cast<String>(),
      status: TechnicianStatus.values.byName(json['status'] as String),
    );
  }

  Future<void> clearTechnician() => _storage.delete(key: _technicianKey);

  Future<void> setBiometricEnabled(bool enabled) => _storage.write(key: _biometricEnabledKey, value: enabled.toString());

  Future<bool> isBiometricEnabled() async => (await _storage.read(key: _biometricEnabledKey)) == 'true';
}

class AuthTokenGateway {
  AuthTokenGateway(this._tokenStorage);

  final TokenStorage _tokenStorage;

  Future<void> persistSession(String accessToken, String refreshToken, String technicianId) async {
    await _tokenStorage.saveTokens(accessToken: accessToken, refreshToken: refreshToken);
    await _tokenStorage.saveTechnicianId(technicianId);
  }

  Future<bool> hasSession() async => (await _tokenStorage.readAccessToken()) != null;

  Future<void> clearSession() => _tokenStorage.clear();
}
