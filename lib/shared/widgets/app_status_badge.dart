import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';

enum AppStatusType { neutral, primary, success, warning, danger }

/// Label status berbentuk pill dengan titik warna. [type] menentukan nada; bila
/// tidak diisi, gunakan [AppStatusBadge.forStatus] agar warnanya otomatis
/// mengikuti [AppColors.statusColor].
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.type = AppStatusType.neutral,
  });

  /// Membuat badge dari kode status backend ('paid', 'pending', ...).
  factory AppStatusBadge.forStatus(String status, {String? label}) {
    return AppStatusBadge(
      label: label ?? status,
      type: appStatusTypeOf(status),
    );
  }

  final String label;
  final AppStatusType type;

  @override
  Widget build(BuildContext context) {
    final Color fg;
    final Color bg;
    switch (type) {
      case AppStatusType.primary:
        fg = AppColors.accent;
        bg = AppColors.accentSoft;
      case AppStatusType.success:
        fg = AppColors.success;
        bg = AppColors.successSoft;
      case AppStatusType.warning:
        fg = AppColors.warning;
        bg = AppColors.warningSoft;
      case AppStatusType.danger:
        fg = AppColors.danger;
        bg = AppColors.dangerSoft;
      case AppStatusType.neutral:
        fg = AppColors.neutral;
        bg = AppColors.neutralSoft;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Padanan [AppStatusType] untuk kode status dari backend.
AppStatusType appStatusTypeOf(String status) {
  final c = AppColors.statusColor(status);
  if (c == AppColors.success) return AppStatusType.success;
  if (c == AppColors.warning) return AppStatusType.warning;
  if (c == AppColors.danger) return AppStatusType.danger;
  return AppStatusType.neutral;
}
