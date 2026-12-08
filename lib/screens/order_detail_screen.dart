import 'package:material_ui/material_ui.dart';

import '../models/order_models.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<OrderDetail> _future = AdminService.orderDetail(widget.orderId);

  void _reload() =>
      setState(() => _future = AdminService.orderDetail(widget.orderId));

  // Jalankan aksi, tampilkan hasilnya, lalu kembali ke daftar (daftar ikut refresh).
  Future<void> _run(Future<void> Function() action, String okMsg) async {
    try {
      await action();
      if (!mounted) return;
      showMsg(context, okMsg);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      showMsg(context, errText(e), error: true);
    }
  }

  Future<void> _cancel() async {
    final reason = await reasonDialog(
      context,
      title: 'Batalkan pesanan?',
      hint: 'Alasan (opsional)',
      confirmText: 'Batalkan pesanan',
    );
    if (reason == null || !mounted) return;
    await _run(() => AdminService.cancelOrder(widget.orderId, reason: reason),
        'Pesanan dibatalkan');
  }

  Future<void> _flag(bool value) async {
    final ok = await confirmDialog(
      context,
      title: value ? 'Tandai perlu refund?' : 'Hapus tanda refund?',
      message: value
          ? 'Pesanan masuk daftar kerja refund manual.'
          : 'Pesanan dikeluarkan dari daftar refund.',
    );
    if (!ok || !mounted) return;
    await _run(
      () => AdminService.setRefundFlag(widget.orderId, value),
      value ? 'Ditandai perlu refund' : 'Tanda refund dihapus',
    );
  }

  static String _orDash(String v) => v.trim().isEmpty ? '-' : v;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<OrderDetail>(
      future: _future,
      builder: (context, snap) {
        final loading = snap.connectionState != ConnectionState.done;
        final error = snap.hasError ? errText(snap.error!) : null;
        final o = snap.data;

        final timeRange = (o == null ||
                o.startTime.trim().isEmpty ||
                o.endTime.trim().isEmpty)
            ? '-'
            : '${Fmt.time(o.startTime)} - ${Fmt.time(o.endTime)}';

        return AppDetailView(
          pageTitle: 'Detail pesanan',
          heading: o == null ? 'Memuat...' : _orDash(o.orderCode),
          subheading: o == null
              ? null
              : (o.itemName.trim().isEmpty ? null : o.itemName),
          icon: Icons.receipt_long_outlined,
          badge: o == null
              ? null
              : (o.needsRefund ? 'Perlu refund' : statusLabel(o.status)),
          badgeType: o == null
              ? AppStatusType.neutral
              : (o.needsRefund
                  ? AppStatusType.danger
                  : appStatusTypeOf(o.status)),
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
          footer: o == null ? null : _actions(o),
          sections: o == null
              ? const []
              : [
                  AppDetailSection(
                    title: 'Rincian item',
                    info: [
                      AppInfoData('Jenis',
                          o.itemKind == 'pool_rental' ? 'Sewa kolam' : 'Tiket'),
                      AppInfoData('Jumlah', '${o.quantity}'),
                      AppInfoData('Harga satuan', Fmt.rupiah(o.unitPrice)),
                      AppInfoData('Total', Fmt.rupiah(o.totalAmount),
                          emphasize: true),
                      AppInfoData('Tgl kunjungan', Fmt.date(o.visitDate)),
                      AppInfoData('Jam', timeRange),
                      AppInfoData('Dibuat', Fmt.dateTime(o.createdAt)),
                      if (o.notes.trim().isNotEmpty)
                        AppInfoData('Catatan', o.notes),
                      if (o.refundReason.trim().isNotEmpty)
                        AppInfoData('Alasan refund', o.refundReason),
                    ],
                  ),
                  AppDetailSection(
                    title: 'Pembayaran',
                    info: [
                      AppInfoData('Status',
                          o.paymentStatus.trim().isEmpty
                              ? '-'
                              : statusLabel(o.paymentStatus)),
                      AppInfoData('Metode', _orDash(o.paymentMethod)),
                      AppInfoData(
                          'Dibayar',
                          o.paidAt.trim().isEmpty
                              ? '-'
                              : Fmt.dateTime(o.paidAt)),
                    ],
                  ),
                  AppDetailSection(
                    title: 'Tiket terbit',
                    emptyMessage: 'Belum ada tiket yang diterbitkan.',
                    rows: [
                      for (final t in o.tickets)
                        AppRowData(
                          title: _orDash(t.code),
                          subtitle: t.usedAt.trim().isEmpty
                              ? 'Belum dipakai'
                              : 'Dipakai ${Fmt.dateTime(t.usedAt)}',
                          badge: statusLabel(t.status),
                          badgeType: appStatusTypeOf(t.status),
                          icon: Icons.confirmation_number_outlined,
                        ),
                    ],
                  ),
                ],
        );
      },
    );
  }

  /// Aksi berbahaya diberi warna tegas; yang aman tetap netral.
  Widget _actions(OrderDetail o) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: [
        if (o.cancellable)
          SizedBox(
            width: 220,
            child: AppButton(
              label: 'Batalkan pesanan',
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.danger,
              onPressed: _cancel,
            ),
          ),
        SizedBox(
          width: 220,
          child: AppButton(
            label: o.needsRefund ? 'Hapus tanda refund' : 'Tandai perlu refund',
            icon: Icons.assignment_return_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => _flag(!o.needsRefund),
          ),
        ),
      ],
    );
  }
}
