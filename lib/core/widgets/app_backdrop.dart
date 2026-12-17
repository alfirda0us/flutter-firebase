import 'package:auth/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Latar belakang bergaya sleek dengan efek pendar aksen halus di bagian atas layar.
class AppBackdrop extends StatelessWidget {
  /// Membuat [AppBackdrop] yang membungkus [child].
  const AppBackdrop({super.key, required this.child});

  /// Konten utama yang ditampilkan di atas latar.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.0, -1.05),
                radius: 1.25,
                colors: [
                  semantic.accentGlow.withValues(alpha: isDark ? 0.22 : 0.10),
                  colorScheme.secondary.withValues(alpha: isDark ? 0.06 : 0.03),
                  colorScheme.surface,
                ],
                stops: const [0.0, 0.45, 1.0],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
