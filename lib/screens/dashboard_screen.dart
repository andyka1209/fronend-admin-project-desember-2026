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
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 19) return 'Selamat sore';
    return 'Selamat malam';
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
          subtitle: 'Ringkasan operasional hari ini',
          isLoading: loading,
          errorMessage: error,
          onRetry: _reload,
          onRefresh: _refresh,
          headerAction: IconButton(
            tooltip: 'Muat ulang',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
          stats: d == null ? const [] : _stats(d),
          charts: [_trendChart()],
          operationalTitle: 'Operasional kolam',
          operational: d == null ? const [] : _operational(d),
          recentTitle: 'Pesanan menunggu tindakan',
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
      title: 'Pendapatan 7 hari terakhir',
      subtitle: _trendLoading
          ? 'Memuat data...'
          : _trend.isEmpty
              ? 'Belum ada pendapatan pada periode ini'
              : 'Total ${Fmt.rupiah(total)} dari $orders pesanan',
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
        label: 'Pendapatan hari ini',
        value: today,
        icon: Icons.payments_outlined,
        caption: 'Bulan ini $month',
      ),
      AppStatData(
        label: 'Pesanan',
        value: '${toInt(d.orders['total'])}',
        icon: Icons.receipt_long_outlined,
        caption: '${toInt(d.orders['pendingPayment'])} menunggu bayar',
        tone: AppStatusType.primary,
      ),
      AppStatData(
        label: 'Tiket terbit',
        value: '${toInt(d.tickets['total'])}',
        icon: Icons.confirmation_number_outlined,
        caption: '${toInt(d.tickets['unused'])} belum dipakai',
        tone: AppStatusType.success,
      ),
      AppStatData(
        label: 'Perlu refund',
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
        'Okupansi kolam hari ini',
        capacity == 0 ? 'Belum ada sesi' : '$booked / $capacity ($percent%)',
        emphasize: true,
      ),
      AppInfoData('Sesi mendatang', '${toInt(d.pool['upcomingSessions'])} sesi'),
      AppInfoData('Reservasi menunggu', '${toInt(d.poolBookings['pendingApproval'])}'),
      AppInfoData('Reservasi disetujui', '${toInt(d.poolBookings['approved'])}'),
      AppInfoData('Total pelanggan', '${toInt(d.customers['total'])}'),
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
        title: 'Pesanan menunggu pembayaran',
        subtitle: '$pending pesanan belum dibayar',
        icon: Icons.hourglass_bottom_rounded,
        badge: 'Perlu cek',
        badgeType: AppStatusType.warning,
        onTap: widget.onSeeOrders,
      ));
    }
    if (approvals > 0) {
      rows.add(AppRowData(
        title: 'Reservasi kolam menunggu persetujuan',
        subtitle: '$approvals pengajuan sewa kolam',
        icon: Icons.event_available_outlined,
        badge: 'Diajukan',
        badgeType: AppStatusType.warning,
      ));
    }
    if (refund > 0) {
      rows.add(AppRowData(
        title: 'Pesanan perlu refund',
        subtitle: '$refund pesanan dibatalkan setelah dibayar',
        icon: Icons.assignment_return_outlined,
        badge: 'Refund',
        badgeType: AppStatusType.danger,
        onTap: widget.onSeeOrders,
      ));
    }
    if (rows.isEmpty) {
      rows.add(const AppRowData(
        title: 'Semua beres',
        subtitle: 'Tidak ada pesanan atau reservasi yang menunggu tindakan.',
        icon: Icons.task_alt_rounded,
        badge: 'Aman',
        badgeType: AppStatusType.success,
      ));
    }
    return rows;
  }
}
