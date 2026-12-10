import 'package:material_ui/material_ui.dart';

import '../shared/swimease_ui.dart';
import 'cashier_screen.dart';
import 'dashboard_screen.dart';
import 'more_screen.dart';
import 'orders_screen.dart';
import 'pool_bookings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _tabs = [
    AppNavItem(
      label: 'Dashboard',
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard_rounded,
    ),
    AppNavItem(
      label: 'Cashier',
      icon: Icons.qr_code_scanner_outlined,
      selectedIcon: Icons.qr_code_scanner_rounded,
    ),
    AppNavItem(
      label: 'Orders',
      icon: Icons.receipt_long_outlined,
      selectedIcon: Icons.receipt_long_rounded,
    ),
    AppNavItem(
      label: 'Reservations',
      icon: Icons.event_available_outlined,
      selectedIcon: Icons.event_available_rounded,
    ),
    AppNavItem(
      label: 'More',
      icon: Icons.menu_rounded,
      selectedIcon: Icons.menu_open_rounded,
    ),
  ];

  int _index = 0;
  int _direction = 1;
  final Set<int> _visited = {0};

  Widget _page(int i) {
    switch (i) {
      case 0:
        return DashboardScreen(onSeeOrders: () => _select(2));
      case 1:
        return const CashierScreen();
      case 2:
        return const OrdersScreen();
      case 3:
        return const PoolBookingsScreen();
      default:
        return const MoreScreen();
    }
  }

  void _select(int i) {
    if (i == _index) return;
    setState(() {
      // Arah animasi mengikuti posisi tab: tab berikutnya meluncur dari kanan,
      // tab sebelumnya dari kiri.
      _direction = i > _index ? 1 : -1;
      _index = i;
      _visited.add(i);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tab lama tetap hidup (state, scroll, isian form) di lapisan bawah,
    // tab baru meluncur + memudar masuk dari arah tab tujuan.
    final body = AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final incoming = child.key == ValueKey<int>(_index);
        final begin = Offset(0.08 * (incoming ? _direction : -_direction), 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: begin,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_index),
        child: IndexedStack(
          index: _index,
          children: [
            for (var i = 0; i < _tabs.length; i++)
              _visited.contains(i) ? _page(i) : const SizedBox.shrink(),
          ],
        ),
      ),
    );

    // Layar lebar: rail samping berbentuk kartu. Sempit: navigasi bawah mengambang.
    if (MediaQuery.sizeOf(context).width >= 840) {
      return Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(gradient: AppColors.pageGradient),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: AppColors.softShadow,
                    ),
                    child: NavigationRail(
                      selectedIndex: _index,
                      onDestinationSelected: _select,
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: Colors.transparent,
                      indicatorColor: AppColors.accentSoft,
                      selectedIconTheme: const IconThemeData(
                        color: AppColors.accent,
                      ),
                      unselectedIconTheme: const IconThemeData(
                        color: AppColors.textSecondary,
                      ),
                      selectedLabelTextStyle: const TextStyle(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                      unselectedLabelTextStyle: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      destinations: [
                        for (final t in _tabs)
                          NavigationRailDestination(
                            icon: Icon(t.icon),
                            selectedIcon: Icon(t.selectedIcon ?? t.icon),
                            label: Text(t.label),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: body,
      bottomNavigationBar: AppBottomNav(
        items: _tabs,
        currentIndex: _index,
        onTap: _select,
      ),
    );
  }
}
