import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swimease_admin/config/app_theme.dart';
import 'package:swimease_admin/screens/home_screen.dart';
import 'package:swimease_admin/shared/widgets/app_data_widgets.dart';

/// Regresi navigasi bawah di ukuran HP.
///
/// 1. Tidak boleh overflow (RenderFlex) — dulu label tab aktif tidak fleksibel.
/// 2. Harus benar-benar berada di BOTTOM: `AnimatedAlign` di dalam
///    `Scaffold.bottomNavigationBar` mengisi seluruh tinggi layar bila tinggi
///    tidak dikunci, sehingga nav setinggi layar dan body jadi 0 tinggi.
void main() {
  for (final size in const [
    Size(608, 790),
    Size(568, 790),
    Size(360, 740),
    Size(320, 640),
  ]) {
    testWidgets('bottom nav ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final errs = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = errs.add;

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 400));

      // Navigasi harus strip pendek yang menempel di bawah, bukan setinggi
      // layar (body jadi 0 tinggi).
      final nav = tester.getRect(find.byType(AppBottomNav));
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      expect(
        nav.height,
        lessThan(120),
        reason: 'nav setinggi layar: $nav (scaffold $scaffold)',
      );
      expect(nav.bottom, closeTo(scaffold.bottom, 1));

      // Setiap tab, karena label terpanjang ada di tab yang berbeda.
      for (var i = 1; i < 5; i++) {
        final item = find.byType(Semantics);
        // Ketuk ikon tab ke-i lewat posisi horizontal slot-nya.
        await tester.tapAt(
          Offset(size.width * (i + 0.5) / 5, size.height - 40),
        );
        await tester.pump(const Duration(milliseconds: 400));
        expect(item, findsWidgets);
      }
      FlutterError.onError = old;

      expect(errs, isEmpty, reason: errs.map((e) => '${e.exception}').join('\n'));
    });
  }
}
