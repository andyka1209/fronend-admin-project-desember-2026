// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swimease_admin/main.dart';

void main() {
  // Tanpa sesi tersimpan, aplikasi harus membuka layar login.
  testWidgets('menampilkan layar login saat belum ada sesi', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const AdminApp());
    // FutureBuilder menunggu AuthService.restore() selesai.
    await tester.pumpAndSettle();

    expect(find.text('SwimEase Admin'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
