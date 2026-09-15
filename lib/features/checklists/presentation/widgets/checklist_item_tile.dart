import 'package:fieldsync_pro/core/enums/domain_enums.dart';
import 'package:fieldsync_pro/core/theme/app_colors.dart';
import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/features/checklists/application/checklist_providers.dart';
import 'package:fieldsync_pro/features/checklists/domain/entities/checklist_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChecklistItemTile extends ConsumerStatefulWidget {
  const ChecklistItemTile({required this.item, super.key, this.onCapturePhoto});

  final ChecklistItem item;
  final VoidCallback? onCapturePhoto;

  @override
  ConsumerState<ChecklistItemTile> createState() => _ChecklistItemTileState();
}

class _ChecklistItemTileState extends ConsumerState<ChecklistItemTile> {
  late final TextEditingController _textController = TextEditingController(text: widget.item.value ?? '');

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _update({String? value, bool? completed}) {
    return ref.read(checklistRepositoryProvider).updateResponse(widget.item.id, value: value, completed: completed);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final ChecklistItem item = widget.item;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: item.completed ? AppColors.emeraldSuccess.withValues(alpha: 0.4) : scheme.outline),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        color: item.completed ? AppColors.emeraldSuccess.withValues(alpha: 0.05) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: Theme.of(context).textTheme.titleSmall,
                    children: [
                      TextSpan(text: item.title),
                      if (item.required)
                        TextSpan(text: ' *', style: TextStyle(color: scheme.error)),
                    ],
                  ),
                ),
              ),
              if (item.evidenceRequired)
                Tooltip(
                  message: 'Photo evidence required',
                  child: Icon(Icons.camera_alt_outlined, size: 18, color: scheme.onSurface.withValues(alpha: 0.5)),
                ),
            ],
          ),
          if (item.description != null) ...[
            const SizedBox(height: 2),
            Text(item.description!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.6))),
          ],
          const SizedBox(height: AppSpacing.sm),
          _buildResponseInput(item),
        ],
      ),
    );
  }

  Widget _buildResponseInput(ChecklistItem item) {
    switch (item.responseType) {
      case ChecklistResponseType.boolean:
        return SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: Text(item.completed ? 'Confirmed' : 'Not confirmed'),
          value: item.completed,
          onChanged: (value) => _update(completed: value),
        );
      case ChecklistResponseType.text:
        return TextField(
          controller: _textController,
          minLines: 1,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Enter response', isDense: true),
          onChanged: (value) => _update(value: value, completed: value.trim().isNotEmpty),
        );
      case ChecklistResponseType.numeric:
        return TextField(
          controller: _textController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'Enter value', isDense: true),
          onChanged: (value) => _update(value: value, completed: value.trim().isNotEmpty),
        );
      case ChecklistResponseType.singleChoice:
        return Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final option in item.options)
              ChoiceChip(
                label: Text(option),
                selected: item.value == option,
                onSelected: (_) => _update(value: option, completed: true),
              ),
          ],
        );
      case ChecklistResponseType.multipleChoice:
        final List<String> selected = (item.value ?? '').split(',').where((s) => s.isNotEmpty).toList();
        return Wrap(
          spacing: AppSpacing.xs,
          children: [
            for (final option in item.options)
              FilterChip(
                label: Text(option),
                selected: selected.contains(option),
                onSelected: (isSelected) {
                  final List<String> updated = [...selected];
                  isSelected ? updated.add(option) : updated.remove(option);
                  _update(value: updated.join(','), completed: updated.isNotEmpty);
                },
              ),
          ],
        );
      case ChecklistResponseType.photo:
        return OutlinedButton.icon(
          onPressed: widget.onCapturePhoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: Text(item.completed ? 'Photo attached' : 'Attach photo'),
        );
    }
  }
}
