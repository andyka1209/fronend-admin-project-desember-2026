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
        title: const Text('Ubah status akun'),
        children: [
          for (final s in const [('active', 'Aktif'), ('inactive', 'Nonaktif'), ('suspended', 'Ditangguhkan')])
            if (s.$1 != current)
              SimpleDialogOption(onPressed: () => Navigator.pop(ctx, s.$1), child: Text(s.$2)),
        ],
      ),
    );
    if (status == null || !mounted) return;
    final reason = await reasonDialog(
      context,
      title: 'Ubah status ke "$status"?',
      hint: 'Alasan (opsional)',
      confirmText: 'Simpan',
    );
    if (reason == null || !mounted) return;
    try {
      await AdminService.setCustomerStatus(widget.customerId, status, reason: reason);
      if (!mounted) return;
      _changed = true;
      showMsg(context, 'Status diperbarui');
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
            pageTitle: 'Detail pelanggan',
            heading: u?.name ?? 'Memuat...',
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
                tooltip: 'Muat ulang',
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
                        label: 'Ubah status akun',
                        icon: Icons.manage_accounts_outlined,
                        variant: AppButtonVariant.secondary,
                        onPressed: () => _changeStatus(u.status),
                      ),
                    ),
                  ),
            sections: [
              AppDetailSection(
                title: 'Kontak',
                info: [
                  AppInfoData('Email', _orDash(u?.email)),
                  AppInfoData('Telepon', _orDash(u?.phone)),
                  AppInfoData('Alamat', _orDash(d?.address)),
                  AppInfoData(
                    'Peran',
                    u == null
                        ? '-'
                        : (u.role == 'admin' ? 'Admin' : 'Pelanggan'),
                  ),
                  AppInfoData('Terdaftar',
                      d == null ? '-' : Fmt.dateTime(d.createdAt)),
                ],
              ),
              AppDetailSection(
                title: 'Ringkasan belanja',
                info: [
                  AppInfoData('Total pesanan', d == null ? '-' : '${d.totalOrders}'),
                  AppInfoData(
                    'Total belanja',
                    d == null ? '-' : Fmt.rupiah(d.totalSpent),
                    emphasize: true,
                  ),
                ],
              ),
              AppDetailSection(
                title: 'Pesanan terakhir',
                emptyMessage: 'Belum ada pesanan',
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