import 'package:material_ui/material_ui.dart';

import '../models/customer_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/app_paged_view.dart';
import '../widgets/common.dart';
import 'customer_detail_screen.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  // Status backend -> label Indonesia. null = semua.
  static const _statuses = <(String?, String)>[
    (null, 'Semua'),
    ('active', 'Aktif'),
    ('inactive', 'Nonaktif'),
    ('suspended', 'Ditangguhkan'),
  ];

  final _search = TextEditingController();
  String _applied = '';
  String? _status = 'active';
  int _version = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Customer c) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CustomerDetailScreen(customerId: c.id)),
    );
    if (changed == true && mounted) setState(() => _version++);
  }

  AppStatusType _tone(String status) => appStatusTypeOf(status);

  @override
  Widget build(BuildContext context) {
    final filterLabels = [for (final s in _statuses) s.$2];
    final selectedLabel = _statuses
        .firstWhere((s) => s.$1 == _status, orElse: () => _statuses.first)
        .$2;

    return AppListPageView(
      title: 'Pelanggan',
      subtitle: 'Akun pelanggan dan admin',
      searchController: _search,
      searchHint: 'Cari nama atau email',
      onSearchChanged: (v) => setState(() {
        _applied = v.trim();
        _version++;
      }),
      filters: filterLabels,
      selectedFilter: selectedLabel,
      onFilterSelected: (label) => setState(() {
        _status = _statuses.firstWhere((s) => s.$2 == label).$1;
        _version++;
      }),
      bodySliver: AppPagedSliver<Customer>(
        key: ValueKey('$_applied|$_status|$_version'),
        fetch: (p) =>
            AdminService.customers(page: p, search: _applied, status: _status),
        emptyTitle: 'Pelanggan tidak ditemukan',
        emptyMessage: 'Coba ubah kata kunci atau filter status.',
        emptyIcon: Icons.people_outline_rounded,
        itemBuilder: (context, c) => AppRowCard(
          data: AppRowData(
            title: c.name.trim().isEmpty ? '-' : c.name,
            subtitle: c.email.trim().isEmpty ? '-' : c.email,
            meta: c.phone.trim().isEmpty
                ? null
                : '${c.phone}${c.role == 'admin' ? ' • Admin' : ''}',
            avatarName: c.name,
            badge: statusLabel(c.status),
            badgeType: _tone(c.status),
            onTap: () => _open(c),
          ),
        ),
      ),
    );
  }
}
  