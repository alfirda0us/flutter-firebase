import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/core/widgets/app_backdrop.dart';
import 'package:auth/features/notes/models/note_item.dart';
import 'package:auth/features/notes/services/note_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman beranda yang menampilkan sapaan pengguna, ringkasan progres catatan,
/// dan pintasan navigasi.
class HomeDashboard extends StatelessWidget {
  /// Membuat [HomeDashboard] untuk [user] dengan [noteService] dan callback [onNavigateToTab].
  const HomeDashboard({
    super.key,
    required this.user,
    required this.noteService,
    required this.onNavigateToTab,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service Firestore untuk membaca ringkasan catatan secara real-time.
  final NoteService noteService;

  /// Callback untuk berpindah tab pada navigasi di `HomePage`.
  final ValueChanged<int> onNavigateToTab;

  String _greetingName() {
    final displayName = user.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final email = user.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email.split('@').first;
    }
    return 'Pengguna';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final name = _greetingName();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Beranda'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onNavigateToTab(2),
              child: CircleAvatar(
                radius: 17,
                backgroundColor: colorScheme.primaryContainer,
                child: Text(
                  name[0].toUpperCase(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: AppBackdrop(
        child: SafeArea(
          child: StreamBuilder<List<NoteItem>>(
            stream: noteService.watchNotes(user.uid),
            builder: (context, snapshot) {
              final notes = snapshot.data ?? const <NoteItem>[];
              final totalCount = notes.length;
              final todoCount = notes
                  .where((n) => n.status == NoteStatus.todo)
                  .length;
              final progressCount = notes
                  .where((n) => n.status == NoteStatus.inProgress)
                  .length;
              final doneCount = notes
                  .where((n) => n.status == NoteStatus.done)
                  .length;
              final completionRatio = totalCount == 0
                  ? 0.0
                  : doneCount / totalCount;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 820),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    children: [
                      _HeroGreetingCard(
                        greetingName: name,
                        email: user.email ?? '',
                        totalNotes: totalCount,
                        onOpenNotes: () => onNavigateToTab(1),
                      ),
                      const SizedBox(height: 16),
                      _ProductivitySummaryCard(
                        totalCount: totalCount,
                        todoCount: todoCount,
                        progressCount: progressCount,
                        doneCount: doneCount,
                        completionRatio: completionRatio,
                        semantic: semantic,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Akses Cepat',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _QuickShortcutCard(
                              icon: Icons.note_alt_outlined,
                              accent: colorScheme.primary,
                              title: 'Total Catatan',
                              subtitle: '$totalCount catatan tersimpan',
                              onTap: () => onNavigateToTab(1),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _QuickShortcutCard(
                              icon: Icons.person_outline_rounded,
                              accent: colorScheme.secondary,
                              title: 'Profil Akun',
                              subtitle: user.email ?? 'Lihat detail akun',
                              onTap: () => onNavigateToTab(2),
                            ),
                          ),
                        ],
                      ),
                      if (notes.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Catatan Terbaru',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.3,
                              ),
                            ),
                            TextButton(
                              onPressed: () => onNavigateToTab(1),
                              child: const Text('Lihat Semua'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ...notes.take(3).map(
                          (note) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _RecentNoteTile(
                              note: note,
                              onTap: () => onNavigateToTab(1),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroGreetingCard extends StatelessWidget {
  const _HeroGreetingCard({
    required this.greetingName,
    required this.email,
    required this.totalNotes,
    required this.onOpenNotes,
  });

  final String greetingName;
  final String email;
  final int totalNotes;
  final VoidCallback onOpenNotes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colorScheme.primary.withValues(alpha: 0.18),
            colorScheme.secondary.withValues(alpha: 0.08),
            semantic.surfaceElevated,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: 0.28),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: colorScheme.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.28),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_done_outlined,
                  size: 14,
                  color: colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Cloud Sync Aktif',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Halo, $greetingName',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            totalNotes == 0
                ? 'Mulai catat ide dan tugas Anda agar tetap terorganisir.'
                : 'Anda memiliki $totalNotes catatan tersimpan di Firestore.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onOpenNotes,
            icon: const Icon(Icons.arrow_forward_rounded, size: 18),
            label: const Text('Kelola Catatan'),
          ),
        ],
      ),
    );
  }
}

class _ProductivitySummaryCard extends StatelessWidget {
  const _ProductivitySummaryCard({
    required this.totalCount,
    required this.todoCount,
    required this.progressCount,
    required this.doneCount,
    required this.completionRatio,
    required this.semantic,
  });

  final int totalCount;
  final int todoCount;
  final int progressCount;
  final int doneCount;
  final double completionRatio;
  final AppSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final percent = (completionRatio * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Progres Penyelesaian',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: semantic.doneColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: completionRatio,
                minHeight: 8,
                backgroundColor: semantic.surfaceSubtle,
                valueColor: AlwaysStoppedAnimation<Color>(semantic.doneColor),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _StatusMetricPill(
                    label: NoteStatus.todo.label,
                    count: todoCount,
                    foreground: semantic.todoColor,
                    background: semantic.todoContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusMetricPill(
                    label: NoteStatus.inProgress.label,
                    count: progressCount,
                    foreground: semantic.inProgressColor,
                    background: semantic.inProgressContainer,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatusMetricPill(
                    label: NoteStatus.done.label,
                    count: doneCount,
                    foreground: semantic.doneColor,
                    background: semantic.doneContainer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusMetricPill extends StatelessWidget {
  const _StatusMetricPill({
    required this.label,
    required this.count,
    required this.foreground,
    required this.background,
  });

  final String label;
  final int count;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: theme.textTheme.titleLarge?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foreground.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickShortcutCard extends StatelessWidget {
  const _QuickShortcutCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 22),
                  ),
                  Icon(
                    Icons.arrow_outward_rounded,
                    size: 18,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentNoteTile extends StatelessWidget {
  const _RecentNoteTile({
    required this.note,
    required this.onTap,
  });

  final NoteItem note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColors = context.semanticColors.statusColors(note.status);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: statusColors.foreground,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      note.content,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColors.background,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  note.status.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColors.foreground,
                    fontWeight: FontWeight.w700,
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
