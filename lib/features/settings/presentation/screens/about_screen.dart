import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const String appVersion = '1.0.0 (1)';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              ),
              child: const Icon(Icons.engineering_outlined, color: Colors.white, size: 36),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('FieldSync Pro', style: Theme.of(context).textTheme.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('Version $appVersion', textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.lg),
          const Text(
            'FieldSync Pro is an offline-first field service management application built for technicians '
            'who need to manage work orders, checklists, evidence, and customer signatures while working '
            'with unstable or unavailable internet connectivity.',
          ),
          const SizedBox(height: AppSpacing.lg),
          const ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('Privacy'),
            subtitle: Text('Customer data is stored locally and encrypted credentials never leave the device unsynced.'),
          ),
          const ListTile(
            leading: Icon(Icons.sync_outlined),
            title: Text('Offline-first architecture'),
            subtitle: Text('All data is available locally and synchronizes automatically when connectivity returns.'),
          ),
        ],
      ),
    );
  }
}
