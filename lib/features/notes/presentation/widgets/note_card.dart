import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/features/notes/models/note_item.dart';
import 'package:flutter/material.dart';

/// Kartu tampilan satu item catatan beserta badge status dan tombol hapus.
class NoteCard extends StatelessWidget {
  /// Membuat [NoteCard] untuk menampilkan [note].
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onStatusChanged,
    required this.onDelete,
  });

  /// Data catatan yang akan ditampilkan.
  final NoteItem note;

  /// Callback saat kartu diketuk untuk mengedit catatan.
  final VoidCallback onTap;

  /// Callback saat pengguna memilih status baru dari badge menu.
  final ValueChanged<NoteStatus> onStatusChanged;

  /// Callback saat pengguna menekan tombol hapus.
  final VoidCallback onDelete;

  /// Memformat [date] ke format `dd/MM/yyyy HH:mm`.
  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final statusColors = semantic.statusColors(note.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Garis aksen status di sisi kiri kartu.
              Container(
                width: 4,
                color: statusColors.foreground,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              note.title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Menu dropdown cepat untuk mengganti status langsung dari daftar catatan.
                          PopupMenuButton<NoteStatus>(
                            initialValue: note.status,
                            tooltip: 'Ubah status',
                            onSelected: onStatusChanged,
                            itemBuilder: (context) => NoteStatus.values
                                .map(
                                  (status) => PopupMenuItem<NoteStatus>(
                                    value: status,
                                    child: Text(status.label),
                                  ),
                                )
                                .toList(),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusColors.background,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: statusColors.foreground,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    note.status.label,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: statusColors.foreground,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    size: 14,
                                    color: statusColors.foreground,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        note.content,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _formatDate(note.updatedAt),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: onDelete,
                            tooltip: 'Hapus catatan',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: theme.colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
