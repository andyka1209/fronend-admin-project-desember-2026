import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import 'app_status_badge.dart';

// Dasar-dasar bersama untuk seluruh layar: ukuran, jarak, animasi kartu,
// label status, panel hero, dan pembungkus "bagian".

/// Mulai lebar berapa layar dianggap lebar (tablet / landscape).
const double kAppWideBreakpoint = 840;

/// Jarak standar antar blok di dalam halaman.
const double kAppGap = 16;

/// Nada warna satu-satunya di aplikasi ini. Sebelumnya ada dua enum kembar
/// (AppTone & AppStatusType); AppTone kini tinggal alias dari AppStatusType.
typedef AppTone = AppStatusType;
const AppTone primaryTone = AppStatusType.primary;
const AppTone successTone = AppStatusType.success;
const AppTone warningTone = AppStatusType.warning;
const AppTone dangerTone = AppStatusType.danger;
const AppTone neutralTone = AppStatusType.neutral;

/// Warna teks untuk sebuah nada (selaras dengan palet AppColors).
Color appToneText(AppTone tone) {
  switch (tone) {
    case AppTone.primary:
      return AppColors.accent;
    case AppTone.success:
      return AppColors.success;
    case AppTone.warning:
      return AppColors.warning;
    case AppTone.danger:
      return AppColors.danger;
    case AppTone.neutral:
      return AppColors.neutral;
  }
}

/// Warna latar lembut pasangan dari [appToneText].
Color appToneSoft(AppTone tone) {
  switch (tone) {
    case AppTone.primary:
      return AppColors.accentSoft;
    case AppTone.success:
      return AppColors.successSoft;
    case AppTone.warning:
      return AppColors.warningSoft;
    case AppTone.danger:
      return AppColors.dangerSoft;
    case AppTone.neutral:
      return AppColors.neutralSoft;
  }
}

/// Nada untuk status dari backend. Sama persis dengan [appStatusTypeOf] supaya
/// warna chip di kartu dan warna label status tidak pernah berbeda.
AppTone appToneForStatus(String status) => appStatusTypeOf(status);

/// Kotak bulat berwarna lembut untuk ikon - dipakai di kartu statistik,
/// tombol akses cepat, ikon menu, dll.
class AppIconTile extends StatelessWidget {
  const AppIconTile({
    super.key,
    required this.icon,
    this.size = 40,
    this.tone = AppTone.primary,
  });

  final IconData icon;
  final double size;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: appToneSoft(tone),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(icon, size: size * 0.52, color: appToneText(tone)),
    );
  }
}

/// Pembungkus satu bagian halaman: judul + isi, dengan jarak baku.
class AppPanel extends StatelessWidget {
  const AppPanel({super.key, this.title, this.action, required this.child});

  final String? title;
  final Widget? action;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) ...[
          AppPanelTitle(title: title!, action: action),
          const SizedBox(height: 8),
        ] else if (action != null) ...[
          Align(alignment: Alignment.centerRight, child: action!),
          const SizedBox(height: 8),
        ],
        child,
      ],
    );
  }
}

/// Judul bagian (kapital kecil) dengan aksi opsional di kanan.
class AppPanelTitle extends StatelessWidget {
  const AppPanelTitle({super.key, required this.title, this.action});

  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: AppSectionLabel(title)),
        if (action != null) ...[const SizedBox(width: 8), action!],
      ],
    );
  }
}

/// Label bagian berupa teks kapital kecil berwarna abu.
class AppSectionLabel extends StatelessWidget {
  const AppSectionLabel(this.text, {super.key, this.padding = EdgeInsets.zero});

  final String text;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

/// Garis pemisah tipis dengan jarak vertikal bawaan.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.height = 24, this.indent = 0});

  final double height;
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Divider(height: height, indent: indent, endIndent: indent);
  }
}

/// Bingkai dengan sudut membulat + border, dipakai bila AppCard kurang bisa
/// menampung isi yang butuh warna latar tertentu.
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceColor,
        borderRadius: BorderRadius.circular(AppTheme.radius + 8),
        border: Border.all(color: AppColors.divider),
      ),
      child: child,
    );
  }
}
