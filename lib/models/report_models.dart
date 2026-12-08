import '../utils/format.dart';

Map<String, dynamic> _m(dynamic v) => v is Map<String, dynamic> ? v : <String, dynamic>{};

// Isi GET /admin/dashboard. Tiap bagian disimpan sebagai map, dibaca di layar dengan toInt().
class DashboardStats {
  const DashboardStats({
    required this.revenue,
    required this.orders,
    required this.tickets,
    required this.customers,
    required this.pool,
    required this.poolBookings,
  });

  final Map<String, dynamic> revenue, orders, tickets, customers, pool, poolBookings;

  factory DashboardStats.fromJson(dynamic data) {
    final j = _m(data);
    return DashboardStats(
      revenue: _m(j['revenue']),
      orders: _m(j['orders']),
      tickets: _m(j['tickets']),
      customers: _m(j['customers']),
      pool: _m(j['poolOccupancy']),
      poolBookings: _m(j['poolBookings']),
    );
  }
}

class RevenueRow {
  const RevenueRow({required this.period, required this.orders, required this.revenue});

  final String period, revenue;
  final int orders;

  factory RevenueRow.fromJson(Map<String, dynamic> j) => RevenueRow(
        period: str(j['period']),
        orders: toInt(j['orders']),
        revenue: str(j['grossRevenue'], '0'),
      );
}