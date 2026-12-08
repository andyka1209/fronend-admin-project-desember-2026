import 'package:material_ui/material_ui.dart';

import '../models/order_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/app_paged_view.dart';
import '../widgets/common.dart';

class PaymentsScreen extends StatefulWidget {
  const PaymentsScreen({super.key});

  @override
  State<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends State<PaymentsScreen> {
  static const _statuses = <(String?, String)>[
    (null, 'Semua'),
    ('paid', 'Lunas'),
    ('pending', 'Menunggu'),
    ('failed', 'Gagal'),
    ('expired', 'Kedaluwarsa'),
    ('refunded', 'Refund'),
    ('paid_unfulfilled', 'Gagal dipenuhi'),
  ];

  String? _status;
  DateTimeRange? _range;
  int _version = 0;

  Future<void> _pickRange() async {
    final r = await pickRange(context, _range);
    if (r != null && mounted) {
      setState(() {
        _range = r;
        _version++;
      });
    }
  }

  Widget _rangeChip(BuildContext context) {
    final label = _range == null
        ? 'Semua tanggal'
        : '${Fmt.date(_range!.start.toIso8601String())} - ${Fmt.date(_range!.end.toIso8601String())}';
    return Align(
      alignment: Alignment.centerLeft,
      child: InputChip(
        avatar: const Icon(Icons.date_range_rounded, size: 18),
        label: Text(label),
        selected: _range != null,
        onPressed: _pickRange,
        onDeleted: _range == null
            ? null
            : () => setState(() {
                _range = null;
                _version++;
              }),
        deleteIcon: const Icon(Icons.close_rounded, size: 16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _statuses
        .firstWhere((s) => s.$1 == _status, orElse: () => _statuses.first)
        .$2;

    return AppListPageView(
      title: 'Pembayaran',
      subtitle: 'Riwayat pembayaran pesanan',
      topExtra: _rangeChip(context),
      filters: [for (final s in _statuses) s.$2],
      selectedFilter: selectedLabel,
      onFilterSelected: (label) => setState(() {
        _status = _statuses.firstWhere((s) => s.$2 == label).$1;
        _version++;
      }),
      bodySliver: AppPagedSliver<PaymentItem>(
        key: ValueKey('$_status|$_range|$_version'),
        fetch: (p) => AdminService.payments(
          page: p,
          status: _status,
          from: _range?.start,
          to: _range?.end,
        ),
        emptyTitle: 'Tidak ada pembayaran',
        emptyMessage: 'Coba ubah status atau rentang tanggal.',
        emptyIcon: Icons.payments_outlined,
        itemBuilder: (context, p) {
          final paid = p.paidAt.isEmpty ? p.createdAt : p.paidAt;
          return AppRowCard(
            data: AppRowData(
              title: p.orderCode.isEmpty ? '-' : p.orderCode,
              subtitle: p.userEmail.isEmpty ? '-' : p.userEmail,
              meta:
                  '${p.method.isEmpty ? '-' : p.method} • ${Fmt.dateTime(paid)}',
              trailing: Fmt.rupiah(p.amount),
              badge: statusLabel(p.status),
              badgeType: appStatusTypeOf(p.status),
              icon: Icons.payments_outlined,
            ),
          );
        },
      ),
    );
  }
}
