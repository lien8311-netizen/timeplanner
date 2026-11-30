import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers.dart';
import '../application/study_stats_providers.dart';
import 'subject_dialog.dart';

class SubjectsScreen extends ConsumerWidget {
  const SubjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjectsAsync = ref.watch(subjectsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Subjects')),
      body: subjectsAsync.when(
        data: (subjects) {
          if (subjects.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('No subjects yet — add one to start tracking study time.'),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: subjects.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final subject = subjects[index];
              return _SubjectTile(
                subject: subject,
                onEdit: () => _openDialog(context, ref, existing: subject),
                onArchive: () => ref.read(subjectsRepositoryProvider).archive(subject.id),
                onDelete: () => _confirmDelete(context, ref, subject),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Failed to load subjects: $error')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _openDialog(BuildContext context, WidgetRef ref, {Subject? existing}) async {
    final subjectCount = ref.read(subjectsProvider).value?.length ?? 0;
    final result = await showDialog<SubjectFormResult>(
      context: context,
      builder: (_) => SubjectDialog(existing: existing, nextPaletteIndex: subjectCount),
    );
    if (result == null) return;
    final repo = ref.read(subjectsRepositoryProvider);
    if (existing != null) {
      await repo.update(existing.copyWith(name: result.name, colorArgb: result.colorArgb));
    } else {
      await repo.create(name: result.name, colorArgb: result.colorArgb);
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Subject subject) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${subject.name}?'),
        content: const Text(
          'Time already logged under this subject stays in your history but loses '
          'its subject label.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(subjectsRepositoryProvider).delete(subject.id);
    }
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({
    required this.subject,
    required this.onEdit,
    required this.onArchive,
    required this.onDelete,
  });

  final Subject subject;
  final VoidCallback onEdit;
  final VoidCallback onArchive;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onEdit,
        leading: CircleAvatar(backgroundColor: Color(subject.colorArgb), radius: 14),
        title: Text(subject.name),
        trailing: PopupMenuButton<_SubjectAction>(
          onSelected: (action) {
            switch (action) {
              case _SubjectAction.edit:
                onEdit();
              case _SubjectAction.archive:
                onArchive();
              case _SubjectAction.delete:
                onDelete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: _SubjectAction.edit, child: Text('Edit')),
            PopupMenuItem(value: _SubjectAction.archive, child: Text('Archive')),
            PopupMenuItem(value: _SubjectAction.delete, child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}

enum _SubjectAction { edit, archive, delete }
