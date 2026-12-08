import '../utils/format.dart';

// Satu pengajuan sewa kolam dari GET /admin/pool-bookings.
// Backend mengirim baris tabel `pool_bookings` ditambah `scheduleName` (nama sesi).
class PoolBooking {
  const PoolBooking({
    required this.id,
    required this.requestCode,
    required this.scheduleId,
    required this.scheduleName,
    required this.bookingDate,
    required this.startTime,
    required this.endTime,
    required this.durationHours,
    required this.participantCount,
    required this.price,
    required this.status,
    required this.notes,
    required this.rejectionReason,
    required this.createdAt,
  });

  final String id, requestCode, scheduleId, scheduleName;
  final String bookingDate, startTime, endTime;
  final int durationHours, participantCount;
  final String price, status, notes, rejectionReason, createdAt;

  factory PoolBooking.fromJson(Map<String, dynamic> j) => PoolBooking(
    id: str(j['id']),
    requestCode: str(j['requestCode']),
    scheduleId: str(j['scheduleId']),
    scheduleName: str(j['scheduleName'], '-'),
    bookingDate: str(j['bookingDate']),
    startTime: str(j['startTime']),
    endTime: str(j['endTime']),
    durationHours: toInt(j['durationHours']),
    participantCount: toInt(j['participantCount']),
    price: str(j['price'], '0'),
    status: str(j['status']),
    notes: str(j['notes']),
    rejectionReason: str(j['rejectionReason']),
    createdAt: str(j['createdAt']),
  );
}
