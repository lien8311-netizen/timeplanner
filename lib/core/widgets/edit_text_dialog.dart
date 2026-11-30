import 'package:material_ui/material_ui.dart';

/// Result of [showEditTextDialog]: null if cancelled.
class EditTextResult {
  const EditTextResult({required this.title, this.description});
  final String title;
  final String? description;
}

Future<EditTextResult?> showEditTextDialog(
  BuildContext context, {
  required String dialogTitle,
  String initialTitle = '',
  String? initialDescription,
  bool withDescription = false,
}) {
  final titleController = TextEditingController(text: initialTitle);
  final descController = TextEditingController(text: initialDescription ?? '');
  final formKey = GlobalKey<FormState>();

  return showDialog<EditTextResult>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(dialogTitle),
      content: Form(
        key: formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: titleController,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            if (withDescription) ...[
              const SizedBox(height: 12),
              TextFormField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                maxLines: 3,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (formKey.currentState?.validate() != true) return;
            Navigator.of(context).pop(
              EditTextResult(
                title: titleController.text.trim(),
                description:
                    descController.text.trim().isEmpty ? null : descController.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
