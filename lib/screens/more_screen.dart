import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';
import 'audit_log_screen.dart';
import 'catalog_screen.dart';
import 'customers_screen.dart';
import 'login_screen.dart';
import 'payments_screen.dart';
import 'report_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  void _go(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: 'Anda harus login lagi untuk memakai aplikasi.',
      confirmText: 'Keluar',
      danger: true,
    );
    if (!ok || !context.mounted) return;
    await AuthService.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    return AppMoreView(
      title: 'Lainnya',
      profileName: (user?.name ?? '').trim().isEmpty ? 'Admin' : user!.name,
      profileSubtitle: user?.email ?? '-',
      footerText: 'SwimEase Admin • v1.0.0',
      groups: [
        AppMenuGroup(
          title: 'Kelola',
          items: [
            AppMenuItem(
              label: 'Katalog',
              subtitle: 'Kategori, tiket, dan jadwal',
              icon: Icons.category_outlined,
              onTap: () => _go(context, const CatalogScreen()),
            ),
            AppMenuItem(
              label: 'Pelanggan',
              subtitle: 'Akun pelanggan dan admin',
              icon: Icons.people_outline,
              onTap: () => _go(context, const CustomersScreen()),
            ),
            AppMenuItem(
              label: 'Pembayaran',
              subtitle: 'Riwayat pembayaran pesanan',
              icon: Icons.payments_outlined,
              onTap: () => _go(context, const PaymentsScreen()),
            ),
          ],
        ),
        AppMenuGroup(
          title: 'Laporan & pemantauan',
          items: [
            AppMenuItem(
              label: 'Laporan pendapatan',
              subtitle: 'Tren harian dan bulanan',
              icon: Icons.bar_chart_outlined,
              onTap: () => _go(context, const ReportScreen()),
            ),
            AppMenuItem(
              label: 'Audit log',
              subtitle: 'Riwayat aktivitas sistem',
              icon: Icons.history_rounded,
              onTap: () => _go(context, const AuditLogScreen()),
            ),
          ],
        ),
        AppMenuGroup(
          title: 'Akun',
          items: [
            AppMenuItem(
              label: 'Keluar',
              subtitle: 'Akhiri sesi di perangkat ini',
              icon: Icons.logout_rounded,
              destructive: true,
              onTap: () => _logout(context),
            ),
          ],
        ),
      ],
    );
  }
}
