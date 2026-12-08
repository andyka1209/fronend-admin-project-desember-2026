import 'package:material_ui/material_ui.dart';

import '../config/app_theme.dart';
import '../services/api_service.dart';
import '../services/catalog_service.dart';

// Mengambil pesan yang pas ditampilkan dari error apa pun.
String errText(Object e) {
  if (e is ApiException) {
    return e.fieldErrors.isNotEmpty ? e.fieldErrors.values.first : e.message;
  }
  return 'Terjadi kesalahan. Coba lagi.';
}

void showMsg(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text), backgroundColor: error ? AppColors.danger : null),
  );
}

const _labels = {
  'pending_payment': 'Menunggu bayar',
  'paid': 'Lunas',
  'completed': 'Selesai',
  'cancelled': 'Dibatalkan',
  'expired': 'Kedaluwarsa',
  'refunded': 'Refund',
  'requested': 'Diajukan',
  'approved': 'Disetujui',
  'rejected': 'Ditolak',
  'active': 'Aktif',
  'inactive': 'Nonaktif',
  'suspended': 'Ditangguhkan',
  'used': 'Dipakai',
  'failed': 'Gagal',
  'pending': 'Menunggu',
  'paid_unfulfilled': 'Lunas, gagal dipenuhi',
};

// Label Indonesia untuk kode status dari backend.
String statusLabel(String status, {String? label}) =>
    label ?? _labels[status] ?? status;

// Label status berwarna (hijau/kuning/merah/abu) lewat AppColors.statusColor.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key, this.label});

  final String status;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bad = status == 'paid_unfulfilled';
    final fg = bad ? AppColors.danger : AppColors.statusColor(status);
    final bg = bad ? AppColors.dangerSoft : AppColors.statusSoftColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        statusLabel(status, label: label),
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView(this.message, this.onRetry, {super.key});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: AppColors.danger, size: 40),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(text, style: const TextStyle(color: AppColors.textSecondary)),
      ),
    );
  }
}

// Baris "label : nilai" untuk halaman detail.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          ),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }
}

// Dialog konfirmasi untuk aksi berbahaya.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Ya, lanjutkan',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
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
  String hint = 'Alasan',
  bool required = false,
  String confirmText = 'Kirim',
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
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final t = ctrl.text.trim();
              if (required && t.length < 3) {
                setS(() => err = 'Alasan minimal 3 karakter');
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

// Menu titik tiga: Ubah / Hapus (atau Pulihkan bila sudah dihapus).
class ItemMenu extends StatelessWidget {
  const ItemMenu({super.key, required this.inactive, required this.onEdit, required this.onToggle});

  final bool inactive;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: (v) {
        if (v == 'edit') {
          onEdit();
        } else {
          onToggle();
        }
      },
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Text('Ubah')),
        PopupMenuItem(value: 'toggle', child: Text(inactive ? 'Pulihkan' : 'Hapus')),
      ],
    );
  }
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
    title: inactive ? 'Pulihkan item?' : 'Hapus item?',
    message: inactive
        ? '$name akan diaktifkan kembali.'
        : '$name akan dinonaktifkan (soft delete) dan bisa dipulihkan lagi.',
    confirmText: inactive ? 'Pulihkan' : 'Hapus',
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