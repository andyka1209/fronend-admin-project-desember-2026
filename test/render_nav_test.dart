import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swimease_admin/config/app_theme.dart';
import 'package:swimease_admin/screens/home_screen.dart';
import 'package:swimease_admin/shared/widgets/app_data_widgets.dart';

void main() {
  for (final size in const [Size(360, 780), Size(390, 844), Size(608, 790)]) {
    testWidgets('inspect ${size.width.toInt()}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 400));

      final navFinder = find.byType(AppBottomNav);
      final rect = tester.getRect(navFinder);
      final scaff = tester.getRect(find.byType(Scaffold).first);
      // ignore: avoid_print
      print('$size -> scaffold=$scaff nav=$rect');
      // ignore: avoid_print
      print(
        '  nav at bottom? ${rect.bottom <= scaff.bottom + 0.5 && rect.top > scaff.height * 0.6}',
      );
    });
  }
}
