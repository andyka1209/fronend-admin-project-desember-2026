import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import 'app_card.dart';
import 'app_layout.dart';
import 'app_status_badge.dart';

// ───────────── Statistik ─────────────

class AppStatData {
  const AppStatData({
    required this.label,
    required this.value,
    required this.icon,
    this.caption,
    this.tone = AppStatusType.primary,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? caption;

  /// Nada ikon; pakai [AppStatusType.danger] untuk angka yang perlu perhatian.
  final AppStatusType tone;
}

class AppStatCard extends StatelessWidget {
  const AppStatCard({super.key, required this.data});

  final AppStatData data;

  @override
  Widget build(BuildContext context) {
    final Color soft;
    final Color fg;
    switch (data.tone) {
      case AppStatusType.primary:
        soft = AppColors.accentSoft;
        fg = AppColors.accent;
      case AppStatusType.success:
        soft = AppColors.successSoft;
        fg = AppColors.success;
      case AppStatusType.warning:
        soft = AppColors.warningSoft;
        fg = AppColors.warning;
      case AppStatusType.danger:
        soft = AppColors.dangerSoft;
        fg = AppColors.danger;
      case AppStatusType.neutral:
        soft = AppColors.neutralSoft;
        fg = AppColors.neutral;
    }

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: soft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(data.icon, size: 22, color: fg),
          ),
          const SizedBox(height: 14),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              data.value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          if (data.caption != null) ...[
            const SizedBox(height: 4),
            Text(
              data.caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class AppStatGrid extends StatelessWidget {
  const AppStatGrid({super.key, required this.stats});

  final List<AppStatData> stats;

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, c) {
        final maxCols = c.maxWidth >= 720 ? 4 : 2;
        final cols = stats.length < maxCols ? stats.length : maxCols;
        const gap = 12.0;
        final w = ((c.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final s in stats)
              SizedBox(
                width: w,
                child: AppStatCard(data: s),
              ),
          ],
        );
      },
    );
  }
}

// ───────────── Info (label : nilai) ─────────────

class AppInfoData {
  const AppInfoData(this.label, this.value, {this.emphasize = false});

  final String label;
  final String value;
  final bool emphasize;
}

class AppInfoCard extends StatelessWidget {
  const AppInfoCard({super.key, required this.items});

  final List<AppInfoData> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      items[i].label,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: Text(
                      items[i].value,
                      textAlign: TextAlign.right,
                      style: items[i].emphasize
                          ? const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            )
                          : const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ───────────── Baris daftar generik ─────────────

class AppRowData {
  const AppRowData({
    required this.title,
    this.subtitle,
    this.meta,
    this.trailing,
    this.trailingCaption,
    this.badge,
    this.badgeType = AppStatusType.neutral,
    this.avatarName,
    this.icon,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String? meta;
  final String? trailing; // contoh: total transaksi
  final String? trailingCaption; // contoh: waktu
  final String? badge;
  final AppStatusType badgeType;
  final String? avatarName; // jika diisi: avatar inisial
  final IconData? icon; // jika avatarName kosong
  final VoidCallback? onTap;
}

class AppRowCard extends StatelessWidget {
  const AppRowCard({super.key, required this.data});

  final AppRowData data;

  @override
  Widget build(BuildContext context) {
    Widget? leading;
    if (data.avatarName != null) {
      leading = AppAvatar(name: data.avatarName!);
    } else if (data.icon != null) {
      leading = Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(data.icon, size: 22, color: AppColors.navy),
      );
    }
    final hasRight =
        data.trailing != null ||
        data.trailingCaption != null ||
        data.badge != null;

    return AppCard(
      onTap: data.onTap,
      padding: const EdgeInsets.all(14),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Row(
          children: [
            if (leading != null) ...[leading, const SizedBox(width: 12)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    data.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (data.subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      data.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (data.meta != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      data.meta!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (hasRight) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (data.trailing != null)
                      Text(
                        data.trailing!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    if (data.trailingCaption != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        data.trailingCaption!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                    if (data.badge != null) ...[
                      const SizedBox(height: 6),
                      AppStatusBadge(label: data.badge!, type: data.badgeType),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Daftar pendek (non-lazy), cocok untuk "aktivitas terbaru" dan section detail.
class AppRowList extends StatelessWidget {
  const AppRowList({super.key, required this.rows});

  final List<AppRowData> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < rows.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          AppRowCard(data: rows[i]),
        ],
      ],
    );
  }
}

// ───────────── Grafik batang (tanpa dependency) ─────────────

class AppChartPoint {
  const AppChartPoint(this.label, this.value);

  final String label;
  final double value;
}

class AppChartData {
  const AppChartData({
    required this.title,
    this.subtitle,
    required this.points,
    this.valueFormatter,
  });

  final String title;
  final String? subtitle;
  final List<AppChartPoint> points;
  final String Function(double value)? valueFormatter;
}

class AppBarChart extends StatelessWidget {
  const AppBarChart({
    super.key,
    required this.points,
    this.valueFormatter,
    this.height = 190,
  });

  final List<AppChartPoint> points;
  final String Function(double value)? valueFormatter;
  final double height;

  @override
  Widget build(BuildContext context) {
    var maxV = 0.0;
    for (final p in points) {
      if (p.value > maxV) maxV = p.value;
    }
    if (maxV <= 0) maxV = 1;
    String fmt(double v) =>
        valueFormatter != null ? valueFormatter!(v) : v.toStringAsFixed(0);

    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final p in points)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) {
                          final isMax = p.value == maxV && p.value > 0;
                          final avail = (box.maxHeight - 20).clamp(
                            0.0,
                            double.infinity,
                          );
                          final barH = (avail * (p.value / maxV)).clamp(
                            3.0,
                            double.infinity,
                          );
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: 18,
                                child: isMax
                                    ? FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          fmt(p.value),
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              SizedBox(
                                height: barH,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: isMax
                                        ? AppColors.navy
                                        : AppColors.lightBlue,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.label,
                      maxLines: 1,
                      overflow: TextOverflow.clip,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AppChartCard extends StatelessWidget {
  const AppChartCard({super.key, required this.data});

  final AppChartData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(data.title, style: Theme.of(context).textTheme.titleMedium),
          if (data.subtitle != null) ...[
            const SizedBox(height: 2),
            Text(data.subtitle!, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 16),
          if (data.points.isEmpty)
            const SizedBox(
              height: 120,
              child: Center(
                child: Text(
                  'Belum ada data untuk ditampilkan',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            AppBarChart(
              points: data.points,
              valueFormatter: data.valueFormatter,
            ),
        ],
      ),
    );
  }
}

// ───────────── Akses cepat ─────────────

class AppQuickAction {
  const AppQuickAction({required this.label, required this.icon, this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
}

class AppQuickActions extends StatelessWidget {
  const AppQuickActions({super.key, required this.actions});

  final List<AppQuickAction> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 720 ? 6 : 4;
        const gap = 8.0;
        final w = ((c.maxWidth - gap * (cols - 1)) / cols).floorToDouble();
        return Wrap(
          spacing: gap,
          runSpacing: 8,
          children: [
            for (final a in actions)
              SizedBox(
                width: w,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: a.onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: AppColors.softBlue,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(a.icon, size: 22, color: AppColors.navy),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          a.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ───────────── Bottom navigation ─────────────

class AppNavItem {
  const AppNavItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData? selectedIcon;
}

class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });
  final List<AppNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  static const _duration = Duration(milliseconds: 320);

  /// Tinggi isi pill navigasi. Dipakai juga sebagai SizedBox di luar
  /// LayoutBuilder: [Scaffold.bottomNavigationBar] memberi tinggi longgar
  /// (loose), dan [AnimatedAlign] di dalamnya akan mengisi seluruh tinggi itu
  /// sehingga navigasi setinggi layar dan body menjadi 0 tinggi.
  static const _height = 48.0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: Colors.white),
            boxShadow: const [
              BoxShadow(
                color: Color(0x261F7AE8),
                blurRadius: 28,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final slot = constraints.maxWidth / items.length;
              // Posisi pill aktif dihitung dari indeks tab, lalu digeser
              // dengan AnimatedAlign supaya perpindahannya terasa mengalir.
              final alignment = items.length == 1
                  ? Alignment.center
                  : Alignment(
                      -1 + (2 * currentIndex) / (items.length - 1),
                      0,
                    );
              // Tinggi dikunci: tanpa ini AnimatedAlign (Align dengan
              // heightFactor null) mengisi sisa tinggi layar.
              return SizedBox(
                height: _height,
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: _duration,
                      curve: Curves.easeOutCubic,
                      alignment: alignment,
                      child: Container(
                        width: slot,
                        height: _height,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          gradient: AppColors.brandGradient,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.35),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        for (var i = 0; i < items.length; i++)
                          Expanded(
                            child: _NavItem(
                              item: items[i],
                              selected: i == currentIndex,
                              duration: _duration,
                              onTap: () => onTap(i),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.item,
    required this.selected,
    required this.duration,
    required this.onTap,
  });
  final AppNavItem item;
  final bool selected;
  final Duration duration;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Ikon sedikit membesar saat tab terpilih.
              AnimatedScale(
                scale: selected ? 1.06 : 1,
                duration: duration,
                curve: Curves.easeOutCubic,
                child: AnimatedSwitcher(
                  duration: duration,
                  child: Icon(
                    selected ? (item.selectedIcon ?? item.icon) : item.icon,
                    key: ValueKey<bool>(selected),
                    size: 22,
                    color: selected ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
              // Label hanya muncul pada tab aktif, melebar dengan halus.
              // Flexible + ellipsis: slot tab selebar layar/5 bisa lebih sempit
              // dari ikon + teks, dan tanpa flex label akan meluap ke kanan
              // (RenderFlex overflow pada layar sempit).
              Flexible(
                child: AnimatedSize(
                  duration: duration,
                  curve: Curves.easeOutCubic,
                  child: selected
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: Text(
                            item.label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}