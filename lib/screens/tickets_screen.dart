import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/catalog_models.dart';
import '../services/catalog_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

/// Tab "Tiket" di layar Katalog, memakai tampilan kartu produk.
class TicketsTab extends StatefulWidget {
  const TicketsTab({super.key});

  @override
  State<TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<TicketsTab> {
  List<TicketItem> _items = const [];
  List<CategoryItem> _categories = const [];
  String? _selectedCategory;
  String _search = '';
  bool _loading = true;
  String? _error;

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
      final cats = await CatalogService.ticketCategories();
      final items = <TicketItem>[];
      var page = 1;
      while (page <= 10) {
        final result = await CatalogService.tickets(
          page: page,
          search: _search,
        );
        items.addAll(result.items);
        if (result.page >= result.totalPages || result.items.isEmpty) break;
        page++;
      }
      if (!mounted) return;
      setState(() {
        _items = items;
        _categories = cats;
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

  Future<void> _edit(TicketItem? item) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TicketFormScreen(item: item)),
    );
    if (ok == true && mounted) _load();
  }

  Future<void> _toggle(TicketItem item) async {
    final ok = await toggleActive(
      context,
      resource: 'tickets',
      id: item.id,
      inactive: item.inactive,
      name: item.name,
    );
    if (ok && mounted) _load();
  }

  /// Stok 0 = habis (merah), <= 10 = menipis (kuning), selain itu aman.
  static AppStatusType _stockType(TicketItem t) {
    if (t.stock <= 0) return AppStatusType.danger;
    if (t.stock <= 10) return AppStatusType.warning;
    return AppStatusType.success;
  }

  List<TicketItem> get _filtered {
    if (_selectedCategory == null) return _items;
    return _items.where((t) => t.categoryId == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final categoryOptions = ['All', ..._categories.map((c) => c.name)];

    return AppCatalogView(
      title: 'Tickets',
      subtitle: 'Ticket products on sale',
      isLoading: _loading,
      errorMessage: _error,
      onRetry: _load,
      onRefresh: _load,
      searchHint: 'Search tickets...',
      onSearchChanged: (v) {
        _search = v.trim();
        _load();
      },
      categories: categoryOptions,
      selectedCategory: _selectedCategory == null ? 'All' : null,
      onCategorySelected: (label) {
        setState(() {
          _selectedCategory = label == 'All'
              ? null
              : _categories.firstWhere((c) => c.name == label).id;
        });
      },
      onAdd: () => _edit(null),
      addLabel: 'Add ticket',
      products: [
        for (final t in filtered)
          AppProductData(
            name: t.name.isEmpty ? '-' : t.name,
            priceText: Fmt.rupiah(t.price),
            categoryLabel: _categories
                .where((c) => c.id == t.categoryId)
                .map((c) => c.name)
                .firstOrNull,
            stockLabel: t.inactive
                ? 'Inactive'
                : (t.stock <= 0 ? 'Sold out' : 'Stock ${t.stock}'),
            stockType: t.inactive ? AppStatusType.neutral : _stockType(t),
            imageUrl: t.imageUrl,
            onTap: () => _edit(t),
            onEdit: () => _toggle(t),
          ),
      ],
    );
  }
}

class TicketFormScreen extends StatefulWidget {
  const TicketFormScreen({super.key, this.item});

  final TicketItem? item;

  @override
  State<TicketFormScreen> createState() => _TicketFormScreenState();
}

class _TicketFormScreenState extends State<TicketFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _desc = TextEditingController(
    text: widget.item?.description ?? '',
  );
  late final _price = TextEditingController(
    text: widget.item == null
        ? ''
        : toDouble(widget.item!.price).round().toString(),
  );
  late final _stock = TextEditingController(
    text: widget.item?.stock.toString() ?? '',
  );
  late String _from = widget.item?.validFrom ?? Fmt.ymd(DateTime.now());
  late String _until =
      widget.item?.validUntil ??
      Fmt.ymd(DateTime.now().add(const Duration(days: 365)));
  late String _imageUrl = widget.item?.imageUrl ?? '';
  String? _categoryId;
  List<CategoryItem> _categories = [];
  bool _loadingCats = true, _saving = false, _uploading = false;
  String? _catError;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.item?.categoryId;
    _loadCategories();
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    try {
      final list = await CatalogService.ticketCategories();
      if (!mounted) return;
      setState(() {
        _categories = list;
        _loadingCats = false;
        if (!list.any((c) => c.id == _categoryId)) _categoryId = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _catError = errText(e);
        _loadingCats = false;
      });
    }
  }

  Future<void> _pickDate(bool from) async {
    final current = DateTime.tryParse(from ? _from : _until) ?? DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() {
      if (from) {
        _from = Fmt.ymd(d);
      } else {
        _until = Fmt.ymd(d);
      }
    });
  }

  Future<void> _pickImage() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (x == null) return;
    setState(() => _uploading = true);
    try {
      final url = await CatalogService.uploadImage(x, 'tickets');
      if (!mounted) return;
      setState(() {
        _imageUrl = url;
        _uploading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _uploading = false);
      showMsg(context, errText(e), error: true);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_categoryId == null) {
      showMsg(context, 'Choose a ticket category first', error: true);
      return;
    }
    if (_until.compareTo(_from) < 0) {
      showMsg(
        context,
        'Valid until cannot be earlier than valid from',
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final desc = _desc.text.trim();
      await CatalogService.save(
        'tickets',
        id: widget.item?.id,
        body: {
          'categoryId': _categoryId,
          'name': _name.text.trim(),
          'description': desc.isEmpty ? null : desc,
          'price': double.parse(_price.text.trim().replaceAll(',', '.')),
          'stock': int.parse(_stock.text.trim()),
          'validFrom': _from,
          'validUntil': _until,
          if (_imageUrl.isNotEmpty) 'imageUrl': _imageUrl,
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
        title: Text(widget.item == null ? 'Add ticket' : 'Edit ticket'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_loadingCats)
              const LinearProgressIndicator()
            else if (_catError != null)
              Text(_catError!, style: const TextStyle(color: AppColors.danger))
            else
              DropdownButtonFormField<String>(
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: 'Category (ticket type)',
                ),
                items: [
                  for (final c in _categories)
                    DropdownMenuItem(value: c.id, child: Text(c.name)),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _name,
              label: 'Ticket name',
              validator: (v) => (v ?? '').trim().length < 2
                  ? 'Name must be at least 2 characters'
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _desc,
              label: 'Description (optional)',
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _price,
                    label: 'Price (Rp)',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = double.tryParse(
                        (v ?? '').trim().replaceAll(',', '.'),
                      );
                      return n == null || n < 0 ? 'Invalid price' : null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _stock,
                    label: 'Stock',
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      return n == null || n < 0 ? 'Invalid stock' : null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Mulai ${Fmt.date(_from)}',
                    variant: AppButtonVariant.ghost,
                    onPressed: () => _pickDate(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Sampai ${Fmt.date(_until)}',
                    variant: AppButtonVariant.ghost,
                    onPressed: () => _pickDate(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_imageUrl.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppTheme.radius),
                      child: Image.network(
                        _imageUrl,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: AppButton(
                    label: _uploading
                        ? 'Mengunggah...'
                        : (_imageUrl.isEmpty ? 'Choose image' : 'Change image'),
                    icon: Icons.image_outlined,
                    variant: AppButtonVariant.secondary,
                    isLoading: _uploading,
                    onPressed: _uploading ? null : _pickImage,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            AppButton(
              label: 'Save',
              icon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: (_saving || _uploading) ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
