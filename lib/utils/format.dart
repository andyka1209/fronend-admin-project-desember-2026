String str(dynamic v, [String def = '']) => v == null ? def : v.toString();

int toInt(dynamic v) {
  if (v is num) return v.toInt();
  return int.tryParse(str(v)) ?? 0;
}

double toDouble(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse(str(v)) ?? 0;
}

bool toBool(dynamic v) => v == true;

class Fmt {
  static String two(int n) => n.toString().padLeft(2, '0');

  // "25000.00" -> "Rp 25.000"
  static String rupiah(dynamic v) {
    final n = toDouble(v).round();
    final digits = n.abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return '${n < 0 ? '-' : ''}Rp $buf';
  }

  static String ymd(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

  static DateTime? _parse(dynamic v) {
    final t = str(v);
    if (t.isEmpty) return null;
    return DateTime.tryParse(t)?.toLocal();
  }

  static String date(dynamic v) {
    final d = _parse(v);
    if (d == null) return str(v, '-');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  static String dateTime(dynamic v) {
    final d = _parse(v);
    if (d == null) return str(v, '-');
    return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
  }

  // "06:00:00" -> "06:00"
  static String time(dynamic v) {
    final t = str(v);
    return t.length >= 5 ? t.substring(0, 5) : t;
  }

  // "Tiket Dewasa" -> "tiket-dewasa"
  static String slugify(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}