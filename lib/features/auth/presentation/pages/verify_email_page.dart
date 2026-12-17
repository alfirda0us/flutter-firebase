import 'package:auth/core/services/session_storage_service.dart';
import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/core/utils/app_snackbar.dart';
import 'package:auth/features/auth/presentation/widgets/auth_shell.dart';
import 'package:auth/features/auth/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/// Halaman verifikasi email sebelum pengguna diizinkan masuk ke halaman utama.
class VerifyEmailPage extends StatefulWidget {
  /// Membuat [VerifyEmailPage] untuk [user] yang belum memverifikasi emailnya.
  const VerifyEmailPage({
    super.key,
    required this.user,
    this.authService,
    this.sessionStorage,
  });

  /// Data pengguna Firebase yang sedang login.
  final User user;

  /// Service autentikasi Firebase.
  final AuthService? authService;

  /// Service penyimpanan preferensi sesi lokal.
  final SessionStorageService? sessionStorage;

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  late final AuthService _authService;
  late final SessionStorageService _sessionStorage;
  bool _isChecking = false;
  bool _isResending = false;

  @override
  void initState() {
    super.initState();
    _authService = widget.authService ?? AuthService();
    _sessionStorage = widget.sessionStorage ?? SessionStorageService();
  }

  /// Menyegarkan profil user dari Firebase untuk mengecek apakah email sudah diverifikasi.
  Future<void> _checkVerification() async {
    setState(() => _isChecking = true);
    try {
      final updatedUser = await _authService.reloadCurrentUser();
      if (!mounted) return;
      if (updatedUser == null || !updatedUser.emailVerified) {
        showAppSnackBar(
          context,
          'Email belum terverifikasi. Silakan cek inbox atau folder spam Anda.',
          isError: true,
        );
      }
    } on AuthException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  /// Mengirim ulang tautan verifikasi ke email pengguna.
  Future<void> _resendVerification() async {
    setState(() => _isResending = true);
    try {
      await _authService.sendEmailVerification();
      if (mounted) {
        showAppSnackBar(context, 'Email verifikasi berhasil dikirim ulang.');
      }
    } on AuthException catch (e) {
      if (mounted) showAppSnackBar(context, e.message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  /// Mengeluarkan pengguna dan membersihkan sesi lokal agar dapat login dengan akun lain.
  Future<void> _signOut() async {
    await _sessionStorage.clearSessionOnSignOut();
    await _authService.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return AuthShell(
      appBar: AppBar(
        title: const Text('Verifikasi Email'),
        actions: [
          IconButton(
            onPressed: _signOut,
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      icon: Icons.mark_email_unread_outlined,
      badgeColor: theme.colorScheme.secondary,
      title: 'Verifikasi Email Anda',
      subtitle: 'Klik tautan verifikasi yang telah kami kirim ke kotak masuk Anda.',
      footer: TextButton(
        onPressed: _signOut,
        child: const Text('Keluar / Ganti Akun'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: semantic.surfaceSubtle,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: semantic.borderSubtle),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.alternate_email_rounded,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    widget.user.email ?? '-',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _isChecking ? null : _checkVerification,
            icon: _isChecking
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
            label: const Text('Saya Sudah Verifikasi'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _isResending ? null : _resendVerification,
            icon: const Icon(Icons.send_outlined, size: 18),
            label: Text(_isResending ? 'Mengirim...' : 'Kirim Ulang Email'),
          ),
        ],
      ),
    );
  }
}
