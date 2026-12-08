import 'dart:math';

import '../utils/format.dart';

class Paged<T> {
  const Paged({
    required this.items,
    required this.page,
    required this.totalPages,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int totalPages;
  final int total;

  factory Paged.fromJson(dynamic data, T Function(Map<String, dynamic>) mapper) {
    final map = data is Map<String, dynamic> ? data : <String, dynamic>{};
    final raw = map['items'] is List ? map['items'] as List : const [];
    final p = map['pagination'] is Map<String, dynamic>
        ? map['pagination'] as Map<String, dynamic>
        : <String, dynamic>{};
    return Paged<T>(
      items: raw.whereType<Map<String, dynamic>>().map(mapper).toList(),
      page: toInt(p['page']),
      totalPages: max(1, toInt(p['totalPages'])),
      total: toInt(p['total']),
    );
  }
}