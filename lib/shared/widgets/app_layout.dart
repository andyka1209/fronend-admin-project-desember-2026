import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';

/// Layar dianggap lebar (tablet / landscape) mulai 840 px.
bool appIsWide(BuildContext context) => MediaQuery.sizeOf(context).width >= 840;

/// Format rupiah tanpa dependency tambahan. Contoh: 1250000 -> "Rp 1.250.000".
/// Samakan dengan [Fmt.rupiah] di utils/format.dart.
String formatRupiah(num value) {
  final negative = value < 0;
  final digits = value.abs().round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
    buf.write(digits[i]);
  }
  return '${negative ? '-' : ''}Rp $buf';
}

Widget sliverBox(Widget child) => SliverToBoxAdapter(child: child);
Widget sliverGap(double height) =>
    SliverToBoxAdapter(child: SizedBox(height: height));

/// Tombol bulat putih (back, refresh, dll) bergaya desain baru.
class AppRoundButton extends StatelessWidget {
  const AppRoundButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip = '',
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tooltip,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 3,
        shadowColor: const Color(0x331F7AE8),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 22, color: AppColors.textPrimary),
          ),
        ),
      ),
    );
  }
}

/// Kerangka halaman: latar gradien, padding 20, lebar maksimum, pull-to-refresh.
///
/// Bar atas HANYA dibuat bila belum ada Scaffold induk (mis. tab di layar
/// Katalog sudah punya AppBar sendiri). Ini perbaikan tombol back ganda: dulu
/// [Navigator.canPop] saja membuat tab ikut menampilkan AppBar berisi panah
/// back yang tidak berguna.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.slivers,
    this.onRefresh,
    this.title,
    this.actions,
    this.floatingActionButton,
    this.bottomNavigationBar,
    this.maxWidth = 1100,
    this.bottomPadding = 24,
  });

  final List<Widget> slivers;
  final Future<void> Function()? onRefresh;
  final String? title;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? bottomNavigationBar;
  final double maxWidth;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    Widget scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPadding),
          sliver: SliverMainAxisGroup(slivers: slivers),
        ),
      ],
    );
    if (onRefresh != null) {
      scroll = RefreshIndicator(
        color: AppColors.accent,
        onRefresh: onRefresh!,
        child: scroll,
      );
    }

    final canPop = Navigator.maybeOf(context)?.canPop() ?? false;
    // Sudah ada Scaffold di atas halaman ini (mis. tab di layar Katalog):
    // bar atas milik induk, jangan bikin lagi.
    final nested = Scaffold.maybeOf(context) != null;
    final showBack = canPop && !nested;
    final showBar = title != null || actions != null || showBack;

    final content = SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: scroll,
        ),
      ),
    );

    // Saat bersarang, latar gradien sudah dipasang oleh halaman induk; membuat
    // Scaffold lain di sini hanya menutupi gradien itu dengan warna solid.
    if (nested &&
        !showBar &&
        bottomNavigationBar == null &&
        floatingActionButton == null) {
      return content;
    }

    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.pageGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: showBar
            ? AppBar(
                automaticallyImplyLeading: false,
                leadingWidth: showBack ? 68 : null,
                leading: showBack
                    ? Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Center(
                          child: AppRoundButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Kembali',
                            onPressed: () => Navigator.maybePop(context),
                          ),
                        ),
                      )
                    : null,
                title: title == null ? null : Text(title!),
                actions: actions,
              )
            : null,
        floatingActionButton: floatingActionButton,
        bottomNavigationBar: bottomNavigationBar,
        body: content,
      ),
    );
  }
}

class AppSectionHeader extends StatelessWidget {
  const AppSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.accent,
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
            ),
            child: Text(actionLabel!),
          ),
      ],
    );
  }
}

class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        gradient: AppColors.brandGradient,
        shape: BoxShape.circle,
      ),
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: size * 0.36,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    );
  }
}

class AppFilterChips extends StatelessWidget {
  const AppFilterChips({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final option = options[i];
          final isSelected = option == selected;
          return ChoiceChip(
            label: Text(option),
            selected: isSelected,
            showCheckmark: false,
            onSelected: (_) => onSelected(option),
            selectedColor: AppColors.accent,
            backgroundColor: Colors.white,
            shape: const StadiumBorder(),
            side: BorderSide(
              color: isSelected ? AppColors.accent : AppColors.divider,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          );
        },
      ),
    );
  }
}
