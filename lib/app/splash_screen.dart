import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/database/demo_data_seeder.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_controller.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final database = ref.read(appDatabaseProvider);
    final DemoDataSeeder seeder = DemoDataSeeder(database);
    if (!await seeder.isSeeded()) {
      await seeder.seed();
    }
    await ref.read(authControllerProvider.notifier).restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: AppColors.bluePrimary, borderRadius: BorderRadius.circular(AppSpacing.radiusLg)),
              child: const Icon(Icons.engineering_outlined, color: Colors.white, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
