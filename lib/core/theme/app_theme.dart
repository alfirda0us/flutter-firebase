import 'package:auth/features/notes/models/note_item.dart';
import 'package:flutter/material.dart';

/// Token warna semantik tambahan untuk mendukung gaya Dark Sleek Productivity
/// sekaligus menjaga kontras optimal pada Light Mode.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  /// Membuat instance [AppSemanticColors].
  const AppSemanticColors({
    required this.surfaceElevated,
    required this.surfaceSubtle,
    required this.borderSubtle,
    required this.borderStrong,
    required this.accentGlow,
    required this.todoColor,
    required this.todoContainer,
    required this.inProgressColor,
    required this.inProgressContainer,
    required this.doneColor,
    required this.doneContainer,
  });

  /// Latar permukaan kartu atau panel yang sedikit lebih tinggi dari canvas.
  final Color surfaceElevated;

  /// Latar halus untuk badge, progress track, dan area input.
  final Color surfaceSubtle;

  /// Garis tepi halus untuk kartu dan container.
  final Color borderSubtle;

  /// Garis tepi lebih tegas untuk fokus atau highlight.
  final Color borderStrong;

  /// Warna pendar halus pada latar atas halaman.
  final Color accentGlow;

  /// Warna aksen status Belum Selesai.
  final Color todoColor;

  /// Warna latar pill status Belum Selesai.
  final Color todoContainer;

  /// Warna aksen status Proses.
  final Color inProgressColor;

  /// Warna latar pill status Proses.
  final Color inProgressContainer;

  /// Warna aksen status Selesai.
  final Color doneColor;

  /// Warna latar pill status Selesai.
  final Color doneContainer;

  /// Mengambil pasangan warna (aksen, latar) untuk [status] catatan.
  ({Color foreground, Color background}) statusColors(NoteStatus status) {
    switch (status) {
      case NoteStatus.todo:
        return (foreground: todoColor, background: todoContainer);
      case NoteStatus.inProgress:
        return (foreground: inProgressColor, background: inProgressContainer);
      case NoteStatus.done:
        return (foreground: doneColor, background: doneContainer);
    }
  }

  @override
  AppSemanticColors copyWith({
    Color? surfaceElevated,
    Color? surfaceSubtle,
    Color? borderSubtle,
    Color? borderStrong,
    Color? accentGlow,
    Color? todoColor,
    Color? todoContainer,
    Color? inProgressColor,
    Color? inProgressContainer,
    Color? doneColor,
    Color? doneContainer,
  }) {
    return AppSemanticColors(
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      borderSubtle: borderSubtle ?? this.borderSubtle,
      borderStrong: borderStrong ?? this.borderStrong,
      accentGlow: accentGlow ?? this.accentGlow,
      todoColor: todoColor ?? this.todoColor,
      todoContainer: todoContainer ?? this.todoContainer,
      inProgressColor: inProgressColor ?? this.inProgressColor,
      inProgressContainer: inProgressContainer ?? this.inProgressContainer,
      doneColor: doneColor ?? this.doneColor,
      doneContainer: doneContainer ?? this.doneContainer,
    );
  }

  @override
  AppSemanticColors lerp(covariant ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      borderSubtle: Color.lerp(borderSubtle, other.borderSubtle, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      accentGlow: Color.lerp(accentGlow, other.accentGlow, t)!,
      todoColor: Color.lerp(todoColor, other.todoColor, t)!,
      todoContainer: Color.lerp(todoContainer, other.todoContainer, t)!,
      inProgressColor: Color.lerp(inProgressColor, other.inProgressColor, t)!,
      inProgressContainer: Color.lerp(
        inProgressContainer,
        other.inProgressContainer,
        t,
      )!,
      doneColor: Color.lerp(doneColor, other.doneColor, t)!,
      doneContainer: Color.lerp(doneContainer, other.doneContainer, t)!,
    );
  }
}

/// Helper akses cepat ke [AppSemanticColors] dari [BuildContext].
extension AppThemeContextX on BuildContext {
  /// Mengembalikan [AppSemanticColors] aktif dengan fallback aman untuk widget terisolasi.
  AppSemanticColors get semanticColors {
    final ext = Theme.of(this).extension<AppSemanticColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? AppTheme.darkSemanticColors
        : AppTheme.lightSemanticColors;
  }
}

/// Konfigurasi tema terpusat untuk Dark Mode dan Light Mode.
abstract final class AppTheme {
  static const darkSemanticColors = AppSemanticColors(
    surfaceElevated: Color(0xFF131926),
    surfaceSubtle: Color(0xFF1A2233),
    borderSubtle: Color(0xFF242E44),
    borderStrong: Color(0xFF374769),
    accentGlow: Color(0xFF6366F1),
    todoColor: Color(0xFFA5B4FC),
    todoContainer: Color(0xFF1E263B),
    inProgressColor: Color(0xFFFBBF24),
    inProgressContainer: Color(0xFF2E2414),
    doneColor: Color(0xFF34D399),
    doneContainer: Color(0xFF112A24),
  );

  static const lightSemanticColors = AppSemanticColors(
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceSubtle: Color(0xFFEEF2F8),
    borderSubtle: Color(0xFFDCE3F0),
    borderStrong: Color(0xFFB8C4DB),
    accentGlow: Color(0xFF4F46E5),
    todoColor: Color(0xFF475569),
    todoContainer: Color(0xFFE8EEF7),
    inProgressColor: Color(0xFFD97706),
    inProgressContainer: Color(0xFFFEF3C7),
    doneColor: Color(0xFF059669),
    doneContainer: Color(0xFFD1FAE5),
  );

  /// Tema gelap utama bergaya Dark Sleek Productivity.
  static ThemeData get dark => _buildTheme(
    brightness: Brightness.dark,
    semantic: darkSemanticColors,
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFF818CF8),
      onPrimary: Color(0xFF090D16),
      primaryContainer: Color(0xFF252D52),
      onPrimaryContainer: Color(0xFFE0E7FF),
      secondary: Color(0xFF22D3EE),
      onSecondary: Color(0xFF061B21),
      secondaryContainer: Color(0xFF142E3A),
      onSecondaryContainer: Color(0xFFCFFAFE),
      tertiary: Color(0xFFFBBF24),
      onTertiary: Color(0xFF241704),
      tertiaryContainer: Color(0xFF2E2414),
      onTertiaryContainer: Color(0xFFFEF3C7),
      error: Color(0xFFFB7185),
      onError: Color(0xFF2D0710),
      errorContainer: Color(0xFF3B121D),
      onErrorContainer: Color(0xFFFFE4E6),
      surface: Color(0xFF0B0F17),
      onSurface: Color(0xFFF1F5F9),
      onSurfaceVariant: Color(0xFF94A3B8),
      surfaceContainerHighest: Color(0xFF1E273B),
      outline: Color(0xFF334155),
      outlineVariant: Color(0xFF242E44),
    ),
  );

  /// Tema terang selaras dengan kontras bersih dan aksen indigo tajam.
  static ThemeData get light => _buildTheme(
    brightness: Brightness.light,
    semantic: lightSemanticColors,
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF4F46E5),
      onPrimary: Color(0xFFFFFFFF),
      primaryContainer: Color(0xFFE0E7FF),
      onPrimaryContainer: Color(0xFF1E1B4B),
      secondary: Color(0xFF0891B2),
      onSecondary: Color(0xFFFFFFFF),
      secondaryContainer: Color(0xFFCFFAFE),
      onSecondaryContainer: Color(0xFF083344),
      tertiary: Color(0xFFD97706),
      onTertiary: Color(0xFFFFFFFF),
      tertiaryContainer: Color(0xFFFEF3C7),
      onTertiaryContainer: Color(0xFF451A03),
      error: Color(0xFFE11D48),
      onError: Color(0xFFFFFFFF),
      errorContainer: Color(0xFFFFE4E6),
      onErrorContainer: Color(0xFF4C0519),
      surface: Color(0xFFF6F8FC),
      onSurface: Color(0xFF0F172A),
      onSurfaceVariant: Color(0xFF64748B),
      surfaceContainerHighest: Color(0xFFE2E8F0),
      outline: Color(0xFFCBD5E1),
      outlineVariant: Color(0xFFDCE3F0),
    ),
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required AppSemanticColors semantic,
  }) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: [semantic],
    );

    final textTheme = base.textTheme.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: semantic.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: semantic.borderSubtle),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: semantic.surfaceSubtle,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
        hintStyle: TextStyle(
          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.72),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: semantic.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: semantic.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          side: BorderSide(color: semantic.borderStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: semantic.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primary.withValues(alpha: 0.16),
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.primary
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: semantic.surfaceElevated,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: semantic.borderSubtle),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: brightness == Brightness.dark
            ? const Color(0xFF1F293D)
            : const Color(0xFF0F172A),
        contentTextStyle: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: semantic.borderSubtle,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
