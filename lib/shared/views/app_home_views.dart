import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../widgets/app_data_widgets.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_page_header.dart';
import '../widgets/app_states.dart';

List<Widget> _stateOrContent({
  required bool isLoading,
  required String? errorMessage,
  required VoidCallback? onRetry,
  required List<Widget> content,
}) {
  if (isLoading) {
    return [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
  }
  if (errorMessage != null) {
    return [sliverBox(AppErrorState(message: errorMessage, onRetry: onRetry))];
  }
  return content;
}

/// DASHBOARD: sapaan, statistik, grafik, operasional, aktivitas terbaru.
class AppDashboardView extends StatelessWidget {
  const AppDashboardView({
    super.key,
    required this.greeting,
    this.subtitle,
    required this.stats,
    this.charts = const [],
    this.operationalTitle = 'Operasional kolam',
    this.operational = const [],
    this.recentTitle = 'Aktivitas terbaru',
    this.recent = const [],
    this.onSeeAllRecent,
    this.headerAction,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String greeting;
  final String? subtitle;
  final List<AppStatData> stats;
  final List<AppChartData> charts;
  final String operationalTitle;
  final List<AppInfoData> operational;
  final String recentTitle;
  final List<AppRowData> recent;
  final VoidCallback? onSeeAllRecent;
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

    return AppPage(
      onRefresh: onRefresh,
      slivers: [
        sliverBox(
          AppPageHeader(
            title: greeting,
            subtitle: subtitle,
            trailing: headerAction,
          ),
        ),
        sliverGap(20),
        ..._stateOrContent(
          isLoading: isLoading,
          errorMessage: errorMessage,
          onRetry: onRetry,
          content: [
            if (stats.isNotEmpty) sliverBox(AppStatGrid(stats: stats)),
            if (charts.isNotEmpty) ...[
              if (stats.isNotEmpty) sliverGap(24),
              sliverBox(chartBlock()),
            ],
            if (operational.isNotEmpty) ...[
              sliverGap(24),
              sliverBox(AppSectionHeader(title: operationalTitle)),
              sliverGap(12),
              sliverBox(AppInfoCard(items: operational)),
            ],
            if (recent.isNotEmpty) ...[
              sliverGap(24),
              sliverBox(
                AppSectionHeader(
                  title: recentTitle,
                  actionLabel: onSeeAllRecent == null ? null : 'Lihat semua',
                  onAction: onSeeAllRecent,
                ),
              ),
              sliverGap(12),
              sliverBox(AppRowList(rows: recent)),
            ],
          ],
        ),
      ],
    );
  }
}

/// HOME: pusat kendali setelah login.
class AppHomeView extends StatelessWidget {
  const AppHomeView({
    super.key,
    required this.greeting,
    this.subtitle,
    this.heroLabel,
    this.heroValue,
    this.heroCaption,
    this.heroAction,
    this.todayStats = const [],
    this.quickActionsTitle = 'Akses cepat',
    this.quickActions = const [],
    this.noticesTitle = 'Informasi penting',
    this.notices = const [],
    this.recent = const [],
    this.onSeeAllRecent,
    this.headerAction,
    this.bottomNavigationBar,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String greeting;
  final String? subtitle;
  final String? heroLabel; // contoh: "Pendapatan hari ini"
  final String? heroValue; // contoh: formatRupiah(...)
  final String? heroCaption;
  final Widget? heroAction;
  final List<AppStatData> todayStats;
  final String quickActionsTitle;
  final List<AppQuickAction> quickActions;
  final String noticesTitle;
  final List<String> notices; // informasi penting dari backend
  final List<AppRowData> recent;
  final VoidCallback? onSeeAllRecent;
  final Widget? headerAction;
  final Widget? bottomNavigationBar;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      onRefresh: onRefresh,
      bottomNavigationBar: bottomNavigationBar,
      slivers: [
        sliverBox(
          AppPageHeader(
            title: greeting,
            subtitle: subtitle,
            trailing: headerAction,
          ),
        ),
        sliverGap(20),
        ..._stateOrContent(
          isLoading: isLoading,
          errorMessage: errorMessage,
          onRetry: onRetry,
          content: [
            if (heroValue != null) ...[
              sliverBox(
                _HeroCard(
                  label: heroLabel,
                  value: heroValue!,
                  caption: heroCaption,
                  action: heroAction,
                ),
              ),
              sliverGap(16),
            ],
            if (todayStats.isNotEmpty) ...[
              sliverBox(AppStatGrid(stats: todayStats)),
              sliverGap(24),
            ],
            if (quickActions.isNotEmpty) ...[
              sliverBox(AppSectionHeader(title: quickActionsTitle)),
              sliverGap(8),
              sliverBox(AppQuickActions(actions: quickActions)),
              sliverGap(24),
            ],
            if (notices.isNotEmpty) ...[
              sliverBox(AppSectionHeader(title: noticesTitle)),
              sliverGap(12),
              sliverBox(
                Column(
                  children: [
                    for (var i = 0; i < notices.length; i++) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _NoticeTile(text: notices[i]),
                    ],
                  ],
                ),
              ),
              sliverGap(24),
            ],
            if (recent.isNotEmpty) ...[
              sliverBox(
                AppSectionHeader(
                  title: 'Aktivitas terbaru',
                  actionLabel: onSeeAllRecent == null ? null : 'Lihat semua',
                  onAction: onSeeAllRecent,
                ),
              ),
              sliverGap(12),
              sliverBox(AppRowList(rows: recent)),
            ],
          ],
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({this.label, required this.value, this.caption, this.action});

  final String? label;
  final String value;
  final String? caption;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.brandGradient),
        padding: const EdgeInsets.all(22),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -48,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (label != null)
                  Text(
                    label!,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (caption != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    caption!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.75),
                    ),
                  ),
                ],
                if (action != null) ...[const SizedBox(height: 14), action!],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: AppColors.navy,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
