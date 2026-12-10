import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_data_widgets.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_page_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/app_states.dart';
import '../widgets/app_status_badge.dart';

List<Widget> _loadingOrError(
  bool isLoading,
  String? errorMessage,
  VoidCallback? onRetry,
) {
  if (isLoading) {
    return [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
  }
  return [
    sliverBox(AppErrorState(message: errorMessage ?? '', onRetry: onRetry)),
  ];
}

// ───────────── SCHEDULES ─────────────

class AppScheduleEntry {
  const AppScheduleEntry({
    required this.timeLabel,
    required this.title,
    this.subtitle,
    this.badge,
    this.badgeType = AppStatusType.neutral,
    this.onTap,
  });

  final String timeLabel;
  final String title;
  final String? subtitle;
  final String? badge;
  final AppStatusType badgeType;
  final VoidCallback? onTap;
}

class AppScheduleDay {
  const AppScheduleDay({
    required this.label,
    this.caption,
    required this.entries,
  });

  final String label; // contoh: "Senin, 1 Des"
  final String? caption; // contoh: "3 sesi"
  final List<AppScheduleEntry> entries;
}

class AppScheduleView extends StatelessWidget {
  const AppScheduleView({
    super.key,
    this.title = 'Schedules',
    this.subtitle,
    required this.days,
    this.filters = const [],
    this.selectedFilter,
    this.onFilterSelected,
    this.headerAction,
    this.onAdd,
    this.addLabel = 'Add schedule',
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final List<AppScheduleDay> days;
  final List<String> filters;
  final String? selectedFilter;
  final ValueChanged<String>? onFilterSelected;
  final Widget? headerAction;
  final VoidCallback? onAdd;
  final String addLabel;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final List<Widget> body;
    if (isLoading || errorMessage != null) {
      body = _loadingOrError(isLoading, errorMessage, onRetry);
    } else if (days.isEmpty) {
      body = [sliverBox(const AppEmptyState(title: 'No schedules yet'))];
    } else {
      body = [
        SliverList.separated(
          itemCount: days.length,
          itemBuilder: (context, i) => _DayBlock(day: days[i]),
          separatorBuilder: (_, _) => const SizedBox(height: 24),
        ),
      ];
    }

    return AppPage(
      onRefresh: onRefresh,
      maxWidth: 820,
      bottomPadding: onAdd != null ? 96 : 24,
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton.extended(
              onPressed: onAdd,
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(addLabel),
            ),
      slivers: [
        sliverBox(
          AppPageHeader(
            title: title,
            subtitle: subtitle,
            trailing: headerAction,
          ),
        ),
        if (filters.isNotEmpty && onFilterSelected != null) ...[
          sliverGap(16),
          sliverBox(
            AppFilterChips(
              options: filters,
              selected: selectedFilter,
              onSelected: onFilterSelected!,
            ),
          ),
        ],
        sliverGap(20),
        ...body,
      ],
    );
  }
}

class _DayBlock extends StatelessWidget {
  const _DayBlock({required this.day});

  final AppScheduleDay day;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(day.label, style: Theme.of(context).textTheme.titleMedium),
            if (day.caption != null) ...[
              const SizedBox(width: 8),
              Text(day.caption!, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < day.entries.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _EntryRow(entry: day.entries[i]),
        ],
      ],
    );
  }
}

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final AppScheduleEntry entry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: entry.onTap,
      padding: const EdgeInsets.all(14),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: AppColors.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        entry.timeLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (entry.subtitle != null)
                    Text(
                      entry.subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (entry.badge != null) ...[
              const SizedBox(width: 8),
              Align(
                alignment: Alignment.centerRight,
                child: AppStatusBadge(
                  label: entry.badge!,
                  type: entry.badgeType,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ───────────── REPORT ─────────────

class AppReportView extends StatelessWidget {
  const AppReportView({
    super.key,
    this.title = 'Reports',
    this.subtitle,
    this.periods = const [],
    this.selectedPeriod,
    this.onPeriodSelected,
    this.summary = const [],
    this.charts = const [],
    this.detailsTitle = 'Informasi operasional',
    this.details = const [],
    this.breakdownTitle,
    this.breakdown = const [],
    this.headerAction,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final List<String> periods;
  final String? selectedPeriod;
  final ValueChanged<String>? onPeriodSelected;
  final List<AppStatData> summary;
  final List<AppChartData> charts;
  final String detailsTitle;
  final List<AppInfoData> details;
  final String? breakdownTitle;
  final List<AppRowData> breakdown;
  final Widget? headerAction;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final wide = appIsWide(context);

    Widget chartBlock() {
      if (wide && charts.length > 1) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < charts.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(child: AppChartCard(data: charts[i])),
            ],
          ],
        );
      }
      return Column(
        children: [
          for (var i = 0; i < charts.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            AppChartCard(data: charts[i]),
          ],
        ],
      );
    }

    final List<Widget> body;
    if (isLoading || errorMessage != null) {
      body = _loadingOrError(isLoading, errorMessage, onRetry);
    } else {
      body = [
        if (summary.isNotEmpty) sliverBox(AppStatGrid(stats: summary)),
        if (charts.isNotEmpty) ...[
          if (summary.isNotEmpty) sliverGap(24),
          sliverBox(chartBlock()),
        ],
        if (details.isNotEmpty) ...[
          sliverGap(24),
          sliverBox(AppSectionHeader(title: detailsTitle)),
          sliverGap(12),
          sliverBox(AppInfoCard(items: details)),
        ],
        if (breakdown.isNotEmpty) ...[
          sliverGap(24),
          sliverBox(AppSectionHeader(title: breakdownTitle ?? 'Breakdown')),
          sliverGap(12),
          sliverBox(AppRowList(rows: breakdown)),
        ],
      ];
    }

    return AppPage(
      onRefresh: onRefresh,
      slivers: [
        sliverBox(
          AppPageHeader(
            title: title,
            subtitle: subtitle,
            trailing: headerAction,
          ),
        ),
        if (periods.isNotEmpty && onPeriodSelected != null) ...[
          sliverGap(16),
          sliverBox(
            AppFilterChips(
              options: periods,
              selected: selectedPeriod,
              onSelected: onPeriodSelected!,
            ),
          ),
        ],
        sliverGap(20),
        ...body,
      ],
    );
  }
}

// ───────────── AUDIT LOG ─────────────

class AppAuditData {
  const AppAuditData({
    required this.action,
    required this.userName,
    required this.timeLabel,
    this.detail,
    this.badge,
    this.badgeType = AppStatusType.neutral,
  });

  final String action;
  final String userName;
  final String timeLabel;
  final String? detail; // tampilkan apa adanya dari backend
  final String? badge; // contoh: jenis aktivitas
  final AppStatusType badgeType;
}

class AppAuditLogView extends StatelessWidget {
  const AppAuditLogView({
    super.key,
    this.title = 'Audit Log',
    this.subtitle = 'System activity history',
    required this.items,
    this.bodySliver,
    this.searchController,
    this.onSearchChanged,
    this.searchHint = 'Search activity...',
    this.filters = const [],
    this.selectedFilter,
    this.onFilterSelected,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.header,
  });

  final String title;
  final String? subtitle;
  final List<AppAuditData> items;

  /// Sliver pengganti daftar (untuk data berhalaman). Jika diisi, [items]
  /// tidak dipakai.
  final Widget? bodySliver;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final List<String> filters;
  final String? selectedFilter;
  final ValueChanged<String>? onFilterSelected;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  /// Widget tambahan (mis. filter entity/action/tanggal) di bawah header.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final List<Widget> body;
    if (bodySliver != null) {
      body = [bodySliver!];
    } else if (isLoading || errorMessage != null) {
      body = _loadingOrError(isLoading, errorMessage, onRetry);
    } else if (items.isEmpty) {
      body = [
        sliverBox(
          const AppEmptyState(
            title: 'No activity yet',
            icon: Icons.history_rounded,
          ),
        ),
      ];
    } else {
      body = [
        SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => _TimelineTile(
            data: items[i],
            isFirst: i == 0,
            isLast: i == items.length - 1,
          ),
        ),
      ];
    }

    return AppPage(
      onRefresh: onRefresh,
      maxWidth: 820,
      slivers: [
        sliverBox(AppPageHeader(title: title, subtitle: subtitle)),
        if (header != null) ...[sliverGap(16), sliverBox(header!)],
        if (searchController != null || onSearchChanged != null) ...[
          sliverGap(16),
          sliverBox(
            AppSearchBar(
              controller: searchController,
              hint: searchHint,
              onChanged: onSearchChanged,
            ),
          ),
        ],
        if (filters.isNotEmpty && onFilterSelected != null) ...[
          sliverGap(12),
          sliverBox(
            AppFilterChips(
              options: filters,
              selected: selectedFilter,
              onSelected: onFilterSelected!,
            ),
          ),
        ],
        sliverGap(20),
        ...body,
      ],
    );
  }
}

class _TimelineTile extends StatelessWidget {
  const _TimelineTile({
    required this.data,
    required this.isFirst,
    required this.isLast,
  });

  final AppAuditData data;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 2,
                  height: 18,
                  color: isFirst ? Colors.transparent : AppColors.divider,
                ),
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.skyBlue, width: 3),
                  ),
                ),
                Expanded(
                  child: Container(
                    width: 2,
                    color: isLast ? Colors.transparent : AppColors.divider,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            data.action,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (data.badge != null) ...[
                          const SizedBox(width: 8),
                          AppStatusBadge(
                            label: data.badge!,
                            type: data.badgeType,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${data.userName} • ${data.timeLabel}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (data.detail != null && data.detail!.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          data.detail!,
                          maxLines: 6,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.35,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────── MORE ─────────────

class AppMenuItem {
  const AppMenuItem({
    required this.label,
    required this.icon,
    this.subtitle,
    this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool destructive;
}

class AppMenuGroup {
  const AppMenuGroup({required this.title, required this.items});

  final String title;
  final List<AppMenuItem> items;
}

class AppMoreView extends StatelessWidget {
  const AppMoreView({
    super.key,
    this.title = 'Lainnya',
    this.profileName,
    this.profileSubtitle,
    required this.groups,
    this.footerText,
  });

  final String title;
  final String? profileName;
  final String? profileSubtitle;
  final List<AppMenuGroup> groups;
  final String? footerText; // contoh: versi aplikasi

  @override
  Widget build(BuildContext context) {
    return AppPage(
      maxWidth: 720,
      slivers: [
        sliverBox(AppPageHeader(title: title)),
        sliverGap(20),
        if (profileName != null) ...[
          sliverBox(
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  AppAvatar(name: profileName!, size: 52),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profileName!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (profileSubtitle != null)
                          Text(
                            profileSubtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          sliverGap(24),
        ],
        for (final g in groups) ...[
          sliverBox(
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 8),
              child: Text(
                g.title.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          sliverBox(
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < g.items.length; i++) ...[
                    if (i > 0) const Divider(indent: 64),
                    _MenuTile(item: g.items[i]),
                  ],
                ],
              ),
            ),
          ),
          sliverGap(20),
        ],
        if (footerText != null)
          sliverBox(
            Center(
              child: Text(
                footerText!,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final AppMenuItem item;

  @override
  Widget build(BuildContext context) {
    final color = item.destructive ? AppColors.error : AppColors.navy;
    return ListTile(
      onTap: item.onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(item.icon, size: 20, color: color),
      ),
      title: Text(
        item.label,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: item.destructive ? AppColors.error : AppColors.textPrimary,
        ),
      ),
      subtitle: item.subtitle == null
          ? null
          : Text(
              item.subtitle!,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppColors.textSecondary,
              ),
            ),
      trailing: item.destructive
          ? null
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
    );
  }
}
