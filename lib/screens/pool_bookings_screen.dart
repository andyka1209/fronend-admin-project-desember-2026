import 'package:material_ui/material_ui.dart';

import '../models/pool_booking.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/app_paged_view.dart';
import '../widgets/common.dart';

class PoolBookingsScreen extends StatefulWidget {
  const PoolBookingsScreen({super.key});

  @override
  State<PoolBookingsScreen> createState() => _PoolBookingsScreenState();
}

class _PoolBookingsScreenState extends State<PoolBookingsScreen> {
  // "Diajukan" di urutan pertama: itu yang butuh tindakan admin.
  static const _statuses = <(String?, String)>[
    ('requested', 'Diajukan'),
    ('approved', 'Approved'),
    ('completed', 'Selesai'),
    ('rejected', 'Rejected'),
    ('cancelled', 'Dibatalkan'),
    (null, 'All'),
  ];

  String? _status = 'requested';
  int _version = 0;

  Future<void> _open(PoolBooking b) async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BookingSheet(booking: b),
    );
    if (changed == true && mounted) setState(() => _version++);
  }

  @override
  Widget build(BuildContext context) {
    final selectedLabel = _statuses
        .firstWhere((s) => s.$1 == _status, orElse: () => _statuses.first)
        .$2;

    return AppListPageView(
      title: 'Pool reservations',
      subtitle: 'Pool rental requests from customers',
      filters: [for (final s in _statuses) s.$2],
      selectedFilter: selectedLabel,
      onFilterSelected: (label) => setState(() {
        _status = _statuses.firstWhere((s) => s.$2 == label).$1;
        _version++;
      }),
      bodySliver: AppPagedSliver<PoolBooking>(
        key: ValueKey('$_status|$_version'),
        fetch: (p) => AdminService.poolBookings(page: p, status: _status),
        emptyTitle: 'No reservations',
        emptyMessage: 'No requests with this status.',
        emptyIcon: Icons.event_available_outlined,
        itemBuilder: (context, b) => AppRowCard(
          data: AppRowData(
            title: '${b.scheduleName} • ${Fmt.date(b.bookingDate)}',
            subtitle: b.requestCode,
            meta: '${Fmt.time(b.startTime)}-${Fmt.time(b.endTime)} • '
                '${b.participantCount} participants',
            trailing: Fmt.rupiah(b.price),
            badge: statusLabel(b.status),
            badgeType: appStatusTypeOf(b.status),
            icon: Icons.event_available_outlined,
            onTap: () => _open(b),
          ),
        ),
      ),
    );
  }
}

/// Detail reservasi + tombol aksi (hanya untuk status "requested").
class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.booking});

  final PoolBooking booking;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, String okMsg) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      showMsg(context, okMsg);
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMsg(context, errText(e), error: true);
    }
  }

  Future<void> _approve() async {
    final ok = await confirmDialog(
      context,
      title: 'Setujui reservasi?',
      message:
          'The whole pool for this session will be locked and the customer can pay.',
      confirmText: 'Setujui',
    );
    if (!ok || !mounted) return;
    await _run(() => AdminService.approvePoolBooking(widget.booking.id),
        'Reservation approved');
  }

  Future<void> _reject() async {
    final reason = await reasonDialog(
      context,
      title: 'Tolak reservasi?',
      hint: 'Rejection reason (required)',
      required: true,
      confirmText: 'Tolak',
    );
    if (reason == null || !mounted) return;
    await _run(() => AdminService.rejectPoolBooking(widget.booking.id, reason),
        'Reservation rejected');
  }

  @override
  Widget build(BuildContext context) {
    final b = widget.booking;
    final requested = b.status == 'requested';
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    b.requestCode.isEmpty ? '-' : b.requestCode,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                AppStatusBadge(
                  label: statusLabel(b.status),
                  type: appStatusTypeOf(b.status),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppInfoCard(
              items: [
                AppInfoData('Session', b.scheduleName),
                AppInfoData('Date', Fmt.date(b.bookingDate)),
                AppInfoData('Time',
                    '${Fmt.time(b.startTime)} - ${Fmt.time(b.endTime)}'),
                AppInfoData('Duration', '${b.durationHours} hours'),
                AppInfoData('Participants', '${b.participantCount} people'),
                AppInfoData('Rental price', Fmt.rupiah(b.price), emphasize: true),
                if (b.notes.trim().isNotEmpty) AppInfoData('Notes', b.notes),
                if (b.rejectionReason.trim().isNotEmpty)
                  AppInfoData('Rejection reason', b.rejectionReason),
                AppInfoData('Diajukan', Fmt.dateTime(b.createdAt)),
              ],
            ),
            if (requested) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Tolak',
                      icon: Icons.close_rounded,
                      variant: AppButtonVariant.ghost,
                      onPressed: _busy ? null : _reject,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Setujui',
                      icon: Icons.check_rounded,
                      isLoading: _busy,
                      onPressed: _busy ? null : _approve,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
