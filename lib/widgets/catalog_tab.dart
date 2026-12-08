import 'package:material_ui/material_ui.dart';

import '../models/paged.dart';
import 'paged_list.dart';

class CatalogTab<T> extends StatefulWidget {
  const CatalogTab({
    super.key,
    required this.fetch,
    required this.tileBuilder,
    required this.onAdd,
  });

  final Future<Paged<T>> Function(int page, String search) fetch;
  final Widget Function(BuildContext context, T item, VoidCallback reload) tileBuilder;
  final Future<bool?> Function(BuildContext context) onAdd;

  @override
  State<CatalogTab<T>> createState() => _CatalogTabState<T>();
}

class _CatalogTabState<T> extends State<CatalogTab<T>> {
  final _search = TextEditingController();
  String _applied = '';
  int _version = 0;

  void _reload() => setState(() => _version++);

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await widget.onAdd(context);
          if (ok == true && mounted) _reload();
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (v) => setState(() { _applied = v.trim(); _version++; }),
              decoration: const InputDecoration(
                hintText: 'Cari...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: PagedList<T>(
              key: ValueKey('$_applied|$_version'),
              fetch: (p) => widget.fetch(p, _applied),
              itemBuilder: (c, item) => widget.tileBuilder(c, item, _reload),
              emptyText: 'Belum ada data',
            ),
          ),
        ],
      ),
    );
  }
}