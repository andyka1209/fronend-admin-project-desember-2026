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
      title: 'Sign out of account?',
      message: 'You will need to sign in again to use the app.',
      confirmText: 'Sign out',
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
      title: 'More',
      profileName: (user?.name ?? '').trim().isEmpty ? 'Admin' : user!.name,
      profileSubtitle: user?.email ?? '-',
      footerText: 'SwimEase Admin • v1.0.0',
      groups: [
        AppMenuGroup(
          title: 'Manage',
          items: [
            AppMenuItem(
              label: 'Catalog',
              subtitle: 'Categories, tickets, and schedules',
              icon: Icons.category_outlined,
              onTap: () => _go(context, const CatalogScreen()),
            ),
            AppMenuItem(
              label: 'Customers',
              subtitle: 'Customer and admin accounts',
              icon: Icons.people_outline,
              onTap: () => _go(context, const CustomersScreen()),
            ),
            AppMenuItem(
              label: 'Payments',
              subtitle: 'Order payment history',
              icon: Icons.payments_outlined,
              onTap: () => _go(context, const PaymentsScreen()),
            ),
          ],
        ),
        AppMenuGroup(
          title: 'Reports & monitoring',
          items: [
            AppMenuItem(
              label: 'Revenue report',
              subtitle: 'Daily and monthly trends',
              icon: Icons.bar_chart_outlined,
              onTap: () => _go(context, const ReportScreen()),
            ),
            AppMenuItem(
              label: 'Audit log',
              subtitle: 'System activity history',
              icon: Icons.history_rounded,
              onTap: () => _go(context, const AuditLogScreen()),
            ),
          ],
        ),
        AppMenuGroup(
          title: 'Account',
          items: [
            AppMenuItem(
              label: 'Sign out',
              subtitle: 'End the session on this device',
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
