import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';

enum AppButtonVariant { primary, secondary, danger, ghost }

/// Tombol seragam: tinggi 52, gradien biru untuk primary, ikon opsional, dan
/// indikator muat yang menggantikan label saat [isLoading].
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || isLoading;
    final filled =
        variant == AppButtonVariant.primary ||
        variant == AppButtonVariant.danger;
    final fg = filled
        ? Colors.white
        : variant == AppButtonVariant.secondary
        ? AppColors.accent
        : AppColors.textSecondary;
    final LinearGradient? gradient = variant == AppButtonVariant.primary
        ? AppColors.brandGradient
        : variant == AppButtonVariant.danger
        ? AppColors.dangerGradient
        : null;
    final radius = BorderRadius.circular(AppTheme.radius);

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          );

    final button = Opacity(
      opacity: disabled && !isLoading ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient,
          color: filled
              ? null
              : (variant == AppButtonVariant.secondary
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.7)),
          borderRadius: radius,
          border: filled
              ? null
              : Border.all(
                  color: variant == AppButtonVariant.secondary
                      ? AppColors.accent
                      : AppColors.divider,
                ),
          boxShadow: filled && !disabled
              ? [
                  BoxShadow(
                    color: gradient!.colors.last.withValues(alpha: 0.35),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: TextButton(
          onPressed: disabled ? null : onPressed,
          style: ButtonStyle(
            foregroundColor: WidgetStatePropertyAll(fg),
            elevation: const WidgetStatePropertyAll(0),
            minimumSize: const WidgetStatePropertyAll(Size(64, 52)),
            padding: const WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 20),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: radius),
            ),
          ),
          child: child,
        ),
      ),
    );

    return expand
        ? SizedBox(width: double.infinity, height: 52, child: button)
        : SizedBox(height: 52, child: button);
  }
}
