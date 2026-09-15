import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({required this.phone, super.key, this.tablet});

  final WidgetBuilder phone;
  final WidgetBuilder? tablet;

  static bool isTablet(BuildContext context) => MediaQuery.sizeOf(context).width >= AppSpacing.breakpointTablet;

  @override
  Widget build(BuildContext context) {
    if (isTablet(context) && tablet != null) {
      return tablet!(context);
    }
    return phone(context);
  }
}
