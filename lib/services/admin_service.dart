import '../models/audit_log.dart';
import '../models/customer_models.dart';
import '../models/order_models.dart';
import '../models/paged.dart';
import '../models/pool_booking.dart';
import '../models/report_models.dart';
import '../models/ticket_check.dart';
import '../utils/format.dart';
import 'api_service.dart';

class AdminService {
  static const int limit = 20;

  /// Pengganti sementara [customerDetail] untuk test/preview tanpa backend.
  static Future<CustomerDetail> Function(String id)? customerDetailOverride;

  static Map<String, dynamic> _q(int page, Map<String, dynamic> more) =>
      {'page': page, 'limit': limit, ...more};

  static String? _day(DateTime? d) => d == null ? null : Fmt.ymd(d);

  // Backend membaca `to` sebagai awal hari, jadi ditambah 1 hari agar tanggal akhir ikut.
  static String? _dayAfter(DateTime? d) =>
      d == null ? null : Fmt.ymd(d.add(const Duration(days: 1)));

  // ---------- Dashboard & laporan ----------
  static Future<DashboardStats> dashboard() async =>
      DashboardStats.fromJson(await ApiService.get('/admin/dashboard'));

  static Map<String, dynamic> _reportQuery(DateTime from, DateTime to, String gran) =>
      {'from': Fmt.ymd(from), 'to': Fmt.ymd(to), 'granularity': gran};

  static Future<List<RevenueRow>> revenue(DateTime from, DateTime to, String gran) async {
    final data = await ApiService.get('/admin/reports/revenue', query: _reportQuery(from, to, gran));
    final rows = data is Map<String, dynamic> && data['rows'] is List ? data['rows'] as List : const [];
    return rows.whereType<Map<String, dynamic>>().map(RevenueRow.fromJson).toList();
  }

  static Future<String> revenueCsv(DateTime from, DateTime to, String gran) =>
      ApiService.getText('/admin/reports/revenue', query: {..._reportQuery(from, to, gran), 'format': 'csv'});

  // ---------- Pelanggan ----------
  static Future<Paged<Customer>> customers({int page = 1, String search = '', String? status}) async =>
      Paged.fromJson(
        await ApiService.get('/admin/customers', query: _q(page, {'search': search, 'status': status})),
        Customer.fromJson,
      );

  static Future<CustomerDetail> customerDetail(String id) async =>
      customerDetailOverride != null
          ? customerDetailOverride!(id)
          : CustomerDetail.fromJson(await ApiService.get('/admin/customers/$id'));

  static Future<void> setCustomerStatus(String id, String status, {String? reason}) async {
    await ApiService.patch('/admin/customers/$id/status', body: {
      'status': status,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  // ---------- Pesanan & pembayaran ----------
  static Future<Paged<OrderItem>> orders({
    int page = 1,
    String search = '',
    String? status,
    bool needsRefund = false,
    DateTime? from,
    DateTime? to,
  }) async =>
      Paged.fromJson(
        await ApiService.get('/admin/orders', query: _q(page, {
          'search': search,
          'status': status,
          'needsRefund': needsRefund ? 'true' : null,
          'from': _day(from),
          'to': _dayAfter(to),
        })),
        OrderItem.fromJson,
      );

  static Future<OrderDetail> orderDetail(String id) async =>
      OrderDetail.fromJson(await ApiService.get('/admin/orders/$id'));

  static Future<void> cancelOrder(String id, {String? reason}) async {
    await ApiService.post('/admin/orders/$id/cancel', body: {
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  static Future<void> setRefundFlag(String id, bool needsRefund, {String? reason}) async {
    await ApiService.post('/admin/orders/$id/refund-flag', body: {
      'needsRefund': needsRefund,
      if (reason != null && reason.isNotEmpty) 'reason': reason,
    });
  }

  static Future<Paged<PaymentItem>> payments({
    int page = 1,
    String? status,
    DateTime? from,
    DateTime? to,
  }) async =>
      Paged.fromJson(
        await ApiService.get('/admin/payments', query: _q(page, {
          'status': status,
          'from': _day(from),
          'to': _dayAfter(to),
        })),
        PaymentItem.fromJson,
      );

  // ---------- Reservasi sewa kolam ----------
  static Future<Paged<PoolBooking>> poolBookings({int page = 1, String? status}) async =>
      Paged.fromJson(
        await ApiService.get('/admin/pool-bookings', query: _q(page, {'status': status})),
        PoolBooking.fromJson,
      );

  static Future<void> approvePoolBooking(String id) async {
    await ApiService.post('/admin/pool-bookings/$id/approve');
  }

  static Future<void> rejectPoolBooking(String id, String reason) async {
    await ApiService.post('/admin/pool-bookings/$id/reject', body: {'reason': reason});
  }

  // ---------- Kasir ----------
  static Future<TicketCheck> checkTicket(String code) async =>
      TicketCheck.fromJson(await ApiService.post('/admin/tickets/check', body: {'ticketCode': code}));

  static Future<TicketCheck> confirmTicket(String code) async =>
      TicketCheck.fromJson(await ApiService.post('/admin/tickets/confirm', body: {'ticketCode': code}));

  // ---------- Audit log ----------
  // Khusus audit log, from/to berupa ISO datetime (bukan YYYY-MM-DD).
  static Future<Paged<AuditLog>> auditLogs({
    int page = 1,
    String entity = '',
    String action = '',
    DateTime? from,
    DateTime? to,
  }) async =>
      Paged.fromJson(
        await ApiService.get('/admin/audit-logs', query: _q(page, {
          'entity': entity,
          'action': action,
          'from': from == null ? null : DateTime(from.year, from.month, from.day).toUtc().toIso8601String(),
          'to': to == null ? null : DateTime(to.year, to.month, to.day, 23, 59, 59).toUtc().toIso8601String(),
        })),
        AuditLog.fromJson,
      );
}