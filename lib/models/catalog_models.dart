
import '../utils/format.dart';

class CategoryItem {
  const CategoryItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.type,
    required this.description,
    required this.inactive,
  });

  final String id, name, slug, type, description;
  final bool inactive; // nonaktif atau soft delete

  factory CategoryItem.fromJson(Map<String, dynamic> j) => CategoryItem(
        id: str(j['id']),
        name: str(j['name']),
        slug: str(j['slug']),
        type: str(j['type'], 'ticket'),
        description: str(j['description']),
        inactive: !toBool(j['isActive']) || j['deletedAt'] != null,
      );
}

class TicketItem {
  const TicketItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.validFrom,
    required this.validUntil,
    required this.stock,
    required this.inactive,
  });

  final String id, categoryId, name, description, price, imageUrl, validFrom, validUntil;
  final int stock;
  final bool inactive;

  factory TicketItem.fromJson(Map<String, dynamic> j) => TicketItem(
        id: str(j['id']),
        categoryId: str(j['categoryId']),
        name: str(j['name']),
        description: str(j['description']),
        price: str(j['price'], '0'),
        imageUrl: str(j['imageUrl']),
        validFrom: str(j['validFrom']),
        validUntil: str(j['validUntil']),
        stock: toInt(j['stock']),
        inactive: !toBool(j['isActive']) || j['deletedAt'] != null,
      );
}

class ScheduleItem {
  const ScheduleItem({
    required this.id,
    required this.name,
    required this.scheduleDate,
    required this.startTime,
    required this.endTime,
    required this.rentalPrice,
    required this.capacity,
    required this.booked,
    required this.inactive,
  });

  final String id, name, scheduleDate, startTime, endTime, rentalPrice;
  final int capacity, booked;
  final bool inactive;

  // Sesi dengan rentalPrice 0 tidak bisa disewa penuh.
  bool get rentable => double.tryParse(rentalPrice) != null && double.parse(rentalPrice) > 0;

  factory ScheduleItem.fromJson(Map<String, dynamic> j) => ScheduleItem(
        id: str(j['id']),
        name: str(j['name']), // di respons namanya `name`, saat kirim `sessionName`
        scheduleDate: str(j['scheduleDate']),
        startTime: str(j['startTime']),
        endTime: str(j['endTime']),
        rentalPrice: str(j['rentalPrice'], '0'),
        capacity: toInt(j['capacity']),
        booked: toInt(j['bookedCapacity']),
        inactive: !toBool(j['isActive']) || j['deletedAt'] != null,
      );
}