import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();
  static const plum = Color(0xFF461D3B); 
  static const grape = Color(0xFF502A51); 
  static const mulberry = Color(0xFF7F2A53);
  static const velvet = Color(0xFFBA70A1);
  static const orchid = Color(0xFFEDD0EC); 
  static const blush = Color(0xFFFBF3FA); 
}
class CycleColors {
  const CycleColors({
    required this.period,
    required this.onPeriod,
    required this.fertile,
    required this.onFertile,
    required this.ovulation,
    required this.onOvulation,
  });

  final Color period, onPeriod, fertile, onFertile, ovulation, onOvulation;

  static const light = CycleColors(
    period: AppColors.mulberry,
    onPeriod: Colors.white,
    fertile: AppColors.orchid,
    onFertile: AppColors.plum,
    ovulation: AppColors.velvet,
    onOvulation: Colors.white,
  );

  static const dark = CycleColors(
    period: AppColors.velvet,
    onPeriod: AppColors.plum,
    fertile: Color(0xFF6A2C55),
    onFertile: AppColors.orchid,
    ovulation: AppColors.orchid,
    onOvulation: AppColors.plum,
  );

  static CycleColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

class AppTheme {
  AppTheme._();

  static const titleFont = 'Aurora';
  static const bodyFont = 'ComicHelvetic';

  static TextStyle title(double size, {Color? color}) =>
      TextStyle(fontFamily: titleFont, fontSize: size, color: color);

  static TextTheme _textTheme() {
    TextStyle h(double s) => TextStyle(fontFamily: titleFont, fontSize: s);
    TextStyle b(double s, [FontWeight w = FontWeight.w400]) =>
        TextStyle(fontFamily: bodyFont, fontSize: s, fontWeight: w);

    return TextTheme(
      displayLarge: h(57),
      displayMedium: h(45),
      displaySmall: h(36),
      headlineLarge: h(32),
      headlineMedium: h(28),
      headlineSmall: h(24),
      titleLarge: h(24),
      titleMedium: b(16),
      titleSmall: b(14),
      bodyLarge: b(16),
      bodyMedium: b(14),
      bodySmall: b(12),
      labelLarge: b(15, FontWeight.w700),
      labelMedium: b(12),
      labelSmall: b(11),
    );
  }

  static ThemeData _base({
    required ColorScheme scheme,
    required Color background,
    required Color card,
    required Color inputFill,
    required Color navBar,
    required Color navIndicator,
  }) {
    final radius = BorderRadius.circular(16);
    const buttonText =
        TextStyle(fontFamily: bodyFont, fontSize: 16, fontWeight: FontWeight.w700);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFont,
      scaffoldBackgroundColor: background,
      textTheme: _textTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: title(28, color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        margin: const EdgeInsets.all(4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        border: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: radius, borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.primary, width: 1.5),
          foregroundColor: scheme.primary,
          textStyle: buttonText,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBar,
        indicatorColor: navIndicator,
        surfaceTintColor: Colors.transparent,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.plum,
        contentTextStyle: TextStyle(fontFamily: bodyFont, color: AppColors.orchid),
      ),
    );
  }

  static final light = _base(
    scheme: ColorScheme.fromSeed(
      seedColor: AppColors.mulberry,
      brightness: Brightness.light,
      primary: AppColors.mulberry,
      onPrimary: Colors.white,
      secondary: AppColors.velvet,
      onSecondary: Colors.white,
      tertiary: AppColors.grape,
      primaryContainer: AppColors.orchid,
      onPrimaryContainer: AppColors.plum,
      secondaryContainer: AppColors.orchid,
      onSecondaryContainer: AppColors.plum,
      surface: AppColors.blush,
      onSurface: AppColors.plum,
    ),
    background: AppColors.blush,
    card: Colors.white,
    inputFill: AppColors.blush,
    navBar: Colors.white,
    navIndicator: AppColors.orchid,
  );

  static final dark = _base(
    scheme: ColorScheme.fromSeed(
      seedColor: AppColors.mulberry,
      brightness: Brightness.dark,
      primary: AppColors.velvet,
      onPrimary: AppColors.plum,
      secondary: AppColors.orchid,
      onSecondary: AppColors.plum,
      tertiary: AppColors.velvet,
      primaryContainer: AppColors.mulberry,
      onPrimaryContainer: AppColors.orchid,
      secondaryContainer: AppColors.mulberry,
      onSecondaryContainer: AppColors.orchid,
      surface: AppColors.plum,
      onSurface: AppColors.orchid,
    ),
    background: AppColors.plum,
    card: AppColors.grape,
    inputFill: AppColors.plum,
    navBar: AppColors.grape,
    navIndicator: AppColors.mulberry,
  );
}
final appThemeMode = ValueNotifier<ThemeMode>(ThemeMode.system);

ThemeMode themeModeFrom(String s) => switch (s) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };