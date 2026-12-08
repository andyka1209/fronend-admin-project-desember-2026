import '../utils/format.dart';

class Customer {
  const Customer({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
  });

  final String id, name, email, phone, role, status;

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: str(j['id']),
        name: str(j['name']),
        email: str(j['email']),
        phone: str(j['phone']),
        role: str(j['role']),
        status: str(j['status'], 'active'),
      );
}

class OrderBrief {
  const OrderBrief({
    required this.orderCode,
    required this.status,
    required this.totalAmount,
    required this.itemName,
    required this.createdAt,
  });

  final String orderCode, status, totalAmount, itemName, createdAt;

  factory OrderBrief.fromJson(Map<String, dynamic> j) => OrderBrief(
        orderCode: str(j['orderCode']),
        status: str(j['status']),
        totalAmount: str(j['totalAmount'], '0'),
        itemName: str(j['itemName']),
        createdAt: str(j['createdAt']),
      );
}

class CustomerDetail {
  const CustomerDetail({
    required this.customer,
    required this.address,
    required this.createdAt,
    required this.totalOrders,
    required this.totalSpent,
    required this.recentOrders,
  });

  final Customer customer;
  final String address, createdAt, totalSpent;
  final int totalOrders;
  final List<OrderBrief> recentOrders;

  factory CustomerDetail.fromJson(dynamic data) {
    final j = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final stats = j['stats'] is Map<String, dynamic> ? j['stats'] as Map<String, dynamic> : <String, dynamic>{};
    final recent = j['recentOrders'] is List ? j['recentOrders'] as List : const [];
    return CustomerDetail(
      customer: Customer.fromJson(j),
      address: str(j['address']),
      createdAt: str(j['createdAt']),
      totalOrders: toInt(stats['totalOrders']),
      totalSpent: str(stats['totalSpent'], '0'),
      recentOrders: recent.whereType<Map<String, dynamic>>().map(OrderBrief.fromJson).toList(),
    );
  }
}