import 'package:material_ui/material_ui.dart';

import '../models/ticket_check.dart';
import '../services/admin_service.dart';
import '../services/api_service.dart';
import '../shared/swimease_ui.dart';
import '../widgets/common.dart';

/// Kasir untuk memeriksa & memakai kode tiket pelanggan (sekali pakai).
class CashierScreen extends StatefulWidget {
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  final _code = TextEditingController();
  bool _busy = false, _used = false;
  TicketCheck? _ticket;
  String? _error, _errorCode;

  static const _titles = {
    'TICKET_NOT_FOUND': 'Code not found',
    'TICKET_ALREADY_USED': 'Ticket already used',
    'TICKET_WRONG_DATE': 'Not the visit date',
    'TICKET_EXPIRED': 'Ticket expired',
    'TICKET_CANCELLED': 'Ticket cancelled',
    'TICKET_NOT_PAID': 'Ticket not paid',
    'TICKET_OUT_OF_VALIDITY': 'Outside validity period',
  };

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _ticket = null;
    _used = false;
    _error = null;
    _errorCode = null;
    _code.clear();
  });

  // Langkah 1: periksa tiket (belum dikonsumsi).
  Future<void> _check() async {
    final code = _code.text.trim().toUpperCase();
    _code.text = code;
    if (code.length < 8) {
      setState(() {
        _ticket = null;
        _error = 'Ticket code must be at least 8 characters';
        _errorCode = 'VALIDATION_ERROR';
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _errorCode = null;
      _ticket = null;
      _used = false;
    });
    try {
      final t = await AdminService.checkTicket(code);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errText(e);
        _errorCode = e is ApiException ? e.code : '';
        _busy = false;
      });
    }
  }

  // Langkah 2: konfirmasi -> tiket jadi Used (sekali pakai).
  Future<void> _confirm() async {
    final t = _ticket;
    if (t == null) return;
    final ok = await confirmDialog(
      context,
      title: 'Confirm ticket?',
      message:
          'Ticket ${t.ticketCode} will be marked as used and cannot be used again.',
      confirmText: 'Confirm entry',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final res = await AdminService.confirmTicket(t.ticketCode);
      if (!mounted) return;
      setState(() {
        _ticket = res;
        _used = true;
        _busy = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = errText(e);
        _errorCode = e is ApiException ? e.code : '';
        _ticket = null;
        _busy = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      maxWidth: 760,
      slivers: [
        sliverBox(
          const AppPageHeader(
            title: 'Cashier',
            subtitle: 'Check and confirm customer tickets',
          ),
        ),
        sliverGap(20),
        sliverBox(
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _code,
                  label: 'Ticket code',
                  hint: 'Enter the code from the customer',
                  prefixIcon: Icons.qr_code_2_rounded,
                  textCapitalization: TextCapitalization.characters,
                  keyboardType: TextInputType.text,
                  suffix: IconButton(
                    tooltip: 'Clear',
                    onPressed: _clear,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
                const SizedBox(height: 16),
                AppButton(
                  label: 'Check ticket',
                  icon: Icons.search_rounded,
                  isLoading: _busy,
                  onPressed: _busy ? null : _check,
                ),
              ],
            ),
          ),
        ),
        sliverGap(20),
        sliverBox(_result()),
      ],
    );
  }

  Widget _result() {
    if (_busy) {
      return const SizedBox(height: 220, child: AppLoadingState());
    }
    if (_error != null) {
      final code = _errorCode ?? '';
      final type = code == 'TICKET_ALREADY_USED'
          ? AppStatusType.neutral
          : code == 'TICKET_NOT_PAID'
          ? AppStatusType.warning
          : AppStatusType.danger;
      return _Panel(
        type: type,
        icon: Icons.cancel_outlined,
        title: _titles[code] ?? 'Verification failed',
        children: [
           Text(
            _error!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      );
    }
    final t = _ticket;
    if (t == null) return const SizedBox.shrink();
    return _Panel(
      type: _used ? AppStatusType.neutral : AppStatusType.success,
      icon: _used ? Icons.how_to_reg_rounded : Icons.verified_outlined,
      title: _used ? 'Ticket used successfully' : 'Ticket valid',
      children: [
        AppInfoCard(
          items: [
            AppInfoData('Code', t.ticketCode),
            AppInfoData('Ticket', t.ticketName),
            AppInfoData('Order', t.orderCode),
            AppInfoData('Visit date', Fmt.date(t.visitDate)),
            AppInfoData('Session', t.scheduleText),
            AppInfoData('Quantity', '${t.quantity} tickets'),
            AppInfoData('Remaining unused', '${t.remaining}', emphasize: true),
          ],
        ),
        if (!_used) ...[
          const SizedBox(height: 16),
          AppButton(
            label: 'Confirm entry',
            icon: Icons.check_circle_outline_rounded,
            onPressed: _confirm,
          ),
        ],
      ],
    );
  }
}

/// Panel besar berwarna sesuai hasil verifikasi.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.type,
    required this.icon,
    required this.title,
    required this.children,
  });

  final AppStatusType type;
  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final Color fg;
    final Color soft;
    switch (type) {
      case AppStatusType.success:
        fg = AppColors.success;
        soft = AppColors.successSoft;
      case AppStatusType.warning:
        fg = AppColors.warning;
        soft = AppColors.warningSoft;
      case AppStatusType.danger:
        fg = AppColors.danger;
        soft = AppColors.dangerSoft;
      case AppStatusType.primary:
        fg = AppColors.accent;
        soft = AppColors.accentSoft;
      case AppStatusType.neutral:
        fg = AppColors.neutral;
        soft = AppColors.neutralSoft;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        border: Border.all(color: const Color(0xFFE6F1FD)),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, size: 26, color: fg),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}
