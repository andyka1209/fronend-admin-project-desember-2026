import 'package:material_ui/material_ui.dart';

import '../models/report_models.dart';
import '../services/admin_service.dart';
import '../services/auth_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

/// Dashboard admin: ringkasan pendapatan, pesanan, tiket, dan operasional kolam.
/// Data pendapatan 7 hari diambil dari endpoint laporan yang sama dengan
/// layar Laporan, sehingga angkanya selalu konsisten.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.onSeeOrders});

  /// Dipanggil tombol "Lihat semua" pada aktivitas terbaru.
  final VoidCallback? onSeeOrders;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardStats> _future = AdminService.dashboard();
  List<RevenueRow> _trend = const [];
  bool _trendLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTrend();
  }

  // 7 hari terakhir untuk grafik pendapatan.
  Future<void> _loadTrend() async {
    final now = DateTime.now();
    try {
      final rows = await AdminService.revenue(
        now.subtract(const Duration(days: 6)),
        now,
        'day',
      );
      if (!mounted) return;
      setState(() {
        _trend = rows;
        _trendLoading = false;
      });
    } catch (_) {
      // Grafik gagal dimuat tidak boleh memblokir dashboard.
      if (!mounted) return;
      setState(() => _trendLoading = false);
    }
  }

  void _reload() {
    setState(() => _future = AdminService.dashboard());
    _loadTrend();
  }

  Future<void> _refresh() async {
    _reload();
    await _future;
  }

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Good morning';
    if (hour < 15) return 'Good afternoon';
    if (hour < 19) return 'Good evening';
    return 'Good night';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.currentUser;
    final name = (user?.name ?? '').trim();
    final greeting = name.isEmpty ? _greeting : '$_greeting, $name';

    return FutureBuilder<DashboardStats>(
      future: _future,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        final error = snap.hasError ? errText(snap.error!) : null;
        final d = snap.data;

        return AppDashboardView(
          greeting: greeting,
          subtitle: 'Today\'s operational summary',
          isLoading: loading,
          errorMessage: error,
          onRetry: _reload,
          onRefresh: _refresh,
          headerAction: IconButton(
            tooltip: 'Reload',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          stats: d == null ? const [] : _stats(d),
          charts: [_trendChart()],
          operationalTitle: 'Pool operations',
          operational: d == null ? const [] : _operational(d),
          recentTitle: 'Orders needing attention',
          recent: d == null ? const [] : _attention(d),
          onSeeAllRecent: widget.onSeeOrders,
        );
      },
    );
  }

  // ── Pemetaan data backend -> model view ──────────────────────────────

  /// "2026-12-01" -> "01/12"; label panjang tidak muat di bawah batang.
  static String _shortPeriod(String period) {
    final parts = period.split('-');
    if (parts.length >= 3) return '${parts[2]}/${parts[1]}';
    return period;
  }

  AppChartData _trendChart() {
    final total = _trend.fold<double>(0, (s, r) => s + toDouble(r.revenue));
    final orders = _trend.fold<int>(0, (s, r) => s + r.orders);
    return AppChartData(
      title: 'Revenue over the last 7 days',
      subtitle: _trendLoading
          ? 'Loading data...'
          : _trend.isEmpty
              ? 'No revenue in this period'
              : 'Total ${Fmt.rupiah(total)} from $orders orders',
      valueFormatter: Fmt.rupiah,
      points: [
        for (final r in _trend)
          AppChartPoint(_shortPeriod(r.period), toDouble(r.revenue)),
      ],
    );
  }

  List<AppStatData> _stats(DashboardStats d) {
    final today = Fmt.rupiah(d.revenue['today']);
    final month = Fmt.rupiah(d.revenue['thisMonth']);
    return [
      AppStatData(
        label: 'Revenue today',
        value: today,
        icon: Icons.payments_outlined,
        caption: 'Bulan ini $month',
      ),
      AppStatData(
        label: 'Orders',
        value: '${toInt(d.orders['total'])}',
        icon: Icons.receipt_long_outlined,
        caption: '${toInt(d.orders['pendingPayment'])} awaiting payment',
        tone: AppStatusType.primary,
      ),
      AppStatData(
        label: 'Tickets issued',
        value: '${toInt(d.tickets['total'])}',
        icon: Icons.confirmation_number_outlined,
        caption: '${toInt(d.tickets['unused'])} not yet used',
        tone: AppStatusType.success,
      ),
      AppStatData(
        label: 'Refunds needed',
        value: '${toInt(d.orders['needsRefund'])}',
        icon: Icons.assignment_return_outlined,
        caption: 'Tindak lanjut manual',
        tone: toInt(d.orders['needsRefund']) > 0
            ? AppStatusType.danger
            : AppStatusType.neutral,
      ),
    ];
  }

  List<AppInfoData> _operational(DashboardStats d) {
    final booked = toInt(d.pool['booked']);
    final capacity = toInt(d.pool['capacity']);
    final percent = toInt(d.pool['percent']);
    return [
      AppInfoData(
        'Pool occupancy today',
        capacity == 0 ? 'No sessions yet' : '$booked / $capacity ($percent%)',
        emphasize: true,
      ),
      AppInfoData('Upcoming sessions', '${toInt(d.pool['upcomingSessions'])} sessions'),
      AppInfoData('Pending reservations', '${toInt(d.poolBookings['pendingApproval'])}'),
      AppInfoData('Approved reservations', '${toInt(d.poolBookings['approved'])}'),
      AppInfoData('Total customers', '${toInt(d.customers['total'])}'),
    ];
  }

  /// Baris yang benar-benar butuh perhatian admin, bukan sekadar angka.
  List<AppRowData> _attention(DashboardStats d) {
    final rows = <AppRowData>[];
    final pending = toInt(d.orders['pendingPayment']);
    final refund = toInt(d.orders['needsRefund']);
    final approvals = toInt(d.poolBookings['pendingApproval']);

    if (pending > 0) {
      rows.add(AppRowData(
        title: 'Orders awaiting payment',
        subtitle: '$pending orders not yet paid',
        icon: Icons.hourglass_bottom_rounded,
        badge: 'Needs review',
        badgeType: AppStatusType.warning,
        onTap: widget.onSeeOrders,
      ));
    }
    if (approvals > 0) {
      rows.add(AppRowData(
        title: 'Pool reservations awaiting approval',
        subtitle: '$approvals pool rental requests',
        icon: Icons.event_available_outlined,
        badge: 'Diajukan',
        badgeType: AppStatusType.warning,
      ));
    }
    if (refund > 0) {
      rows.add(AppRowData(
        title: 'Orders needing refund',
        subtitle: '$refund orders cancelled after payment',
        icon: Icons.assignment_return_outlined,
        badge: 'Refund',
        badgeType: AppStatusType.danger,
        onTap: widget.onSeeOrders,
      ));
    }
    if (rows.isEmpty) {
      rows.add(const AppRowData(
        title: 'All clear',
        subtitle: 'No orders or reservations need attention.',
        icon: Icons.task_alt_rounded,
        badge: 'Aman',
        badgeType: AppStatusType.success,
      ));
    }
    return rows;
  }
}
