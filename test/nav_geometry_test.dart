import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swimease_admin/config/app_theme.dart';
import 'package:swimease_admin/screens/home_screen.dart';
import 'package:swimease_admin/shared/widgets/app_data_widgets.dart';

void main() {
  for (final size in const [
    Size(320, 640),
    Size(360, 780),
    Size(390, 844),
    Size(608, 790),
  ]) {
    testWidgets('nav geometry ${size.width.toInt()}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 400));

      final nav = tester.getRect(find.byType(AppBottomNav));
      final scaffold = tester.getRect(find.byType(Scaffold).first);
      // ignore: avoid_print
      print('$size nav=$nav scaffold=$scaffold');

      // Navigasi harus berupa strip pendek yang menempel di bawah.
      expect(nav.height, lessThan(120), reason: 'nav tidak boleh setinggi layar');
      expect(nav.bottom, closeTo(scaffold.bottom, 1), reason: 'nav harus di bawah');
    });
  }
}
