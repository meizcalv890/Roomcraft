import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const forest = Color(0xFF242A26);
  static const forestLight = Color(0xFF39463C);
  static const sand = Color(0xFFE6D7B7);
  static const ivory = Color(0xFFF7F5F0);
  static const sage = Color(0xFFA7B4A0);

  // Teks sekunder. 5.6:1 di atas ivory, jadi tetap lolos WCAG AA
  // meski dipakai untuk label kecil.
  static const muted = Color(0xFF5F6459);
  static const line = Color(0xFFE5E2D9);

  // Garis untuk kontrol yang harus terlihat (input, chip, tombol outline).
  // 3:1 di atas putih, sesuai WCAG 1.4.11.
  static const lineStrong = Color(0xFF9C9585);
  static const white = Color(0xFFFFFFFF);
  static const danger = Color(0xFFB94E42);

  // Warna tambahan agar tidak ada nilai hex yang tersebar di widget.
  static const canvas = Color(0xFFF0EEE7);
  static const canvasRoom = Color(0xFFFFFEFA);
  static const gridMinor = Color(0xFFE9E5DB);
  static const gridMajor = Color(0xFFD9D4C8);
  static const sandTint = Color(0xFFEEE9DE);
  static const warningBg = Color(0xFFFFF1D6);
  static const warningBorder = Color(0xFFE8C47C);
  static const warningIcon = Color(0xFF8A5A00);
  static const warningText = Color(0xFF684500);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.forest,
      brightness: Brightness.light,
      surface: AppColors.ivory,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme.copyWith(
        primary: AppColors.forest,
        onPrimary: AppColors.white,
        secondary: AppColors.sage,
        surface: AppColors.ivory,
        error: AppColors.danger,
        // Garis kontrol harus terlihat: 3:1 di atas putih.
        outline: AppColors.lineStrong,
        outlineVariant: AppColors.line,
      ),
      scaffoldBackgroundColor: AppColors.ivory,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ivory,
        foregroundColor: AppColors.forest,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.forest, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.forest,
          foregroundColor: AppColors.white,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.forest,
          minimumSize: const Size(0, 48),
          side: const BorderSide(color: AppColors.lineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      // Chip pilihan: terpilih = pasir hangat + teks forest (bukan blok
      // hijau gelap) supaya tetap kalem dan ikon di dalamnya tetap terbaca.
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.white,
        selectedColor: AppColors.sand,
        side: const BorderSide(color: AppColors.lineStrong),
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.forest,
        ),
        secondaryLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.forest,
        ),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.1,
          color: AppColors.forest,
        ),
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.6,
          color: AppColors.forest,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.forest,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColors.forest,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.55,
          color: AppColors.forest,
        ),
        bodyMedium: TextStyle(
          fontSize: 13,
          height: 1.5,
          color: AppColors.muted,
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.line, thickness: 1),
    );
  }
}
