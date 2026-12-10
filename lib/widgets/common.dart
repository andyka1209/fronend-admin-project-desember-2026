import 'package:material_ui/material_ui.dart';

import '../config/app_theme.dart';
import '../services/api_service.dart';
import '../services/catalog_service.dart';
import '../shared/widgets/app_states.dart';

// Mengambil pesan yang pas ditampilkan dari error apa pun.
String errText(Object e) {
  if (e is ApiException) {
    return e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message;
  }
  return 'Something went wrong. Please try again.';
}

void showMsg(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), backgroundColor: error ? AppColors.danger : null),
  );
}

const _labels = {
  'pending_payment': 'Awaiting payment',
  'paid': 'Paid',
  'completed': 'Completed',
  'cancelled': 'Cancelled',
  'expired': 'Expired',
  'refunded': 'Refunded',
  'requested': 'Requested',
  'approved': 'Approved',
  'rejected': 'Rejected',
  'active': 'Active',
  'inactive': 'Inactive',
  'suspended': 'Suspended',
  'used': 'Used',
  'failed': 'Failed',
  'pending': 'Pending',
  'paid_unfulfilled': 'Paid, not fulfilled',
};

// Label Indonesia untuk kode status dari backend.
String statusLabel(String status, {String? label}) =>
    label ?? _labels[status] ?? status;

// Status berwarna & keadaan kosong/galat memakai widget desain baru
// (AppStatusBadge, AppEmptyState, AppErrorState) supaya tampilannya seragam.

// Keadaan kosong/gagal untuk daftar yang dimuat manual (bukan lewat PagedList).
Widget emptyStateWidget(String text) => AppEmptyState(title: text);

Widget errorStateWidget(String message, VoidCallback onRetry) =>
    AppErrorState(message: message, onRetry: onRetry);

// Dialog konfirmasi untuk aksi berbahaya.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Yes, continue',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        FilledButton(
          style: danger ? FilledButton.styleFrom(backgroundColor: AppColors.danger) : null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return result ?? false;
}

// Dialog isian alasan. null = dibatalkan, '' = dikosongkan (bila tidak wajib).
Future<String?> reasonDialog(
  BuildContext context, {
  required String title,
  String hint = 'Reason',
  bool required = false,
  String confirmText = 'Send',
}) {
  final ctrl = TextEditingController();
  String? err;
  return showDialog<String>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setS) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(labelText: hint, errorText: err),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final t = ctrl.text.trim();
              if (required && t.length < 3) {
                setS(() => err = 'Reason must be at least 3 characters');
                return;
              }
              Navigator.pop(ctx, t);
            },
            child: Text(confirmText),
          ),
        ],
      ),
    ),
  );
}

Future<DateTimeRange?> pickRange(BuildContext context, DateTimeRange? current) {
  return showDateRangePicker(
    context: context,
    firstDate: DateTime(2024),
    lastDate: DateTime(2100),
    initialDateRange: current,
  );
}



// Soft delete / restore item katalog dengan dialog konfirmasi. true bila berhasil.
Future<bool> toggleActive(
  BuildContext context, {
  required String resource,
  required String id,
  required bool inactive,
  required String name,
}) async {
  final ok = await confirmDialog(
    context,
    title: inactive ? 'Restore item?' : 'Delete item?',
    message: inactive
        ? '$name will be enabled again.'
        : '$name will be deactivated (soft delete) and can be restored later.',
    confirmText: inactive ? 'Restore' : 'Delete',
    danger: !inactive,
  );
  if (!ok || !context.mounted) return false;
  try {
    if (inactive) {
      await CatalogService.restore(resource, id);
    } else {
      await CatalogService.remove(resource, id);
    }
    return true;
  } catch (e) {
    if (context.mounted) showMsg(context, errText(e), error: true);
    return false;
  }
}