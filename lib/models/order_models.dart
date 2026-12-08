import '../utils/format.dart';

class OrderItem {
  const OrderItem({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.itemName,
    required this.quantity,
    required this.totalAmount,
    required this.needsRefund,
    required this.createdAt,
    required this.userEmail,
    required this.userName,
  });

  final String id, orderCode, status, itemName, totalAmount, createdAt, userEmail, userName;
  final int quantity;
  final bool needsRefund;

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        id: str(j['id']),
        orderCode: str(j['orderCode']),
        status: str(j['status']),
        itemName: str(j['itemName']),
        quantity: toInt(j['quantity']),
        totalAmount: str(j['totalAmount'], '0'),
        needsRefund: toBool(j['needsRefund']),
        createdAt: str(j['createdAt']),
        userEmail: str(j['userEmail']),
        userName: str(j['userName']),
      );
}

class OrderTicket {
  const OrderTicket({required this.code, required this.status, required this.usedAt});

  final String code, status, usedAt;

  factory OrderTicket.fromJson(Map<String, dynamic> j) => OrderTicket(
        code: str(j['ticketCode']),
        status: str(j['status']),
        usedAt: str(j['usedAt']),
      );
}

class OrderDetail {
  const OrderDetail({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.itemKind,
    required this.itemName,
    required this.unitPrice,
    required this.totalAmount,
    required this.visitDate,
    required this.startTime,
    required this.endTime,
    required this.notes,
    required this.refundReason,
    required this.createdAt,
    required this.quantity,
    required this.needsRefund,
    required this.tickets,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.paidAt,
  });

  final String id, orderCode, status, itemKind, itemName, unitPrice, totalAmount;
  final String visitDate, startTime, endTime, notes, refundReason, createdAt;
  final String paymentStatus, paymentMethod, paidAt;
  final int quantity;
  final bool needsRefund;
  final List<OrderTicket> tickets;

  bool get cancellable => status == 'pending_payment' || status == 'paid';

  factory OrderDetail.fromJson(dynamic data) {
    final j = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final pay = j['payment'] is Map<String, dynamic> ? j['payment'] as Map<String, dynamic> : <String, dynamic>{};
    final tix = j['tickets'] is List ? j['tickets'] as List : const [];
    return OrderDetail(
      id: str(j['id']),
      orderCode: str(j['orderCode']),
      status: str(j['status']),
      itemKind: str(j['itemKind']),
      itemName: str(j['itemName']),
      unitPrice: str(j['unitPrice'], '0'),
      totalAmount: str(j['totalAmount'], '0'),
      visitDate: str(j['visitDate']),
      startTime: str(j['startTime']),
      endTime: str(j['endTime']),
      notes: str(j['notes']),
      refundReason: str(j['refundReason']),
      createdAt: str(j['createdAt']),
      quantity: toInt(j['quantity']),
      needsRefund: toBool(j['needsRefund']),
      tickets: tix.whereType<Map<String, dynamic>>().map(OrderTicket.fromJson).toList(),
      paymentStatus: str(pay['status']),
      paymentMethod: str(pay['method']),
      paidAt: str(pay['paidAt']),
    );
  }
}

class PaymentItem {
  const PaymentItem({
    required this.orderCode,
    required this.userEmail,
    required this.status,
    required this.method,
    required this.amount,
    required this.paidAt,
    required this.createdAt,
  });

  final String orderCode, userEmail, status, method, amount, paidAt, createdAt;

  factory PaymentItem.fromJson(Map<String, dynamic> j) => PaymentItem(
        orderCode: str(j['orderCode']),
        userEmail: str(j['userEmail']),
        status: str(j['status']),
        method: str(j['method']),
        amount: str(j['amount'], '0'),
        paidAt: str(j['paidAt']),
        createdAt: str(j['createdAt']),
      );
}