import 'package:auth/core/theme/app_theme.dart';
import 'package:auth/core/widgets/app_backdrop.dart';
import 'package:flutter/material.dart';

/// Kerangka tata letak terpadu untuk halaman autentikasi (Login, Register, Verifikasi).
class AuthShell extends StatelessWidget {
  /// Membuat [AuthShell] dengan header ikon, judul, subjudul, dan kartu utama.
  const AuthShell({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.appBar,
    this.footer,
    this.badgeColor,
  });

  /// Ikon utama yang ditampilkan dalam emblem di atas judul.
  final IconData icon;

  /// Judul utama halaman.
  final String title;

  /// Teks deskripsi singkat di bawah judul.
  final String subtitle;

  /// Konten form atau aksi yang ditempatkan di dalam kartu permukaan.
  final Widget child;

  /// AppBar opsional (misalnya pada halaman Register dan Verifikasi Email).
  final PreferredSizeWidget? appBar;

  /// Widget footer opsional di bawah kartu utama.
  final Widget? footer;

  /// Warna aksen opsional untuk ikon emblem.
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semantic = context.semanticColors;
    final effectiveBadgeColor = badgeColor ?? colorScheme.primary;

    return Scaffold(
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      body: AppBackdrop(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              effectiveBadgeColor.withValues(alpha: 0.24),
                              colorScheme.secondary.withValues(alpha: 0.12),
                            ],
                          ),
                          border: Border.all(
                            color: effectiveBadgeColor.withValues(alpha: 0.42),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: effectiveBadgeColor.withValues(alpha: 0.20),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(
                          icon,
                          size: 30,
                          color: effectiveBadgeColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      title,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        height: 1.45,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: semantic.surfaceElevated,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: semantic.borderSubtle),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: theme.brightness == Brightness.dark
                                  ? 0.34
                                  : 0.06,
                            ),
                            blurRadius: 28,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: child,
                    ),
                    if (footer != null) ...[
                      const SizedBox(height: 20),
                      footer!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
