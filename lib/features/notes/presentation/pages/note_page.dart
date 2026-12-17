import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/core/utils/app_snackbar.dart';
import 'package:auth/core/widgets/app_backdrop.dart';
import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/presentation/widgets/note_card.dart';
import 'package:auth/features/notes/presentation/widgets/note_editor_dialog.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:flutter/material.dart';

/// Halaman daftar catatan dengan fitur pencarian, filter status, dan sinkronisasi Firestore.
class NotePage extends StatefulWidget {
  /// Membuat [NotePage] untuk pengguna dengan [userId].
  const NotePage({
    super.key,
    required this.userId,
    this.noteService,
  });

  /// ID pengguna pemilik catatan di Firestore.
  final String userId;

  /// Service Firestore opsional (dapat di-inject untuk unit/widget test).
  final NoteService? noteService;

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  final TextEditingController _searchController = TextEditingController();
  late final NoteService _noteService;
  String _query = '';
  NoteStatus? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _noteService = widget.noteService ?? NoteService();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Membuka dialog editor untuk membuat catatan baru atau mengedit [existing].
  Future<void> _showNoteEditor({NoteItem? existing}) async {
    final result = await showDialog<NoteEditorResult>(
      context: context,
      builder: (_) => NoteEditorDialog(existing: existing),
    );

    if (result == null) return;

    try {
      if (existing == null) {
        await _noteService.addNote(
          userId: widget.userId,
          title: result.title,
          content: result.content,
          status: result.status,
        );
      } else {
        await _noteService.updateNote(
          userId: widget.userId,
          noteId: existing.id,
          title: result.title,
          content: result.content,
          status: result.status,
        );
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal menyimpan catatan: $e', isError: true);
      }
    }
  }

  /// Mengubah status catatan [note] menjadi [newStatus] di Firestore.
  Future<void> _changeStatus(NoteItem note, NoteStatus newStatus) async {
    if (note.status == newStatus) return;
    try {
      await _noteService.updateNoteStatus(
        userId: widget.userId,
        noteId: note.id,
        status: newStatus,
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal mengubah status: $e', isError: true);
      }
    }
  }

  /// Menghapus [note] dari Firestore dan menampilkan konfirmasi SnackBar.
  Future<void> _deleteNote(NoteItem note) async {
    try {
      await _noteService.deleteNote(
        userId: widget.userId,
        noteId: note.id,
      );
      if (mounted) {
        showAppSnackBar(context, 'Catatan "${note.title}" dihapus');
      }
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal menghapus catatan: $e', isError: true);
      }
    }
  }

  /// Menyaring daftar [notes] berdasarkan filter status dan kata kunci pencarian.
  List<NoteItem> _filterNotes(List<NoteItem> notes) {
    return notes.where((note) {
      if (_selectedStatusFilter != null &&
          note.status != _selectedStatusFilter) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return note.title.toLowerCase().contains(q) ||
          note.content.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Catatan')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showNoteEditor(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catatan Baru'),
      ),
      body: AppBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                children: [
                  // Kolom pencarian catatan berdasarkan judul atau isi.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                      decoration: InputDecoration(
                        hintText: 'Cari judul atau isi catatan...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 20),
                              )
                            : null,
                      ),
                    ),
                  ),
                  // Deretan pill filter status catatan.
                  SizedBox(
                    height: 44,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      children: [
                        _StatusFilterPill(
                          label: 'Semua',
                          selected: _selectedStatusFilter == null,
                          accentColor: theme.colorScheme.primary,
                          onTap: () =>
                              setState(() => _selectedStatusFilter = null),
                        ),
                        const SizedBox(width: 8),
                        ...NoteStatus.values.map((status) {
                          final colors = semantic.statusColors(status);
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: _StatusFilterPill(
                              label: status.label,
                              selected: _selectedStatusFilter == status,
                              accentColor: colors.foreground,
                              onTap: () => setState(
                                () => _selectedStatusFilter = status,
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Stream real-time daftar catatan dari Cloud Firestore.
                  Expanded(
                    child: StreamBuilder<List<NoteItem>>(
                      stream: _noteService.watchNotes(widget.userId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Text(
                                'Gagal memuat catatan.\n${snapshot.error}',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),
                          );
                        }

                        final notes = snapshot.data ?? const [];
                        final filtered = _filterNotes(notes);

                        if (filtered.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 72,
                                    height: 72,
                                    decoration: BoxDecoration(
                                      color: semantic.surfaceElevated,
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: semantic.borderSubtle,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.note_alt_outlined,
                                      size: 34,
                                      color: theme.colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    notes.isEmpty
                                        ? 'Belum ada catatan'
                                        : 'Catatan tidak ditemukan',
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    notes.isEmpty
                                        ? 'Tekan tombol "Catatan Baru" untuk membuat catatan pertama Anda.'
                                        : 'Coba ubah filter status atau kata kunci lain.',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }

                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 96),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final note = filtered[index];
                            return NoteCard(
                              note: note,
                              onTap: () => _showNoteEditor(existing: note),
                              onStatusChanged: (status) =>
                                  _changeStatus(note, status),
                              onDelete: () => _deleteNote(note),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusFilterPill extends StatelessWidget {
  const _StatusFilterPill({
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? accentColor.withValues(alpha: 0.16)
              : semantic.surfaceElevated,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? accentColor.withValues(alpha: 0.65)
                : semantic.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: selected
                    ? accentColor
                    : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: selected
                    ? accentColor
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
