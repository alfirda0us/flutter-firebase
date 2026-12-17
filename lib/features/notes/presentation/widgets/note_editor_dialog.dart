import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/features/notes/models/note_item.dart';
import 'package:flutter/material.dart';

/// Hasil input dari [NoteEditorDialog] saat pengguna menekan tombol Simpan.
typedef NoteEditorResult = ({String title, String content, NoteStatus status});

/// Dialog form untuk menambahkan catatan baru atau mengedit catatan yang sudah ada.
class NoteEditorDialog extends StatefulWidget {
  /// Membuat [NoteEditorDialog], dengan [existing] opsional untuk mode edit.
  const NoteEditorDialog({super.key, this.existing});

  /// Data catatan lama apabila dialog dibuka dalam mode edit.
  final NoteItem? existing;

  @override
  State<NoteEditorDialog> createState() => _NoteEditorDialogState();
}

class _NoteEditorDialogState extends State<NoteEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late NoteStatus _status;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existing?.title ?? '');
    _contentController =
        TextEditingController(text: widget.existing?.content ?? '');
    _status = widget.existing?.status ?? NoteStatus.todo;
  }

  @override
  void dispose() {
    // Controller di-dispose di dalam State dialog agar aman terhadap animasi penutupan dialog.
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// Memvalidasi input dan mengembalikan data catatan ke pemanggil dialog.
  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop<NoteEditorResult>((
      title: _titleController.text.trim(),
      content: _contentController.text.trim(),
      status: _status,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isEditing = widget.existing != null;

    return AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 22, 24, 12),
      contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      title: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isEditing ? Icons.edit_note_rounded : Icons.note_add_outlined,
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              isEditing ? 'Edit Catatan' : 'Tambah Catatan',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Judul',
                    hintText: 'Tulis judul catatan...',
                  ),
                  textInputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Judul wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'Isi Catatan',
                    hintText: 'Tulis detail atau rencana...',
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Isi catatan wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  'Status',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: NoteStatus.values.map((status) {
                    final selected = _status == status;
                    final statusColors = semantic.statusColors(status);
                    return ChoiceChip(
                      label: Text(status.label),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: statusColors.background,
                      backgroundColor: semantic.surfaceSubtle,
                      side: BorderSide(
                        color: selected
                            ? statusColors.foreground
                            : semantic.borderSubtle,
                      ),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(
                        color: selected
                            ? statusColors.foreground
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                      onSelected: (_) => setState(() => _status = status),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}
