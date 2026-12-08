import 'package:intl/intl.dart';

class Formatters {
  // Format currency in Korean Won (₩)
  static String formatCurrency(double amount) {
    final formatter = NumberFormat.currency(symbol: '₩', decimalDigits: 0);
    return formatter.format(amount.round());
  }

  static String formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatDateTime(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  static String formatQuantity(double quantity, String unit) {
    final cleanQty = quantity == quantity.roundToDouble()
        ? quantity.toInt().toString()
        : quantity.toStringAsFixed(1);
    return '$cleanQty $unit';
  }
}
