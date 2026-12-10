import 'package:material_ui/material_ui.dart';

import '../models/customer_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

class CustomerDetailScreen extends StatefulWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  State<CustomerDetailScreen> createState() => _CustomerDetailScreenState();
}

class _CustomerDetailScreenState extends State<CustomerDetailScreen> {
  late Future<CustomerDetail> _future = AdminService.customerDetail(widget.customerId);
  bool _changed = false;

  void _reload() => setState(() => _future = AdminService.customerDetail(widget.customerId));

  Future<void> _changeStatus(String current) async {
    final status = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Change account status'),
        children: [
          for (final s in const [('active', 'Active'), ('inactive', 'Inactive'), ('suspended', 'Suspended')])
            if (s.$1 != current)
              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, s.$1), child: Text(s.$2)),
        ],
      ),
    );
    if (status == null || !mounted) return;
    final reason = await reasonDialog(
      context,
      title: 'Change status to "$status"?',
      hint: 'Reason (optional)',
      confirmText: 'Save',
    );
    if (reason == null || !mounted) return;
    try {
      await AdminService.setCustomerStatus(widget.customerId, status, reason: reason);
      if (!mounted) return;
      _changed = true;
      showMsg(context, 'Status updated');
      _reload();
    } catch (e) {
      if (!mounted) return;
      showMsg(context, errText(e), error: true); // mis. CANNOT_MODIFY_SELF
    }
  }

  @override
  Widget build(BuildContext context) {
    // AppDetailView punya Scaffold sendiri, jadi PopScope membungkusnya.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: FutureBuilder<CustomerDetail>(
        future: _future,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          final error = snap.hasError ? errText(snap.error!) : null;
          final d = snap.data;
          final u = d?.customer;

          return AppDetailView(
            pageTitle: 'Customer details',
            heading: u?.name ?? 'Loading...',
            subheading: u?.email,
            avatarName: u?.name,
            badge: u == null ? null : statusLabel(u.status),
            badgeType: u == null
                ? AppStatusType.neutral
                : appStatusTypeOf(u.status),
            isLoading: loading,
            errorMessage: error,
            onRetry: _reload,
            actions: [
              IconButton(
                tooltip: 'Reload',
                onPressed: _reload,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
            // Tombol aksi ditaruh di bawah kartu profil supaya terlihat
            // tanpa perlu menggulir melewati daftar pesanan.
            footer: u == null
                ? null
                : Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 260,
                      child: AppButton(
                        label: 'Change account status',
                        icon: Icons.manage_accounts_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _changeStatus(u.status),
                      ),
                    ),
                  ),
            sections: [
              AppDetailSection(
                title: 'Contact',
                info: [
                  AppInfoData('Email', _orDash(u?.email)),
                  AppInfoData('Phone', _orDash(u?.phone)),
                  AppInfoData('Address', _orDash(d?.address)),
                  AppInfoData(
                    'Role',
                    u == null
                        ? '-'
                        : (u.role == 'admin' ? 'Admin' : 'Customer'),
                  ),
                  AppInfoData('Registered',
                      d == null ? '-' : Fmt.dateTime(d.createdAt)),
                ],
              ),
              AppDetailSection(
                title: 'Spending summary',
                info: [
                  AppInfoData('Total orders', d == null ? '-' : '${d.totalOrders}'),
                  AppInfoData(
                    'Total spent',
                    d == null ? '-' : Fmt.rupiah(d.totalSpent),
                    emphasize: true,
                  ),
                ],
              ),
              AppDetailSection(
                title: 'Recent orders',
                emptyMessage: 'No orders yet',
                rows: [
                  for (final o in d?.recentOrders ?? const <OrderBrief>[])
                    AppRowData(
                      title: o.itemName.isEmpty ? '-' : o.itemName,
                      subtitle: o.orderCode,
                      meta: Fmt.dateTime(o.createdAt),
                      trailing: Fmt.rupiah(o.totalAmount),
                      badge: statusLabel(o.status),
                      badgeType: appStatusTypeOf(o.status),
                      icon: Icons.receipt_long_outlined,
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // Nilai kosong ditampilkan '-' agar baris tidak terlihat menggantung.
  static String _orDash(String? v) => (v == null || v.trim().isEmpty) ? '-' : v;
}