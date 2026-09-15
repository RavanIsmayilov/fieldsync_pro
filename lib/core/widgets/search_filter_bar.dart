import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

class SearchFilterBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchFilterBar({
    required this.controller,
    required this.hintText,
    super.key,
    this.onChanged,
    this.trailingActions = const [],
    this.filterRow,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final List<Widget> trailingActions;
  final Widget? filterRow;

  @override
  Size get preferredSize => Size.fromHeight(filterRow != null ? 104 : 56);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: hintText,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    suffixIcon: controller.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear search',
                            onPressed: () {
                              controller.clear();
                              onChanged?.call('');
                            },
                          )
                        : null,
                  ),
                ),
              ),
              ...trailingActions,
            ],
          ),
          if (filterRow != null) ...[
            const SizedBox(height: AppSpacing.sm),
            SizedBox(height: 36, child: filterRow),
          ],
        ],
      ),
    );
  }
}
