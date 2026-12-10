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
      title: 'Cancel order?',
      hint: 'Reason (optional)',
      confirmText: 'Cancel order',
    );
    if (reason == null || !mounted) return;
    await _run(() => AdminService.cancelOrder(widget.orderId, reason: reason),
        'Order cancelled');
  }

  Future<void> _flag(bool value) async {
    final ok = await confirmDialog(
      context,
      title: value ? 'Flag as needing refund?' : 'Remove refund flag?',
      message: value
          ? 'The order is added to the manual refund work list.'
          : 'The order is removed from the refund list.',
    );
    if (!ok || !mounted) return;
    await _run(
      () => AdminService.setRefundFlag(widget.orderId, value),
      value ? 'Flagged as needing refund' : 'Refund flag removed',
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
          pageTitle: 'Order details',
          heading: o == null ? 'Loading...' : _orDash(o.orderCode),
          subheading: o == null
              ? null
              : (o.itemName.trim().isEmpty ? null : o.itemName),
          icon: Icons.receipt_long_outlined,
          badge: o == null
              ? null
              : (o.needsRefund ? 'Refund needed' : statusLabel(o.status)),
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
              tooltip: 'Reload',
              onPressed: _reload,
              icon: const Icon(Icons.refresh_rounded),
            ),
          ],
          footer: o == null ? null : _actions(o),
          sections: o == null
              ? const []
              : [
                  AppDetailSection(
                    title: 'Item details',
                    info: [
                      AppInfoData('Type',
                          o.itemKind == 'pool_rental' ? 'Pool rental' : 'Ticket'),
                      AppInfoData('Quantity', '${o.quantity}'),
                      AppInfoData('Unit price', Fmt.rupiah(o.unitPrice)),
                      AppInfoData('Total', Fmt.rupiah(o.totalAmount),
                          emphasize: true),
                      AppInfoData('Visit date', Fmt.date(o.visitDate)),
                      AppInfoData('Time', timeRange),
                      AppInfoData('Created', Fmt.dateTime(o.createdAt)),
                      if (o.notes.trim().isNotEmpty)
                        AppInfoData('Notes', o.notes),
                      if (o.refundReason.trim().isNotEmpty)
                        AppInfoData('Refund reason', o.refundReason),
                    ],
                  ),
                  AppDetailSection(
                    title: 'Payment',
                    info: [
                      AppInfoData('Status',
                          o.paymentStatus.trim().isEmpty
                              ? '-'
                              : statusLabel(o.paymentStatus)),
                      AppInfoData('Method', _orDash(o.paymentMethod)),
                      AppInfoData(
                          'Paid',
                          o.paidAt.trim().isEmpty
                              ? '-'
                              : Fmt.dateTime(o.paidAt)),
                    ],
                  ),
                  AppDetailSection(
                    title: 'Issued tickets',
                    emptyMessage: 'No tickets issued yet.',
                    rows: [
                      for (final t in o.tickets)
                        AppRowData(
                          title: _orDash(t.code),
                          subtitle: t.usedAt.trim().isEmpty
                              ? 'Not used'
                              : 'Used ${Fmt.dateTime(t.usedAt)}',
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
              label: 'Cancel order',
              icon: Icons.cancel_outlined,
              variant: AppButtonVariant.danger,
              onPressed: _cancel,
            ),
          ),
        SizedBox(
          width: 220,
          child: AppButton(
            label: o.needsRefund ? 'Remove refund flag' : 'Flag as needing refund',
            icon: Icons.assignment_return_outlined,
            variant: AppButtonVariant.secondary,
            onPressed: () => _flag(!o.needsRefund),
          ),
        ),
      ],
    );
  }
}
