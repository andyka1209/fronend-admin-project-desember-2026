import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_data_widgets.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_page_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/app_states.dart';
import '../widgets/app_status_badge.dart';

/// Halaman daftar generik: header, ringkasan, pencarian, filter, daftar.
class AppListPageView extends StatelessWidget {
  const AppListPageView({
    super.key,
    required this.title,
    this.subtitle,
    this.rows = const [],
    this.bodySliver,
    this.summary = const [],
    this.topExtra,
    this.searchController,
    this.onSearchChanged,
    this.searchHint = 'Cari...',
    this.filters = const [],
    this.selectedFilter,
    this.onFilterSelected,
    this.headerAction,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
    this.onAdd,
    this.addLabel = 'Tambah',
    this.emptyTitle = 'Belum ada data',
    this.emptyMessage,
  });

  final String title;
  final String? subtitle;
  final List<AppRowData> rows;

  /// Sliver pengganti daftar, dipakai untuk data berhalaman (server-side).
  /// Jika diisi, [rows] diabaikan.
  final Widget? bodySliver;
  final List<AppStatData> summary;
  final Widget? topExtra;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final List<String> filters;
  final String? selectedFilter;
  final ValueChanged<String>? onFilterSelected;
  final Widget? headerAction;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onAdd;
  final String addLabel;
  final String emptyTitle;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final wide = appIsWide(context);
    final hasSearch = searchController != null || onSearchChanged != null;

    final List<Widget> body;
    if (bodySliver != null) {
      body = [bodySliver!];
    } else if (isLoading) {
      body = [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
    } else if (errorMessage != null) {
      body = [
        sliverBox(AppErrorState(message: errorMessage!, onRetry: onRetry)),
      ];
    } else if (rows.isEmpty) {
      body = [
        sliverBox(AppEmptyState(title: emptyTitle, message: emptyMessage)),
      ];
    } else if (wide) {
      body = [
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 520,
            mainAxisExtent: 116,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => AppRowCard(data: rows[i]),
            childCount: rows.length,
          ),
        ),
      ];
    } else {
      body = [
        SliverList.separated(
          itemCount: rows.length,
          itemBuilder: (context, i) => AppRowCard(data: rows[i]),
          separatorBuilder: (_, _) => const SizedBox(height: 10),
        ),
      ];
    }

    return AppPage(
      onRefresh: onRefresh,
      bottomPadding: onAdd != null ? 96 : 24,
      floatingActionButton: onAdd == null
          ? null
          : FloatingActionButton.extended(
              onPressed: onAdd,
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              elevation: 2,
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
        if (summary.isNotEmpty) ...[
          sliverGap(16),
          sliverBox(AppStatGrid(stats: summary)),
        ],
        if (topExtra != null) ...[sliverGap(16), sliverBox(topExtra!)],
        if (hasSearch) ...[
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
        sliverGap(16),
        ...body,
      ],
    );
  }
}

/// Satu bagian di halaman detail: info label-nilai dan/atau daftar baris.
class AppDetailSection {
  const AppDetailSection({
    required this.title,
    this.info = const [],
    this.rows = const [],
    this.emptyMessage,
  });

  final String title;
  final List<AppInfoData> info;
  final List<AppRowData> rows;
  final String? emptyMessage;
}

/// Halaman detail generik: kartu profil + beberapa section.
class AppDetailView extends StatelessWidget {
  const AppDetailView({
    super.key,
    required this.heading,
    this.subheading,
    this.avatarName,
    this.icon,
    this.badge,
    this.badgeType = AppStatusType.neutral,
    this.sections = const [],
    this.pageTitle,
    this.actions,
    this.footer,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String heading;
  final String? subheading;
  final String? avatarName;
  final IconData? icon;
  final String? badge;
  final AppStatusType badgeType;
  final List<AppDetailSection> sections;
  final String? pageTitle;
  final List<Widget>? actions;
  final Widget? footer;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    Widget? leading;
    if (avatarName != null) {
      leading = AppAvatar(name: avatarName!, size: 56);
    } else if (icon != null) {
      leading = Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.softBlue,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, size: 26, color: AppColors.navy),
      );
    }

    final header = AppCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          if (leading != null) ...[leading, const SizedBox(width: 14)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  heading,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subheading != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subheading!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (badge != null) ...[
                  const SizedBox(height: 8),
                  AppStatusBadge(label: badge!, type: badgeType),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    final List<Widget> content;
    if (isLoading) {
      content = [
        sliverBox(const SizedBox(height: 280, child: AppLoadingState())),
      ];
    } else if (errorMessage != null) {
      content = [
        sliverBox(AppErrorState(message: errorMessage!, onRetry: onRetry)),
      ];
    } else {
      content = [
        sliverBox(header),
        if (footer != null) ...[sliverGap(20), sliverBox(footer!)],
        for (final s in sections) ...[
          sliverGap(24),
          sliverBox(AppSectionHeader(title: s.title)),
          sliverGap(12),
          if (s.info.isNotEmpty) sliverBox(AppInfoCard(items: s.info)),
          if (s.info.isNotEmpty && s.rows.isNotEmpty) sliverGap(12),
          if (s.rows.isNotEmpty) sliverBox(AppRowList(rows: s.rows)),
          if (s.info.isEmpty && s.rows.isEmpty)
            sliverBox(
              Text(
                s.emptyMessage ?? 'Belum ada data.',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
        ],
      ];
    }

    return AppPage(
      title: pageTitle,
      actions: actions,
      onRefresh: onRefresh,
      maxWidth: 760,
      slivers: content,
    );
  }
}
