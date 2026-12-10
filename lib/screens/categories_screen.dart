import 'package:material_ui/material_ui.dart';

import '../models/catalog_models.dart';
import '../services/catalog_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

/// Tab kategori di dalam layar Katalog.
class CategoriesTab extends StatefulWidget {
  const CategoriesTab({super.key});

  @override
  State<CategoriesTab> createState() => _CategoriesTabState();
}

class _CategoriesTabState extends State<CategoriesTab> {
  List<CategoryItem>? _items;
  String? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // Kategori biasanya sedikit, jadi beberapa halaman sekaligus cukup.
      final items = <CategoryItem>[];
      var page = 1;
      while (page <= 5) {
        final result = await CatalogService.categories(page: page);
        items.addAll(result.items);
        if (result.page >= result.totalPages || result.items.isEmpty) break;
        page++;
      }
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errText(e);
        _loading = false;
      });
    }
  }

  Future<void> _edit(CategoryItem? item) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CategoryFormScreen(item: item)),
    );
    if (ok == true && mounted) _load();
  }

  Future<void> _toggle(CategoryItem item) async {
    final ok = await toggleActive(
      context,
      resource: 'categories',
      id: item.id,
      inactive: item.inactive,
      name: item.name,
    );
    if (ok && mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items ?? const <CategoryItem>[];
    return AppCategoriesView(
      title: 'Categories',
      subtitle: 'Groups for tickets and schedules',
      isLoading: _loading,
      errorMessage: _error,
      onRetry: _load,
      onRefresh: _load,
      onAdd: () => _edit(null),
      addLabel: 'Add category',
      categories: [
        for (final c in items)
          AppCategoryData(
            name: c.name,
            caption:
                '${c.slug} • ${c.type == 'ticket' ? 'Ticket' : 'Schedule / rental'}'
                '${c.inactive ? ' • Inactive' : ''}',
            icon: c.type == 'ticket'
                ? Icons.confirmation_number_outlined
                : Icons.event_available_outlined,
            onTap: () => _edit(c),
            onEdit: () => _edit(c),
            menu: CategoryItemMenu(
              inactive: c.inactive,
              onEdit: () => _edit(c),
              onToggle: () => _toggle(c),
            ),
          ),
      ],
    );
  }
}

/// Menu aksi kartu kategori: ubah atau nonaktifkan/pulihkan.
class CategoryItemMenu extends StatelessWidget {
  const CategoryItemMenu({
    super.key,
    required this.inactive,
    required this.onEdit,
    required this.onToggle,
  });

  final bool inactive;
  final VoidCallback onEdit;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Actions',
      icon: const Icon(Icons.more_vert_rounded, size: 20),
      onSelected: (v) => v == 'edit' ? onEdit() : onToggle(),
      itemBuilder: (_) => [
        const PopupMenuItem(value: 'edit', child: Text('Edit')),
        PopupMenuItem(
          value: 'toggle',
          child: Text(inactive ? 'Restore' : 'Delete'),
        ),
      ],
    );
  }
}

class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key, this.item});

  final CategoryItem? item; // null = tambah baru

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _slug = TextEditingController(text: widget.item?.slug ?? '');
  late final _desc = TextEditingController(
    text: widget.item?.description ?? '',
  );
  late String _type = widget.item?.type ?? 'ticket';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _slug.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final name = _name.text.trim();
      final slug = _slug.text.trim().isEmpty
          ? Fmt.slugify(name)
          : _slug.text.trim();
      final desc = _desc.text.trim();
      await CatalogService.save(
        'categories',
        id: widget.item?.id,
        body: {
          'name': name,
          'slug': slug,
          'type': _type,
          'description': desc.isEmpty ? null : desc,
        },
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMsg(context, errText(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add category' : 'Edit category'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(
              controller: _name,
              label: 'Name',
              validator: (v) => (v ?? '').trim().length < 2
                  ? 'Name must be at least 2 characters'
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _slug,
              label: 'Slug',
              hint: 'Leave empty to auto-generate from name',
              validator: (v) {
                final t = (v ?? '').trim();
                if (t.isEmpty) return null;
                return RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(t)
                    ? null
                    : 'Lowercase letters, numbers, and hyphens';
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: 'ticket', child: Text('Ticket')),
                DropdownMenuItem(
                  value: 'schedule',
                  child: Text('Schedule / pool rental'),
                ),
              ],
              onChanged: (v) => setState(() => _type = v ?? 'ticket'),
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _desc,
              label: 'Description (optional)',
              maxLines: 3,
            ),
            const SizedBox(height: 28),
            AppButton(
              label: 'Save',
              icon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
