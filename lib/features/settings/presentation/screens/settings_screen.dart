import 'package:fieldsync_pro/core/database/demo_data_seeder.dart';
import 'package:fieldsync_pro/core/providers/core_providers.dart';
import 'package:fieldsync_pro/core/security/biometric_service.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/widgets/section_header.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_controller.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:fieldsync_pro/features/settings/application/settings_providers.dart';
import 'package:fieldsync_pro/features/settings/application/storage_info_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _biometricAvailable = false;
  bool _biometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
  }

  Future<void> _loadBiometricState() async {
    final BiometricService biometricService = ref.read(biometricServiceProvider);
    final bool available = await biometricService.isDeviceSupported();
    final bool enabled = await ref.read(authControllerProvider.notifier).isBiometricEnabled();
    if (mounted) {
      setState(() {
        _biometricAvailable = available;
        _biometricEnabled = enabled;
      });
    }
  }

  Future<void> _confirmResetDemoData() async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data'),
        content: const Text('This will erase all local data and reload fresh demo work orders, customers, and technicians.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Reset')),
        ],
      ),
    );
    if (confirmed ?? false) {
      final database = ref.read(appDatabaseProvider);
      await DemoDataSeeder(database).reset();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo data has been reset.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeMode themeMode = ref.watch(themeModeControllerProvider);
    final Locale locale = ref.watch(localeControllerProvider);
    final bool backgroundSyncEnabled = ref.watch(backgroundSyncControllerProvider);
    final AsyncValue<StorageInfo> storageInfoAsync = ref.watch(storageInfoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const SectionHeader(title: 'Appearance'),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined), label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined), label: Text('Dark')),
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto_outlined), label: Text('System')),
            ],
            selected: {themeMode},
            onSelectionChanged: (selection) => ref.read(themeModeControllerProvider.notifier).setThemeMode(selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Language'),
          SegmentedButton<Locale>(
            segments: const [
              ButtonSegment(value: Locale('en'), label: Text('English')),
              ButtonSegment(value: Locale('az'), label: Text('Azərbaycan')),
            ],
            selected: {locale},
            onSelectionChanged: (selection) => ref.read(localeControllerProvider.notifier).setLocale(selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Security'),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Biometric unlock'),
            subtitle: Text(
              _biometricAvailable ? 'Use fingerprint or face recognition to unlock the app' : 'Not supported on this device',
            ),
            value: _biometricEnabled,
            onChanged: _biometricAvailable
                ? (value) async {
                    await ref.read(authControllerProvider.notifier).setBiometricEnabled(value);
                    setState(() => _biometricEnabled = value);
                  }
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          const SectionHeader(title: 'Synchronization'),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text('Background sync'),
            subtitle: const Text('Attempt to sync periodically in the background (best-effort; manual sync always works)'),
            value: backgroundSyncEnabled,
            onChanged: (value) => ref.read(backgroundSyncControllerProvider.notifier).setEnabled(value),
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'Storage'),
          storageInfoAsync.when(
            data: (info) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.storage_outlined),
              title: const Text('Local data usage'),
              subtitle: Text(info.formattedTotal),
            ),
            loading: () => const ListTile(contentPadding: EdgeInsets.zero, title: Text('Calculating...')),
            error: (error, stackTrace) => const ListTile(contentPadding: EdgeInsets.zero, title: Text('Unavailable')),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restore_outlined),
            title: const Text('Reset demo data'),
            subtitle: const Text('Erase and reload sample technicians, customers, and work orders'),
            onTap: _confirmResetDemoData,
          ),
          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(title: 'About'),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const Text('About FieldSync Pro'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/settings/about'),
          ),
        ],
      ),
    );
  }
}
