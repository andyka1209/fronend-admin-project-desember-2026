import 'package:material_ui/material_ui.dart';

import '../models/order_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/app_paged_view.dart';
import '../widgets/common.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  // Urutan = urutan chip. null = semua status.
  static const _statuses = <(String?, String)>[
    (null, 'Semua'),
    ('pending_payment', 'Menunggu bayar'),
    ('paid', 'Lunas'),
    ('completed', 'Selesai'),
    ('cancelled', 'Dibatalkan'),
    ('expired', 'Kedaluwarsa'),
    ('refunded', 'Refund'),
  ];

  final _search = TextEditingController();
  String _applied = '';
  String? _status;
  bool _needsRefund = false;
  DateTimeRange? _range;
  int _version = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _refresh() => setState(() => _version++);

  Future<void> _open(OrderItem o) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
    );
    if (changed == true && mounted) _refresh();
  }

  Future<void> _pickRange() async {
    final r = await pickRange(context, _range);
    if (r != null && mounted) {
      setState(() {
        _range = r;
        _version++;
      });
    }
  }

  /// Tombol "semua/tanggal + perlu refund" ditaruh di atas daftar.
  Widget _extraFilters(BuildContext context) {
    final rangeLabel = _range == null
        ? 'Semua tanggal'
        : '${Fmt.date(_range!.start.toIso8601String())} - ${Fmt.date(_range!.end.toIso8601String())}';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        InputChip(
          avatar: const Icon(Icons.date_range_rounded, size: 18),
          label: Text(rangeLabel),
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
        FilterChip(
          label: const Text('Perlu refund'),
          selected: _needsRefund,
          onSelected: (v) => setState(() {
            _needsRefund = v;
            _version++;
          }),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _statuses
        .firstWhere((s) => s.$1 == _status, orElse: () => _statuses.first)
        .$2;

    return AppListPageView(
      title: 'Pesanan',
      subtitle: 'Transaksi tiket dan sewa kolam',
      searchController: _search,
      searchHint: 'Cari kode, item, atau email',
      onSearchChanged: (v) => setState(() {
        _applied = v.trim();
        _version++;
      }),
      topExtra: _extraFilters(context),
      filters: [for (final s in _statuses) s.$2],
      selectedFilter: selectedLabel,
      onFilterSelected: (label) => setState(() {
        _status = _statuses.firstWhere((s) => s.$2 == label).$1;
        _version++;
      }),
      bodySliver: AppPagedSliver<OrderItem>(
        key: ValueKey('$_applied|$_status|$_needsRefund|$_range|$_version'),
        fetch: (p) => AdminService.orders(
          page: p,
          search: _applied,
          status: _status,
          needsRefund: _needsRefund,
          from: _range?.start,
          to: _range?.end,
        ),
        emptyTitle: 'Tidak ada pesanan',
        emptyMessage: 'Coba ubah kata kunci, status, atau rentang tanggal.',
        emptyIcon: Icons.receipt_long_outlined,
        itemBuilder: (context, o) {
          final qty = o.quantity > 1 ? ' × ${o.quantity}' : '';
          return AppRowCard(
            data: AppRowData(
              title: '${o.itemName.isEmpty ? '-' : o.itemName}$qty',
              subtitle: o.orderCode,
              meta: '${o.userName.isEmpty ? o.userEmail : o.userName} • '
                  '${Fmt.dateTime(o.createdAt)}',
              trailing: Fmt.rupiah(o.totalAmount),
              badge: o.needsRefund
                  ? 'Perlu refund'
                  : statusLabel(o.status),
              badgeType: o.needsRefund
                  ? AppStatusType.danger
                  : appStatusTypeOf(o.status),
              icon: Icons.receipt_long_outlined,
              onTap: () => _open(o),
            ),
          );
        },
      ),
    );
  }
}
