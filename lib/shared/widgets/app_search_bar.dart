import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/app_theme.dart';

/// Kolom pencarian dengan ikon, tombol bersihkan, dan debounce 350 ms supaya
/// pemanggilan API tidak terjadi di setiap ketukan tombol.
class AppSearchBar extends StatefulWidget {
  const AppSearchBar({
    super.key,
    this.controller,
    this.hint = 'Search...',
    this.onChanged,
    this.debounce = const Duration(milliseconds: 350),
  });

  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final Duration debounce;

  @override
  State<AppSearchBar> createState() => _AppSearchBarState();
}

class _AppSearchBarState extends State<AppSearchBar> {
  TextEditingController? _own;
  Timer? _timer;

  TextEditingController get _ctrl =>
      widget.controller ?? (_own ??= TextEditingController());

  @override
  void dispose() {
    _timer?.cancel();
    _own?.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // untuk tombol bersihkan
    final cb = widget.onChanged;
    if (cb == null) return;
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => cb(value));
  }

  @override
  Widget build(BuildContext context) {
    final hasText = _ctrl.text.isNotEmpty;
    return TextField(
      controller: _ctrl,
      textInputAction: TextInputAction.search,
      onChanged: _onChanged,
      onSubmitted: (v) {
        _timer?.cancel();
        widget.onChanged?.call(v);
      },
      decoration: InputDecoration(
        hintText: widget.hint,
        isDense: true,
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIcon: !hasText
            ? null
            : IconButton(
                tooltip: 'Bersihkan',
                icon: const Icon(Icons.close_rounded, size: 18),
                onPressed: () {
                  _ctrl.clear();
                  _timer?.cancel();
                  setState(() {});
                  widget.onChanged?.call('');
                },
              ),
        hintStyle: const TextStyle(
          fontSize: 14,
          color: AppColors.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }
}
