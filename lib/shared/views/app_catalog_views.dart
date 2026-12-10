import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_data_widgets.dart';
import '../widgets/app_layout.dart';
import '../widgets/app_page_header.dart';
import '../widgets/app_search_bar.dart';
import '../widgets/app_states.dart';
import '../widgets/app_status_badge.dart';

// ───────────── Produk ─────────────

class AppProductData {
  const AppProductData({
    required this.name,
    required this.priceText,
    this.categoryLabel,
    this.stockLabel,
    this.stockType = AppStatusType.neutral,
    this.imageUrl,
    this.onTap,
    this.onEdit,
  });

  final String name;
  final String priceText;
  final String? categoryLabel;
  final String? stockLabel; // contoh: "Stok 12" / "Habis"
  final AppStatusType stockType;
  final String? imageUrl;
  final VoidCallback? onTap;
  final VoidCallback? onEdit; // aksi pengelolaan (catalog)
}

class AppProductCard extends StatelessWidget {
  const AppProductCard({super.key, required this.data, this.compact = false});

  final AppProductData data;
  final bool compact;

  Widget _placeholder() => Container(
    color: AppColors.softBlue,
    child: const Center(
      child: Icon(Icons.pool_rounded, size: 34, color: AppColors.skyBlue),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final url = data.imageUrl;
    final image = (url == null || url.isEmpty)
        ? _placeholder()
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => _placeholder(),
          );

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: data.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTheme.cardRadius),
            ),
            child: SizedBox(
              height: compact ? 90 : 130,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  image,
                  if (data.onEdit != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: data.onEdit,
                          child: Padding(
                            padding: const EdgeInsets.all(7),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (!compact && data.categoryLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    data.categoryLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Text(
                  data.priceText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                if (data.stockLabel != null) ...[
                  const SizedBox(height: 6),
                  AppStatusBadge(
                    label: data.stockLabel!,
                    type: data.stockType,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────── CATALOG ─────────────

class AppCatalogView extends StatelessWidget {
  const AppCatalogView({
    super.key,
    this.title = 'Katalog',
    this.subtitle,
    required this.products,
    this.categories = const [],
    this.selectedCategory,
    this.onCategorySelected,
    this.searchController,
    this.onSearchChanged,
    this.searchHint = 'Search products...',
    this.headerAction,
    this.onAdd,
    this.addLabel = 'Add product',
    this.emptyTitle = 'No products found',
    this.emptyMessage = 'Try changing the keyword or category filter.',
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final List<AppProductData> products;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String>? onCategorySelected;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final Widget? headerAction;
  final VoidCallback? onAdd;
  final String addLabel;
  final String emptyTitle;
  final String emptyMessage;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final List<Widget> body;
    if (isLoading) {
      body = [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
    } else if (errorMessage != null) {
      body = [
        sliverBox(AppErrorState(message: errorMessage!, onRetry: onRetry)),
      ];
    } else if (products.isEmpty) {
      body = [
        sliverBox(
          AppEmptyState(
            title: emptyTitle,
            message: emptyMessage,
            icon: Icons.pool_rounded,
          ),
        ),
      ];
    } else {
      body = [
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 260,
            mainAxisExtent: 270,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => AppProductCard(data: products[i]),
            childCount: products.length,
          ),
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
        sliverGap(16),
        sliverBox(
          AppSearchBar(
            controller: searchController,
            hint: searchHint,
            onChanged: onSearchChanged,
          ),
        ),
        if (categories.isNotEmpty && onCategorySelected != null) ...[
          sliverGap(12),
          sliverBox(
            AppFilterChips(
              options: categories,
              selected: selectedCategory,
              onSelected: onCategorySelected!,
            ),
          ),
        ],
        sliverGap(16),
        ...body,
      ],
    );
  }
}

// ───────────── CATEGORIES ─────────────

class AppCategoryData {
  const AppCategoryData({
    required this.name,
    this.caption,
    this.icon = Icons.category_outlined,
    this.onTap,
    this.onEdit,
    this.menu,
  });

  final String name;
  final String? caption; // contoh: "12 produk"
  final IconData icon;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;

  /// Menu tambahan (mis. ubah/hapus) di pojok kanan atas kartu.
  final Widget? menu;
}

class AppCategoriesView extends StatelessWidget {
  const AppCategoriesView({
    super.key,
    this.title = 'Categories',
    this.subtitle,
    required this.categories,
    this.onAdd,
    this.addLabel = 'Add category',
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final List<AppCategoryData> categories;
  final VoidCallback? onAdd;
  final String addLabel;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final List<Widget> body;
    if (isLoading) {
      body = [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
    } else if (errorMessage != null) {
      body = [
        sliverBox(AppErrorState(message: errorMessage!, onRetry: onRetry)),
      ];
    } else if (categories.isEmpty) {
      body = [sliverBox(const AppEmptyState(title: 'No categories yet'))];
    } else {
      body = [
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 128,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) => _CategoryCard(data: categories[i]),
            childCount: categories.length,
          ),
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
              icon: const Icon(Icons.add_rounded),
              label: Text(addLabel),
            ),
      slivers: [
        sliverBox(AppPageHeader(title: title, subtitle: subtitle)),
        sliverGap(20),
        ...body,
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.data});

  final AppCategoryData data;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: data.onTap,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(data.icon, size: 22, color: AppColors.navy),
              ),
              const SizedBox(height: 12),
              Text(
                data.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              if (data.caption != null)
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
          ),
          if (data.menu != null)
            Align(alignment: Alignment.topRight, child: data.menu!)
          else if (data.onEdit != null)
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                onPressed: data.onEdit,
                visualDensity: VisualDensity.compact,
                iconSize: 18,
                color: AppColors.textSecondary,
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
        ],
      ),
    );
  }
}

// ───────────── CASHIER ─────────────

class AppCartLineData {
  const AppCartLineData({
    required this.name,
    required this.unitPriceText,
    required this.quantity,
    required this.subtotalText,
    this.onIncrease,
    this.onDecrease,
    this.onRemove,
  });

  final String name;
  final String unitPriceText;
  final int quantity;
  final String subtotalText;
  final VoidCallback? onIncrease;
  final VoidCallback? onDecrease;
  final VoidCallback? onRemove;
}

class AppCashierView extends StatelessWidget {
  const AppCashierView({
    super.key,
    required this.products,
    this.categories = const [],
    this.selectedCategory,
    this.onCategorySelected,
    this.searchController,
    this.onSearchChanged,
    required this.cartLines,
    required this.subtotalText,
    required this.totalText,
    this.extraTotals = const [],
    required this.onCheckout,
    this.checkoutLabel = 'Process transaction',
    this.onClearCart,
    this.isProcessing = false,
    this.isLoading = false,
    this.errorMessage,
    this.onRetry,
  });

  final List<AppProductData> products;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String>? onCategorySelected;
  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final List<AppCartLineData> cartLines;
  final String subtotalText;
  final String totalText;
  final List<AppInfoData> extraTotals; // diskon, pajak, dll. jika ada
  final VoidCallback? onCheckout;
  final String checkoutLabel;
  final VoidCallback? onClearCart;
  final bool isProcessing;
  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  int get _itemCount => cartLines.fold<int>(0, (sum, l) => sum + l.quantity);

  @override
  Widget build(BuildContext context) {
    final wide = appIsWide(context);
    final pane = _ProductsPane(view: this, bottomPadding: wide ? 24 : 150);

    if (wide) {
      return DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Row(
              children: [
                Expanded(child: pane),
                Container(
                  width: 400,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.92),
                    border: const Border(
                      left: BorderSide(color: AppColors.divider),
                    ),
                  ),
                  child: _CartPanel(view: this),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              Positioned.fill(child: pane),
              Positioned.fill(
                child: DraggableScrollableSheet(
                  initialChildSize: 0.15,
                  minChildSize: 0.15,
                  maxChildSize: 0.88,
                  snap: true,
                  builder: (context, controller) => Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceColor,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(28),
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x261F7AE8),
                          blurRadius: 28,
                          offset: Offset(0, -8),
                        ),
                      ],
                    ),
                    child: _CartPanel(view: this, scrollController: controller),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductsPane extends StatelessWidget {
  const _ProductsPane({required this.view, required this.bottomPadding});

  final AppCashierView view;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final List<Widget> body;
    if (view.isLoading) {
      body = [sliverBox(const SizedBox(height: 280, child: AppLoadingState()))];
    } else if (view.errorMessage != null) {
      body = [
        sliverBox(
          AppErrorState(message: view.errorMessage!, onRetry: view.onRetry),
        ),
      ];
    } else if (view.products.isEmpty) {
      body = [sliverBox(const AppEmptyState(title: 'No products found'))];
    } else {
      body = [
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisExtent: 200,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, i) =>
                AppProductCard(data: view.products[i], compact: true),
            childCount: view.products.length,
          ),
        ),
      ];
    }

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
          sliver: SliverMainAxisGroup(
            slivers: [
              sliverBox(
                const AppPageHeader(
                  title: 'Cashier',
                  subtitle: 'Pick a product or ticket',
                ),
              ),
              sliverGap(16),
              sliverBox(
                AppSearchBar(
                  controller: view.searchController,
                  hint: 'Search products or tickets...',
                  onChanged: view.onSearchChanged,
                ),
              ),
              if (view.categories.isNotEmpty &&
                  view.onCategorySelected != null) ...[
                sliverGap(12),
                sliverBox(
                  AppFilterChips(
                    options: view.categories,
                    selected: view.selectedCategory,
                    onSelected: view.onCategorySelected!,
                  ),
                ),
              ],
              sliverGap(16),
              ...body,
            ],
          ),
        ),
      ],
    );
  }
}

class _CartPanel extends StatelessWidget {
  const _CartPanel({required this.view, this.scrollController});

  final AppCashierView view;
  final ScrollController? scrollController; // diisi pada mode bottom sheet

  bool get _sheet => scrollController != null;

  @override
  Widget build(BuildContext context) {
    final empty = view.cartLines.isEmpty;
    final canCheckout = !empty && view.onCheckout != null && !view.isProcessing;

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keranjang (${view._itemCount})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  empty ? 'No items yet' : 'Total ${view.totalText}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!empty && view.onClearCart != null)
            TextButton(
              onPressed: view.onClearCart,
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Kosongkan'),
            ),
          if (_sheet)
            FilledButton(
              onPressed: canCheckout ? view.onCheckout : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size(88, 44),
                padding: const EdgeInsets.symmetric(horizontal: 18),
              ),
              child: const Text('Pay'),
            ),
        ],
      ),
    );

    final lines = <Widget>[
      if (empty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Center(
            child: Text(
              'Select a product to start the transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          ),
        ),
      for (final l in view.cartLines) _CartLine(data: l),
    ];

    final totals = Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        children: [
          const Divider(),
          const SizedBox(height: 12),
          _totalRow('Subtotal', view.subtotalText),
          for (final e in view.extraTotals) ...[
            const SizedBox(height: 6),
            _totalRow(e.label, e.value),
          ],
          const SizedBox(height: 10),
          _totalRow('Total payment', view.totalText, strong: true),
          const SizedBox(height: 16),
          AppButton(
            label: view.checkoutLabel,
            icon: Icons.check_circle_outline_rounded,
            isLoading: view.isProcessing,
            onPressed: canCheckout ? view.onCheckout : null,
          ),
        ],
      ),
    );

    if (_sheet) {
      return ListView(
        controller: scrollController,
        padding: EdgeInsets.zero,
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          header,
          ...lines,
          totals,
        ],
      );
    }

    return Column(
      children: [
        const SizedBox(height: 20),
        header,
        const Divider(),
        Expanded(
          child: ListView(padding: EdgeInsets.zero, children: lines),
        ),
        totals,
      ],
    );
  }

  Widget _totalRow(String label, String value, {bool strong = false}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: strong ? 15 : 13,
              fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
              color: strong ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: strong ? 20 : 14,
            fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
            color: strong ? AppColors.navy : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.data});

  final AppCartLineData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                data.subtotalText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  data.unitPriceText,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.softBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _stepBtn(Icons.remove_rounded, data.onDecrease),
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${data.quantity}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    _stepBtn(Icons.add_rounded, data.onIncrease),
                  ],
                ),
              ),
              if (data.onRemove != null)
                IconButton(
                  onPressed: data.onRemove,
                  visualDensity: VisualDensity.compact,
                  iconSize: 20,
                  color: AppColors.textSecondary,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stepBtn(IconData icon, VoidCallback? onTap) => InkWell(
    borderRadius: BorderRadius.circular(12),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Icon(icon, size: 18, color: AppColors.navy),
    ),
  );
}
