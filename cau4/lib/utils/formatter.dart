// lib/utils/formatter.dart
import 'package:intl/intl.dart';

class Formatter {
  static String currency(double amount) {
    // Fallback nếu không có intl:
    final s = amount.toStringAsFixed(0);
    final result = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) result.write('.');
      result.write(s[i]);
    }
    return '${result.toString()} ₫';
  }
}
