import 'package:material_ui/material_ui.dart';

// Warna aplikasi. Satu aksen biru; hijau/kuning/merah/abu khusus status.
class AppColors {
  static const Color accent = Color(0xFF1F7AE8); // biru utama
  static const Color accentLight = Color(0xFF4DAEFF); // biru langit
  static const Color accentSoft = Color(0xFFE3F1FF); // biru sangat muda
  static const Color ink = Color(0xFF0E2A47); // teks tegas
  static const Color background = Color(0xFFEFF6FF);
  static const Color textPrimary = ink;
  static const Color textSecondary = Color(0xFF5B6E86);
  static const Color divider = Color(0xFFDCEAFA);
  static const Color border = divider;

  // Alias lama: dipertahankan supaya semua file lain tetap jalan.
  static const Color surfaceColor = Colors.white;
  static const Color navy = accent;
  static const Color skyBlue = accentLight;
  static const Color softBlue = accentSoft;
  static const Color lightBlue = Color(0xFFCFE6FF);

  // Warna status: teks (tua) dan latar (muda)
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFA16207);
  static const Color warningSoft = Color(0xFFFEF9C3);
  static const Color danger = Color(0xFFB91C1C);
  static const Color dangerSoft = Color(0xFFFEE2E2);
  static const Color error = danger;
  static const Color neutral = Color(0xFF4B5563);
  static const Color neutralSoft = Color(0xFFF3F4F6);

  // Gradien & bayangan khas desain baru
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentLight, accent],
  );
  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEF7A7A), Color(0xFFD13B3B)],
  );
  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFC9E4FF), Color(0xFFE4F1FF), background],
    stops: [0, 0.4, 1],
  );
  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x141F7AE8), blurRadius: 24, offset: Offset(0, 8)),
  ];

  static Color statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'approved':
      case 'active':
      case 'completed':
        return success;
      case 'pending':
      case 'pending_payment':
      case 'requested':
      // Refund = sudah dibayar lalu dibatalkan: perlu tindak lanjut, bukan
      // kegagalan sistem. Ditampilkan kuning, bukan merah.
      case 'refunded':
        return warning;
      case 'cancelled':
      case 'rejected':
      case 'expired':
      case 'failed':
      case 'suspended':
        return danger;
      default:
        return neutral;
    }
  }

  static Color statusSoftColor(String status) {
    final c = statusColor(status);
    if (c == success) return successSoft;
    if (c == warning) return warningSoft;
    if (c == danger) return dangerSoft;
    return neutralSoft;
  }
}

class AppTheme {
  static const double radius = 16; // tombol, input, kotak kecil
  static const double cardRadius = 24; // kartu

  static ThemeData get light {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );

    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return ThemeData(
      useMaterial3: true,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
      ),
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accent,
        primary: AppColors.accent,
        surface: Colors.white,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: AppColors.divider),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.divider,
        thickness: 1,
        space: 40,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: const TextStyle(color: AppColors.textSecondary),
        border: border(AppColors.divider),
        enabledBorder: border(AppColors.divider),
        focusedBorder: border(AppColors.accent, 1.6),
        errorBorder: border(AppColors.danger),
        focusedErrorBorder: border(AppColors.danger, 1.6),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: StadiumBorder(),
      ),
      // Tab berbentuk pill (dipakai layar Katalog)
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          gradient: AppColors.brandGradient,
          borderRadius: BorderRadius.circular(16),
        ),
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: AppColors.accentSoft,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
