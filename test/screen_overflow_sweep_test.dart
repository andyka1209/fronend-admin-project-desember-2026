import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swimease_admin/config/app_theme.dart';
import 'package:swimease_admin/screens/audit_log_screen.dart';
import 'package:swimease_admin/screens/cashier_screen.dart';
import 'package:swimease_admin/screens/customers_screen.dart';
import 'package:swimease_admin/screens/orders_screen.dart';
import 'package:swimease_admin/screens/payments_screen.dart';
import 'package:swimease_admin/screens/pool_bookings_screen.dart';
import 'package:swimease_admin/screens/report_screen.dart';

/// Sapuan: layar-layar utama tidak boleh meluap pada lebar sempit.
/// Layar ini menampilkan state memuat/galat tanpa backend, tetapi tata letak
/// header, filter, dan navigasi tetap dirender sehingga overflow terdeteksi.
void main() {
  final screens = <String, Widget>{
    'kasir': const CashierScreen(),
    'pesanan': const OrdersScreen(),
    'reservasi': const PoolBookingsScreen(),
    'pelanggan': const CustomersScreen(),
    'pembayaran': const PaymentsScreen(),
    'laporan': const ReportScreen(),
    'audit': const AuditLogScreen(),
  };

  for (final width in const [360.0, 480.0, 608.0]) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} @ ${width.toInt()}', (tester) async {
        SharedPreferences.setMockInitialValues({});
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        final errs = <FlutterErrorDetails>[];
        final old = FlutterError.onError;
        FlutterError.onError = errs.add;

        await tester.pumpWidget(
          MaterialApp(theme: AppTheme.light, home: entry.value),
        );
        await tester.pump(const Duration(milliseconds: 400));
        FlutterError.onError = old;

        expect(
          errs,
          isEmpty,
          reason: errs.map((e) => '${e.exception}').join('\n'),
        );
      });
    }
  }
}
