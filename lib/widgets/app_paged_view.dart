import 'package:material_ui/material_ui.dart';

import '../config/app_theme.dart';
import '../models/paged.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_states.dart';
import '../shared/widgets/app_status_badge.dart';
import 'common.dart';

/// Daftar berhalaman (pagination) berbentuk sliver, supaya bisa disisipkan ke
/// dalam [AppPage]/CustomScrollView bersama header, filter, dan ringkasan.
///
/// Memuat halaman 1 saat dibuat, lalu memuat halaman berikutnya saat scroll
/// mendekati bawah. Error awal tampil penuh; error "muat lebih" muncul sebagai
/// tombol di ujung daftar.
class AppPagedSliver<T> extends StatefulWidget {
  const AppPagedSliver({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    this.emptyTitle = 'Belum ada data',
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
    this.wideBreakpoint = 840,
    this.gridMaxExtent = 520,
    this.gridMainExtent = 116,
    this.reloadToken = 0,
  });

  /// Dipanggil dengan nomor halaman (mulai 1).
  final Future<Paged<T>> Function(int page) fetch;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData emptyIcon;

  /// Lebar minimum untuk beralih ke grid dua kolom.
  final double wideBreakpoint;
  final double gridMaxExtent;
  final double gridMainExtent;

  /// Ubah nilainya untuk memaksa muat ulang dari halaman 1.
  final int reloadToken;

  @override
  State<AppPagedSliver<T>> createState() => AppPagedSliverState<T>();
}

class AppPagedSliverState<T> extends State<AppPagedSliver<T>> {
  final _items = <T>[];
  int _page = 0;
  int _totalPages = 1;
  bool _loading = false;
  bool _initialLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFirst();
  }

  @override
  void didUpdateWidget(covariant AppPagedSliver<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reloadToken != widget.reloadToken) _loadFirst();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadFirst() async {
    setState(() {
      _initialLoading = true;
      _error = null;
    });
    await _fetchPage(1);
  }

  Future<void> _loadMore() async {
    if (_page >= _totalPages) return;
    await _fetchPage(_page + 1);
  }

  Future<void> _fetchPage(int page) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.fetch(page);
      if (!mounted) return;
      setState(() {
        if (page == 1) _items.clear();
        _items.addAll(result.items);
        _page = result.page == 0 ? page : result.page;
        _totalPages = result.totalPages;
        _loading = false;
        _initialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _initialLoading = false;
        _error = errText(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_initialLoading) {
      return const SliverToBoxAdapter(
        child: SizedBox(height: 260, child: AppLoadingState()),
      );
    }
    if (_error != null && _items.isEmpty) {
      return SliverToBoxAdapter(
        child: AppErrorState(message: _error!, onRetry: _loadFirst),
      );
    }
    if (_items.isEmpty) {
      return SliverToBoxAdapter(
        child: AppEmptyState(
          title: widget.emptyTitle,
          message: widget.emptyMessage,
          icon: widget.emptyIcon,
        ),
      );
    }

    final wide = MediaQuery.sizeOf(context).width >= widget.wideBreakpoint;
    final list = wide
        ? SliverGrid(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: widget.gridMaxExtent,
              mainAxisExtent: widget.gridMainExtent,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, i) => widget.itemBuilder(context, _items[i]),
              childCount: _items.length,
            ),
          )
        : SliverList.separated(
            itemCount: _items.length,
            itemBuilder: (context, i) => widget.itemBuilder(context, _items[i]),
            separatorBuilder: (_, _) => const SizedBox(height: 10),
          );

    return SliverMainAxisGroup(
      slivers: [
        list,
        // Memicu pemuatan halaman berikutnya saat ujung daftar dibangun.
        SliverToBoxAdapter(
          child: _LoadMoreSentinel(
            onVisible: _loadMore,
            enabled: _page < _totalPages && !_loading && _error == null,
          ),
        ),
        SliverToBoxAdapter(
          child: _Footer(
            loading: _loading,
            error: _error,
            hasMore: _page < _totalPages,
            onLoadMore: _loadMore,
          ),
        ),
      ],
    );
  }
}

/// Dibangun hanya ketika daftar digulir sampai ujung, jadi pemuatan berikutnya
/// terjadi tepat saat pengguna mendekati bawah.
class _LoadMoreSentinel extends StatefulWidget {
  const _LoadMoreSentinel({required this.onVisible, required this.enabled});

  final VoidCallback onVisible;
  final bool enabled;

  @override
  State<_LoadMoreSentinel> createState() => _LoadMoreSentinelState();
}

class _LoadMoreSentinelState extends State<_LoadMoreSentinel> {
  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.enabled) widget.onVisible();
      });
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 1);
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.loading,
    required this.error,
    required this.hasMore,
    required this.onLoadMore,
  });

  final bool loading;
  final String? error;
  final bool hasMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: TextButton.icon(
            onPressed: onLoadMore,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Coba lagi'),
          ),
        ),
      );
    }
    if (loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    if (!hasMore) return const SizedBox(height: 8);
    // Tombol cadangan bila scroll belum memicu pemuatan.
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: TextButton(
          onPressed: onLoadMore,
          child: const Text('Muat lagi'),
        ),
      ),
    );
  }
}

/// Daftar berhalaman sederhana yang bisa langsung dipakai di dalam Scaffold
/// (tanpa sliver). Berguna untuk tab katalog.
class AppPagedList<T> extends StatelessWidget {
  const AppPagedList({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    this.emptyTitle = 'Belum ada data',
    this.emptyMessage,
    this.emptyIcon = Icons.inbox_outlined,
  });

  final Future<Paged<T>> Function(int page) fetch;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyTitle;
  final String? emptyMessage;
  final IconData emptyIcon;

  @override
  Widget build(BuildContext context) {
    // CustomScrollView dipakai agar sliver yang sama bisa dipakai ulang.
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          sliver: AppPagedSliver<T>(
            fetch: fetch,
            itemBuilder: itemBuilder,
            emptyTitle: emptyTitle,
            emptyMessage: emptyMessage,
            emptyIcon: emptyIcon,
          ),
        ),
      ],
    );
  }
}

/// Kartu baris tunggal untuk item katalog yang memakai AppPagedSliver.
class AppCatalogRow extends StatelessWidget {
  const AppCatalogRow({
    super.key,
    required this.title,
    this.subtitle,
    this.meta,
    this.trailing,
    this.badge,
    this.badgeType = AppStatusType.neutral,
    this.leading,
    this.onTap,
    this.onMenu,
  });

  final String title;
  final String? subtitle;
  final String? meta;
  final String? trailing;
  final String? badge;
  final AppStatusType badgeType;
  final Widget? leading;
  final VoidCallback? onTap;
  final Widget? onMenu;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (badge != null) ...[
                      const SizedBox(width: 8),
                      AppStatusBadge(label: badge!, type: badgeType),
                    ],
                  ],
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (meta != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                if (trailing != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    trailing!,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onMenu != null)
            SizedBox(width: 40, height: 40, child: Center(child: onMenu)),
        ],
      ),
    );
  }
}
