import '../utils/format.dart';

class TicketCheck {
  const TicketCheck({
    required this.ticketCode,
    required this.status,
    required this.ticketName,
    required this.orderCode,
    required this.visitDate,
    required this.scheduleText,
    required this.quantity,
    required this.remaining,
  });

  final String ticketCode, status, ticketName, orderCode, visitDate, scheduleText;
  final int quantity, remaining;

  factory TicketCheck.fromJson(dynamic data) {
    final j = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final s = j['schedule'] is Map<String, dynamic> ? j['schedule'] as Map<String, dynamic> : null;
    return TicketCheck(
      ticketCode: str(j['ticketCode']),
      status: str(j['status']),
      ticketName: str(j['ticketName'], '-'),
      orderCode: str(j['orderCode'], '-'),
      visitDate: str(j['visitDate']),
      scheduleText: s == null
          ? '-'
          : '${str(s['name'])} (${Fmt.time(s['startTime'])}-${Fmt.time(s['endTime'])})',
      quantity: toInt(j['quantity']),
      remaining: toInt(j['remainingTickets']),
    );
  }
}