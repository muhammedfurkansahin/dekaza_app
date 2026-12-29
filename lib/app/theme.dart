import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Renkler logodaki kart kırmızısından ve onun koyu vişne tonundan türetildi.
class AppColors extends ThemeExtension<AppColors> {
  final Color page, surface, raised, line, ink, muted, expense, income, cherry;

  /// Kategorik grafik paleti; sıra renk körlüğü denetiminden geçti, değiştirilmemeli.
  final List<Color> series;

  /// Isı haritası rampası: azdan çoğa.
  final List<Color> heat;

  const AppColors({
    required this.page,
    required this.surface,
    required this.raised,
    required this.line,
    required this.ink,
    required this.muted,
    required this.expense,
    required this.income,
    required this.cherry,
    required this.series,
    required this.heat,
  });

  static const light = AppColors(
    page: Color(0xFFF4F1F4),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF4F1F4),
    line: Color(0xFFE6E0E5),
    ink: Color(0xFF2B0D17),
    muted: Color(0xFF75636B),
    expense: Color(0xFFE63946),
    income: Color(0xFF009488),
    cherry: Color(0xFF4A1022),
    series: [
      Color(0xFF257DE0), Color(0xFFF47230), Color(0xFF00B894), Color(0xFFF2A600), //
      Color(0xFFEE7FAC), Color(0xFF008A17), Color(0xFF6A4CE2), Color(0xFFEC4647),
    ],
    heat: [Color(0xFFFBD5D8), Color(0xFFF5A3A9), Color(0xFFEC6A74), Color(0xFFCB2A38), Color(0xFF8E1626)],
  );

  static const dark = AppColors(
    page: Color(0xFF190B11),
    surface: Color(0xFF26141B),
    raised: Color(0xFF341E27),
    line: Color(0xFF442C36),
    ink: Color(0xFFF7ECEF),
    muted: Color(0xFFB9A2AA),
    expense: Color(0xFFF0525E),
    income: Color(0xFF2AA39D),
    cherry: Color(0xFF4A1022),
    series: [
      Color(0xFF338CED), Color(0xFFE76624), Color(0xFF00A888), Color(0xFFD28E05), //
      Color(0xFFE24D8B), Color(0xFF0AAC23), Color(0xFF9887EF), Color(0xFFEB6263),
    ],
    heat: [Color(0xFF5A2430), Color(0xFF85303D), Color(0xFFB13E4B), Color(0xFFDD5C68), Color(0xFFFF9BA2)],
  );

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => t < .5 || other == null ? this : other;
}

extension ThemeX on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
  TextTheme get t => Theme.of(this).textTheme;
}

/// Sayılar ve başlıklar için; gövde metni Onest.
const display = 'Bricolage';

const _tabular = [FontFeature.tabularFigures()];

ThemeData buildTheme(Brightness b) {
  final c = b == Brightness.light ? AppColors.light : AppColors.dark;
  TextStyle on(double s, FontWeight w, {double h = 1.35, Color? color, List<FontFeature>? f}) =>
      TextStyle(fontFamily: 'Onest', fontSize: s, fontWeight: w, height: h, color: color ?? c.ink, fontFeatures: f);
  TextStyle br(double s, {FontWeight w = FontWeight.w700}) =>
      TextStyle(fontFamily: display, fontSize: s, fontWeight: w, height: 1.1, letterSpacing: -s * .015, color: c.ink);

  final text = TextTheme(
    displayLarge: br(52),
    displaySmall: br(34),
    headlineMedium: br(26),
    titleLarge: br(20),
    titleMedium: on(16, FontWeight.w600),
    titleSmall: on(14, FontWeight.w600),
    bodyLarge: on(16, FontWeight.w400),
    bodyMedium: on(14, FontWeight.w400),
    bodySmall: on(12.5, FontWeight.w400, color: c.muted),
    labelLarge: on(15, FontWeight.w600, f: _tabular),
    labelMedium: on(13, FontWeight.w500),
    labelSmall: on(11.5, FontWeight.w500, color: c.muted, f: _tabular),
  );

  final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFFE63946), brightness: b).copyWith(
    primary: c.expense,
    onPrimary: Colors.white,
    surface: c.surface,
    onSurface: c.ink,
    onSurfaceVariant: c.muted,
    outline: c.line,
    outlineVariant: c.line,
    error: c.expense,
    surfaceContainerHighest: c.raised,
  );
  OutlineInputBorder field(Color color, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: w));

  return ThemeData(
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.page,
    fontFamily: 'Onest',
    textTheme: text,
    extensions: [c],
    dividerTheme: DividerThemeData(color: c.line, space: 1, thickness: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: c.page,
      foregroundColor: c.ink,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: text.headlineMedium,
      systemOverlayStyle: b == Brightness.light ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    ),
    dialogTheme: DialogThemeData(backgroundColor: c.surface, surfaceTintColor: Colors.transparent),
    inputDecorationTheme: InputDecorationTheme(
      border: field(c.line),
      enabledBorder: field(c.line),
      focusedBorder: field(c.expense, 1.6),
      labelStyle: text.bodyMedium!.copyWith(color: c.muted),
      hintStyle: text.bodyMedium!.copyWith(color: c.muted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: on(16, FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: c.expense, textStyle: on(14, FontWeight.w600)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.cherry,
      contentTextStyle: on(14, FontWeight.w500, color: Colors.white),
      actionTextColor: const Color(0xFFFFB3B9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
