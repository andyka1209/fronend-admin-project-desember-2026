import 'package:material_ui/material_ui.dart';

import '../models/audit_log.dart';
import '../services/admin_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/app_paged_view.dart';
import '../widgets/common.dart';

class AuditLogScreen extends StatefulWidget {
  const AuditLogScreen({super.key});

  @override
  State<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends State<AuditLogScreen> {
  final _entity = TextEditingController();
  final _action = TextEditingController();
  String _entityApplied = '', _actionApplied = '';
  DateTimeRange? _range;
  int _version = 0;

  @override
  void dispose() {
    _entity.dispose();
    _action.dispose();
    super.dispose();
  }

  void _apply() => setState(() {
    _entityApplied = _entity.text.trim();
    _actionApplied = _action.text.trim();
    _version++;
  });

  Future<void> _pickRange() async {
    final r = await pickRange(context, _range);
    if (r != null && mounted) {
      setState(() {
        _range = r;
        _version++;
      });
    }
  }

  /// Metadata JSON ditampilkan ringkas; detail panjang tetap bisa dibaca
  /// lewat badge di kartu.
  /// Metadata dipakai di subtitle kartu.
  static String? _detail(AuditLog l) {
    final meta = l.metadata.trim();
    if (meta.isEmpty || meta == '{}' || meta == 'null') return null;
    return meta.length > 400 ? '${meta.substring(0, 400)}...' : meta;
  }

  Widget _filters(BuildContext context) {
    final rangeLabel = _range == null
        ? 'Semua tanggal'
        : '${Fmt.date(_range!.start.toIso8601String())} - ${Fmt.date(_range!.end.toIso8601String())}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _entity,
                label: 'Entity',
                hint: 'Mis. orders',
                prefixIcon: Icons.folder_outlined,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                controller: _action,
                label: 'Action',
                hint: 'Mis. order.cancel',
                prefixIcon: Icons.bolt_outlined,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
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
            FilledButton(
              onPressed: _apply,
              style: FilledButton.styleFrom(
                minimumSize: const Size(96, 40),
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: const Text('Terapkan'),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppAuditLogView(
      title: 'Audit log',
      subtitle: 'Riwayat aktivitas sistem',
      header: _filters(context),
      items: const [], // daftar asli dimuat lewat bodySliver
      bodySliver: AppPagedSliver<AuditLog>(
        key: ValueKey('$_entityApplied|$_actionApplied|$_range|$_version'),
        fetch: (p) => AdminService.auditLogs(
          page: p,
          entity: _entityApplied,
          action: _actionApplied,
          from: _range?.start,
          to: _range?.end,
        ),
        emptyTitle: 'Belum ada aktivitas',
        emptyMessage: 'Coba ubah entity, action, atau rentang tanggal.',
        emptyIcon: Icons.history_rounded,
        gridMaxExtent: 560,
        gridMainExtent: 132,
        itemBuilder: (context, l) => AppRowCard(
          data: AppRowData(
            title: l.action.isEmpty ? '-' : l.action,
            subtitle: l.entity.isEmpty
                ? l.actorEmail
                : '${l.entity}${l.entityId.isEmpty ? '' : ' • ${l.entityId}'}',
            meta: _detail(l) ??
                '${l.actorEmail} • ${Fmt.dateTime(l.createdAt)}',
            badge: l.entity.isEmpty ? null : l.entity,
            badgeType: AppStatusType.primary,
            icon: Icons.history_rounded,
          ),
        ),
      ),
    );
  }
}
