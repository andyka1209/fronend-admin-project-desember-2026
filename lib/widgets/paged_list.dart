import 'package:material_ui/material_ui.dart';

import '../models/paged.dart';
import '../shared/widgets/app_states.dart';
import 'common.dart';

// Daftar data berhalaman (pagination) yang dipakai ulang oleh banyak layar.
// Memuat halaman 1 saat dibuat, lalu memuat halaman berikutnya saat discroll
// sampai bawah. Error & keadaan kosong ditampilkan dengan widget umum.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.fetch,
    required this.itemBuilder,
    this.emptyText = 'No data yet',
  });

  // Dipanggil dengan nomor halaman (mulai dari 1).
  final Future<Paged<T>> Function(int page) fetch;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final String emptyText;

  @override
  State<PagedList<T>> createState() => _PagedListState<T>();
}

class _PagedListState<T> extends State<PagedList<T>> {
  final _items = <T>[];
  final _scroll = ScrollController();
  int _page = 0;
  int _totalPages = 1;
  bool _loading = false;
  bool _initialLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadFirst();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients || _loading) return;
    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 200) _loadMore();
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
      return const AppLoadingState();
    }
    if (_error != null && _items.isEmpty) {
      return AppErrorState(message: _error!, onRetry: _loadFirst);
    }
    if (_items.isEmpty) {
      return AppEmptyState(title: widget.emptyText);
    }
    return ListView.builder(
      controller: _scroll,
      itemCount: _items.length + (_loading || _error != null ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < _items.length) {
          return widget.itemBuilder(context, _items[index]);
        }
        // Baris terakhir: indikator memuat atau tombol coba lagi.
        if (_error != null) {
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: OutlinedButton(
                onPressed: _loadMore,
                child: const Text('Try again'),
              ),
            ),
          );
        }
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}
