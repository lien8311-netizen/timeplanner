import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../data/db/app_database.dart';

class SubjectFormResult {
  const SubjectFormResult({required this.name, required this.colorArgb});
  final String name;
  final int colorArgb;
}

/// Create/edit dialog for a [Subject]: name field plus a swatch picker drawn
/// from [AppColors.subjectPalette] (kept in-feature rather than reusing a
/// generic text dialog since the color picker has no shared equivalent yet).
class SubjectDialog extends StatefulWidget {
  const SubjectDialog({super.key, this.existing, this.nextPaletteIndex = 0});

  final Subject? existing;
  final int nextPaletteIndex;

  @override
  State<SubjectDialog> createState() => _SubjectDialogState();
}

class _SubjectDialogState extends State<SubjectDialog> {
  late final TextEditingController _nameController;
  late Color _selectedColor;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _selectedColor = widget.existing != null
        ? Color(widget.existing!.colorArgb)
        : AppColors.subjectPalette[widget.nextPaletteIndex % AppColors.subjectPalette.length];
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Name is required');
      return;
    }
    Navigator.pop(
      context,
      SubjectFormResult(name: name, colorArgb: _selectedColor.toARGB32()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'New subject' : 'Edit subject'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: 'Name', errorText: _errorText),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final color in AppColors.subjectPalette)
                _ColorSwatch(
                  color: color,
                  selected: color.toARGB32() == _selectedColor.toARGB32(),
                  onTap: () => setState(() => _selectedColor = color),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({required this.color, required this.selected, required this.onTap});

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: selected
              ? Border.all(color: Theme.of(context).colorScheme.onSurface, width: 2.5)
              : null,
        ),
        child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
      ),
    );
  }
}
