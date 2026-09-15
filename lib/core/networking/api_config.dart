import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  const ApiConfig._();

  static String get baseUrl => dotenv.maybeGet('API_BASE_URL') ?? 'https://api.fieldsync.example.com/v1';

  static int get timeoutMs => int.tryParse(dotenv.maybeGet('API_TIMEOUT_MS') ?? '') ?? 15000;

  static bool get demoMode => (dotenv.maybeGet('DEMO_MODE') ?? 'true').toLowerCase() == 'true';

  static bool get backgroundSyncEnabled => (dotenv.maybeGet('ENABLE_BACKGROUND_SYNC') ?? 'true').toLowerCase() == 'true';
}
