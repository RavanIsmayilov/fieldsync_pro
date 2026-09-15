import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/customers/domain/entities/customer.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CustomerInfoCard extends StatelessWidget {
  const CustomerInfoCard({required this.customer, super.key});

  final Customer customer;

  Future<void> _call(String phone) async {
    final Uri uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _email(String email) async {
    final Uri uri = Uri(scheme: 'mailto', path: email);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outline),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primaryContainer,
                child: Text(customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?'),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(customer.name, style: Theme.of(context).textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: scheme.onSurface.withValues(alpha: 0.6)),
              const SizedBox(width: 6),
              Expanded(child: Text(customer.serviceAddress, style: Theme.of(context).textTheme.bodySmall)),
            ],
          ),
          if (customer.contactPhone != null || customer.contactEmail != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                if (customer.contactPhone != null)
                  OutlinedButton.icon(
                    onPressed: () => _call(customer.contactPhone!),
                    icon: const Icon(Icons.call_outlined, size: 16),
                    label: Text(customer.contactPhone!),
                  ),
                if (customer.contactEmail != null)
                  OutlinedButton.icon(
                    onPressed: () => _email(customer.contactEmail!),
                    icon: const Icon(Icons.email_outlined, size: 16),
                    label: const Text('Email'),
                  ),
              ],
            ),
          ],
          if (customer.notes != null && customer.notes!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(customer.notes!, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ],
        ],
      ),
    );
  }
}
