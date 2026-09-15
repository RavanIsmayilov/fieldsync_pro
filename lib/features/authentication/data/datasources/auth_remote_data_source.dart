import 'package:dio/dio.dart';
import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/features/authentication/domain/entities/technician.dart';

class AuthSessionResult {
  const AuthSessionResult({required this.technician, required this.accessToken, required this.refreshToken});

  final Technician technician;
  final String accessToken;
  final String refreshToken;
}

abstract class AuthRemoteDataSource {
  Future<AuthSessionResult> login({required String email, required String password});
}

class DemoAuthRemoteDataSource implements AuthRemoteDataSource {
  const DemoAuthRemoteDataSource();

  static const Technician demoTechnician = Technician(
    id: 'tech-001',
    fullName: 'Alex Rivera',
    email: 'alex.rivera@fieldsync.demo',
    phone: '+1 (555) 019-2837',
    status: TechnicianStatus.available,
    skills: ['HVAC', 'Electrical', 'Preventive Maintenance'],
  );

  @override
  Future<AuthSessionResult> login({required String email, required String password}) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    return const AuthSessionResult(
      technician: demoTechnician,
      accessToken: 'demo-access-token',
      refreshToken: 'demo-refresh-token',
    );
  }
}

class RestAuthRemoteDataSource implements AuthRemoteDataSource {
  const RestAuthRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<AuthSessionResult> login({required String email, required String password}) async {
    final Response<dynamic> response = await _dio.post<dynamic>(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    final Map<String, dynamic> body = response.data as Map<String, dynamic>;
    final Map<String, dynamic> technicianJson = body['technician'] as Map<String, dynamic>;
    return AuthSessionResult(
      technician: Technician(
        id: technicianJson['id'] as String,
        fullName: technicianJson['fullName'] as String,
        email: technicianJson['email'] as String,
        avatarUrl: technicianJson['avatarUrl'] as String?,
        phone: technicianJson['phone'] as String?,
        skills: (technicianJson['skills'] as List<dynamic>? ?? const []).cast<String>(),
        status: TechnicianStatus.values.byName(technicianJson['status'] as String? ?? 'available'),
      ),
      accessToken: body['accessToken'] as String,
      refreshToken: body['refreshToken'] as String,
    );
  }
}
