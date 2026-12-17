import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/core/utils/app_snackbar.dart';
import 'package:auth/core/widgets/app_backdrop.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Halaman profil pengguna yang menampilkan informasi akun dan tombol keluar.
class ProfilePage extends StatelessWidget {
  /// Membuat [ProfilePage] untuk [user].
  const ProfilePage({
    super.key,
    required this.user,
    this.authService,
    this.sessionStorage,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service autentikasi opsional.
  final AuthService? authService;

  /// Service penyimpanan sesi lokal opsional.
  final SessionStorageService? sessionStorage;

  /// Menampilkan dialog konfirmasi lalu mengeluarkan pengguna jika disetujui.
  Future<void> _confirmSignOut(BuildContext context) async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      // Bersihkan status sesi lokal sebelum sign out dari Firebase.
      await (sessionStorage ?? SessionStorageService()).clearSessionOnSignOut();
      await (authService ?? AuthService()).signOut();
    }
  }

  /// Menyalin User ID ke clipboard dan menampilkan notifikasi singkat.
  Future<void> _copyUid(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: user.uid));
    if (context.mounted) {
      showAppSnackBar(context, 'User ID disalin ke clipboard.');
    }
  }

  /// Mengambil huruf inisial dari nama tampilan atau email untuk avatar pengguna.
  String _initialLabel() {
    final name = user.displayName?.trim();
    if (name != null && name.isNotEmpty) {
      return name[0].toUpperCase();
    }
    final email = user.email?.trim();
    if (email != null && email.isNotEmpty) {
      return email[0].toUpperCase();
    }
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final displayName = user.displayName?.trim();
    final verified = user.emailVerified;
    final badgeFg = verified ? semantic.doneColor : semantic.inProgressColor;
    final badgeBg = verified
        ? semantic.doneContainer
        : semantic.inProgressContainer;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(title: const Text('Profil')),
      body: AppBackdrop(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  colorScheme.primary,
                                  colorScheme.secondary,
                                ],
                              ),
                            ),
                            child: CircleAvatar(
                              radius: 40,
                              backgroundColor: semantic.surfaceElevated,
                              child: Text(
                                _initialLabel(),
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            (displayName != null && displayName.isNotEmpty)
                                ? displayName
                                : 'Pengguna',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email ?? '-',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  verified
                                      ? Icons.verified_rounded
                                      : Icons.pending_outlined,
                                  size: 16,
                                  color: badgeFg,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  verified
                                      ? 'Terverifikasi'
                                      : 'Belum terverifikasi',
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: badgeFg,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Detail Akun',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: [
                        _ProfileInfoTile(
                          icon: Icons.email_outlined,
                          title: 'Email',
                          value: user.email ?? '-',
                        ),
                        const Divider(),
                        _ProfileInfoTile(
                          icon: Icons.verified_user_outlined,
                          title: 'Status Verifikasi',
                          value: verified
                              ? 'Terverifikasi'
                              : 'Belum terverifikasi',
                        ),
                        const Divider(),
                        _ProfileInfoTile(
                          icon: Icons.fingerprint_rounded,
                          title: 'User ID',
                          value: user.uid,
                          trailing: IconButton(
                            onPressed: () => _copyUid(context),
                            tooltip: 'Salin User ID',
                            icon: Icon(
                              Icons.copy_rounded,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: () => _confirmSignOut(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.error,
                      backgroundColor: colorScheme.error.withValues(
                        alpha: 0.06,
                      ),
                      side: BorderSide(
                        color: colorScheme.error.withValues(alpha: 0.45),
                      ),
                    ),
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Keluar'),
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

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.title,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: semantic.surfaceSubtle,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(
        title,
        style: theme.textTheme.labelMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      trailing: trailing,
    );
  }
}
