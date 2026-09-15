import 'package:fieldsync_pro/app/fieldsync_app.dart';
import 'package:fieldsync_pro/core/networking/api_config.dart';
import 'package:fieldsync_pro/core/sync/background_sync_scheduler.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  if (ApiConfig.backgroundSyncEnabled) {
    try {
      await const BackgroundSyncScheduler().initialize();
      await const BackgroundSyncScheduler().schedulePeriodic();
    } catch (_) {}
  }

  runApp(const ProviderScope(child: FieldSyncApp()));
}
