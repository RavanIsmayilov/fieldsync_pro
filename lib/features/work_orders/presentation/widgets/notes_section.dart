import 'package:fieldsync_pro/core/theme/app_spacing.dart';
import 'package:fieldsync_pro/core/utilities/date_formatting.dart';
import 'package:fieldsync_pro/core/widgets/sync_badge.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_providers.dart';
import 'package:fieldsync_pro/features/authentication/application/auth_state.dart';
import 'package:fieldsync_pro/features/work_orders/application/work_order_providers.dart';
import 'package:fieldsync_pro/features/work_orders/domain/entities/work_order_note.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotesSection extends ConsumerStatefulWidget {
  const NotesSection({required this.workOrderId, super.key});

  final String workOrderId;

  @override
  ConsumerState<NotesSection> createState() => _NotesSectionState();
}

class _NotesSectionState extends ConsumerState<NotesSection> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final String text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    final AuthState authState = ref.read(authControllerProvider);
    if (authState is! AuthAuthenticated) {
      return;
    }
    await ref.read(workOrderNoteRepositoryProvider).addNote(
          widget.workOrderId,
          authState.technician.id,
          authState.technician.fullName,
          text,
        );
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<WorkOrderNote>> notesAsync = ref.watch(notesForWorkOrderProvider(widget.workOrderId));
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        notesAsync.when(
          data: (notes) {
            if (notes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                child: Text('No notes yet.'),
              );
            }
            return Column(
              children: [
                for (final note in notes)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Container(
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
                              Expanded(child: Text(note.authorName, style: Theme.of(context).textTheme.titleSmall)),
                              SyncBadge(status: note.syncStatus, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                DateFormatting.relative(note.createdAt, 'en'),
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onSurface.withValues(alpha: 0.5)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(note.text),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Text('Could not load notes: $error'),
        ),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                decoration: const InputDecoration(hintText: 'Add a note...'),
                minLines: 1,
                maxLines: 3,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(onPressed: _addNote, icon: const Icon(Icons.send)),
          ],
        ),
      ],
    );
  }
}
