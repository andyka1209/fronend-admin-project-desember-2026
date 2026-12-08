import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/report_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTimeRange _range = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 6)),
    end: DateTime.now(),
  );
  String _gran = 'day';
  List<RevenueRow> _rows = [];
  bool _loading = true;
  String? _error;

  static const _periods = <(String, String)>[
    ('day', 'Harian'),
    ('month', 'Bulanan'),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await AdminService.revenue(_range.start, _range.end, _gran);
      if (!mounted) return;
      setState(() {
        _rows = rows;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errText(e);
        _loading = false;
      });
    }
  }

  Future<void> _pickRange() async {
    final r = await pickRange(context, _range);
    if (r == null) return;
    setState(() => _range = r);
    _load();
  }

  /// Unduh CSV: teks CSV dari backend disalin ke clipboard (tempel ke Excel).
  Future<void> _copyCsv() async {
    try {
      final csv = await AdminService.revenueCsv(
        _range.start,
        _range.end,
        _gran,
      );
      await Clipboard.setData(ClipboardData(text: csv));
      if (!mounted) return;
      showMsg(context, 'CSV disalin ke clipboard');
    } catch (e) {
      if (!mounted) return;
      showMsg(context, errText(e), error: true);
    }
  }

  /// "2026-12-01" -> "01/12" agar label batang muat.
  static String _short(String period) {
    final parts = period.split('-');
    if (parts.length >= 3) return '${parts[2]}/${parts[1]}';
    return period;
  }

  @override
  Widget build(BuildContext context) {
    final total = _rows.fold<double>(0, (s, r) => s + toDouble(r.revenue));
    final totalOrders = _rows.fold<int>(0, (s, r) => s + r.orders);
    final best = _rows.isEmpty
        ? null
        : _rows.reduce(
            (a, b) => toDouble(a.revenue) >= toDouble(b.revenue) ? a : b,
          );
    final average = _rows.isEmpty ? 0.0 : total / max(1, _rows.length);
    final selectedPeriod = _periods
        .firstWhere((p) => p.$1 == _gran, orElse: () => _periods.first)
        .$2;
    final rangeLabel =
        '${Fmt.date(_range.start.toIso8601String())} - ${Fmt.date(_range.end.toIso8601String())}';

    return AppReportView(
      title: 'Laporan pendapatan',
      subtitle: rangeLabel,
      isLoading: _loading,
      errorMessage: _error,
      onRetry: _load,
      onRefresh: _load,
      headerAction: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Pilih rentang tanggal',
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range_rounded),
          ),
          IconButton(
            tooltip: 'Salin CSV',
            onPressed: _copyCsv,
            icon: const Icon(Icons.copy_rounded),
          ),
        ],
      ),
      periods: [for (final p in _periods) p.$2],
      selectedPeriod: selectedPeriod,
      onPeriodSelected: (label) {
        setState(() => _gran = _periods.firstWhere((p) => p.$2 == label).$1);
        _load();
      },
      summary: _rows.isEmpty
          ? const []
          : [
              AppStatData(
                label: 'Total pendapatan',
                value: Fmt.rupiah(total),
                icon: Icons.payments_outlined,
                caption: '$totalOrders pesanan',
              ),
              AppStatData(
                label: 'Rata-rata / periode',
                value: Fmt.rupiah(average),
                icon: Icons.trending_up_rounded,
                tone: AppStatusType.primary,
              ),
              AppStatData(
                label: 'Periode terbaik',
                value: best == null ? '-' : Fmt.rupiah(best.revenue),
                icon: Icons.emoji_events_outlined,
                caption: best?.period,
                tone: AppStatusType.success,
              ),
              AppStatData(
                label: 'Jumlah periode',
                value: '${_rows.length}',
                icon: Icons.calendar_view_day_rounded,
                caption: _gran == 'day' ? 'Harian' : 'Bulanan',
                tone: AppStatusType.neutral,
              ),
            ],
      charts: _rows.isEmpty
          ? const []
          : [
              AppChartData(
                title: 'Tren pendapatan',
                subtitle: 'Total ${Fmt.rupiah(total)}',
                valueFormatter: Fmt.rupiah,
                points: [
                  for (final r in _rows)
                    AppChartPoint(_short(r.period), toDouble(r.revenue)),
                ],
              ),
            ],
      detailsTitle: 'Ringkasan',
      details: _rows.isEmpty
          ? const []
          : [
              AppInfoData('Periode', rangeLabel),
              AppInfoData('Granularitas', selectedPeriod),
              AppInfoData('Total pesanan', '$totalOrders'),
              AppInfoData(
                'Total pendapatan',
                Fmt.rupiah(total),
                emphasize: true,
              ),
            ],
      breakdownTitle: 'Rincian per periode',
      breakdown: [
        for (final r in _rows)
          AppRowData(
            title: r.period,
            subtitle: '${r.orders} pesanan',
            trailing: Fmt.rupiah(r.revenue),
            icon: Icons.calendar_today_outlined,
          ),
      ],
    );
  }
}
