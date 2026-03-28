import 'package:intl/intl.dart';

class CurrencyFormatter {
  // Format currency with safe locale handling
  static String formatCurrency(double amount) {
    try {
      return NumberFormat('#,###', 'id_ID').format(amount);
    } catch (e) {
      // Fallback if locale not initialized
      return amount
          .toStringAsFixed(0)
          .replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]},',
          );
    }
  }

  // Format date with safe locale handling
  static String formatDate(DateTime date) {
    try {
      return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(date);
    } catch (e) {
      // Fallback if locale not initialized
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'Mei',
        'Jun',
        'Jul',
        'Agu',
        'Sep',
        'Okt',
        'Nov',
        'Des',
      ];
      final month = months[date.month - 1];
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');
      return '${date.day.toString().padLeft(2, '0')} $month ${date.year}, $hour:$minute';
    }
  }

  // Format percentage
  static String formatPercentage(double percentage) {
    return percentage.toStringAsFixed(1);
  }
}
