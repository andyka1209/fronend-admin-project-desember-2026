import 'package:material_ui/material_ui.dart';

import '../models/catalog_models.dart';
import '../services/catalog_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

/// Tab "Jadwal" di layar Katalog: sesi dikelompokkan per tanggal.
class SchedulesTab extends StatefulWidget {
  const SchedulesTab({super.key});

  @override
  State<SchedulesTab> createState() => _SchedulesTabState();
}

class _SchedulesTabState extends State<SchedulesTab> {
  List<ScheduleItem> _items = const [];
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
      final items = <ScheduleItem>[];
      var page = 1;
      while (page <= 10) {
        final result = await CatalogService.schedules(page: page);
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

  Future<void> _edit(ScheduleItem? item) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ScheduleFormScreen(item: item)),
    );
    if (ok == true && mounted) _load();
  }

  /// "2026-12-01" -> "Senin, 1 Des". Jatuh ke tanggal mentah bila gagal parse.
  static String _dayLabel(String ymd) {
    final d = DateTime.tryParse(ymd);
    if (d == null) return ymd.isEmpty ? '-' : ymd;
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${days[d.weekday - 1]}, ${d.day} ${months[d.month - 1]}';
  }

  /// Kelompokkan per tanggal, pertahankan urutan data (sudah -scheduleDate).
  List<AppScheduleDay> _grouped() {
    final byDate = <String, List<ScheduleItem>>{};
    for (final s in _items) {
      byDate.putIfAbsent(s.scheduleDate, () => []).add(s);
    }
    return [
      for (final entry in byDate.entries)
        AppScheduleDay(
          label: _dayLabel(entry.key),
          caption: '${entry.value.length} sessions',
          entries: [
            for (final s in entry.value)
              AppScheduleEntry(
                timeLabel: '${Fmt.time(s.startTime)}–${Fmt.time(s.endTime)}',
                title: s.name.isEmpty ? '-' : s.name,
                subtitle:
                    '${s.booked}/${s.capacity} filled'
                    '${s.rentable ? ' • Rental ${Fmt.rupiah(s.rentalPrice)}' : ''}',
                badge: s.inactive
                    ? 'Inactive'
                    : (s.booked >= s.capacity ? 'Full' : 'Active'),
                badgeType: s.inactive
                    ? AppStatusType.neutral
                    : (s.booked >= s.capacity
                          ? AppStatusType.warning
                          : AppStatusType.success),
                onTap: () => _edit(s),
              ),
          ],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return AppScheduleView(
      title: 'Schedules',
      subtitle: 'Pool sessions per date',
      days: _grouped(),
      isLoading: _loading,
      errorMessage: _error,
      onRetry: _load,
      onRefresh: _load,
      onAdd: () => _edit(null),
      addLabel: 'Add schedule',
      headerAction: IconButton(
        tooltip: 'Reload',
        onPressed: _load,
        icon: const Icon(Icons.refresh_rounded),
      ),
    );
  }
}

class ScheduleFormScreen extends StatefulWidget {
  const ScheduleFormScreen({super.key, this.item});

  final ScheduleItem? item;

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name ?? '');
  late final _capacity = TextEditingController(
    text: widget.item?.capacity.toString() ?? '',
  );
  late final _rental = TextEditingController(
    text: widget.item == null
        ? '0'
        : toDouble(widget.item!.rentalPrice).round().toString(),
  );
  late String _date = widget.item?.scheduleDate ?? Fmt.ymd(DateTime.now());
  late String _start = widget.item == null
      ? '06:00'
      : Fmt.time(widget.item!.startTime);
  late String _end = widget.item == null
      ? '10:00'
      : Fmt.time(widget.item!.endTime);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _capacity.dispose();
    _rental.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.tryParse(_date) ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );
    if (d != null) setState(() => _date = Fmt.ymd(d));
  }

  Future<void> _pickTime(bool start) async {
    final parts = (start ? _start : _end).split(':');
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 6,
        minute: int.tryParse(parts[1]) ?? 0,
      ),
    );
    if (t == null) return;
    final v = '${Fmt.two(t.hour)}:${Fmt.two(t.minute)}';
    setState(() {
      if (start) {
        _start = v;
      } else {
        _end = v;
      }
    });
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_end.compareTo(_start) <= 0) {
      showMsg(
        context,
        'End time must be later than start time',
        error: true,
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await CatalogService.save(
        'schedules',
        id: widget.item?.id,
        body: {
          'sessionName': _name.text.trim(), // request memakai sessionName
          'scheduleDate': _date,
          'startTime': _start,
          'endTime': _end,
          'capacity': int.parse(_capacity.text.trim()),
          'rentalPrice': double.parse(_rental.text.trim().replaceAll(',', '.')),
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

  /// Soft delete / pulihkan sesi dari dalam form (butuh id yang sudah ada).
  Future<void> _toggleActive(BuildContext context) async {
    final item = widget.item;
    if (item == null) return;
    final ok = await toggleActive(
      context,
      resource: 'schedules',
      id: item.id,
      inactive: item.inactive,
      name: item.name,
    );
    if (ok && context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Add schedule' : 'Edit schedule'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AppTextField(
              controller: _name,
              label: 'Session name',
              hint: 'e.g. Morning Session',
              validator: (v) => (v ?? '').trim().length < 2
                  ? 'Session name must be at least 2 characters'
                  : null,
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Date: ${Fmt.date(_date)}',
              icon: Icons.calendar_today_rounded,
              variant: AppButtonVariant.ghost,
              onPressed: _pickDate,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Mulai $_start',
                    icon: Icons.schedule_rounded,
                    variant: AppButtonVariant.ghost,
                    onPressed: () => _pickTime(true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Selesai $_end',
                    icon: Icons.schedule_rounded,
                    variant: AppButtonVariant.ghost,
                    onPressed: () => _pickTime(false),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _capacity,
              label: 'Capacity',
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = int.tryParse((v ?? '').trim());
                return n == null || n < 0 ? 'Invalid capacity' : null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _rental,
              label: 'Whole-pool rental price (Rp)',
              hint: '0 = not available for full rental',
              keyboardType: TextInputType.number,
              validator: (v) {
                final n = double.tryParse(
                  (v ?? '').trim().replaceAll(',', '.'),
                );
                return n == null || n < 0 ? 'Invalid price' : null;
              },
            ),
            const SizedBox(height: 28),
            AppButton(
              label: 'Save',
              icon: Icons.check_rounded,
              isLoading: _saving,
              onPressed: _saving ? null : _save,
            ),
            if (widget.item != null) ...[
              const SizedBox(height: 12),
              AppButton(
                label: widget.item!.inactive
                    ? 'Restore schedule'
                    : 'Deactivate schedule',
                icon: widget.item!.inactive
                    ? Icons.restore_rounded
                    : Icons.block_rounded,
                variant: AppButtonVariant.ghost,
                onPressed: () => _toggleActive(context),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
