/// Simple formatting helpers without needing external packages.
class Formatters {
  Formatters._();

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  static String formatDate(DateTime dt) {
    final dayName = _weekdays[dt.weekday - 1];
    final monthName = _months[dt.month - 1];
    return '$dayName, ${dt.day} $monthName';
  }

  static String formatTime(DateTime dt) {
    final hour24 = dt.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  static String formatDateTime(DateTime dt) {
    return '${formatDate(dt)} · ${formatTime(dt)}';
  }

  static String formatPrice(int amount) {
    final str = amount.toString();
    if (str.length <= 3) return 'Rs. $str';
    final buffer = StringBuffer();
    final remainder = str.length % 3;
    if (remainder > 0) {
      buffer.write(str.substring(0, remainder));
      buffer.write(',');
    }
    for (var i = remainder; i < str.length; i += 3) {
      buffer.write(str.substring(i, i + 3));
      if (i + 3 < str.length) buffer.write(',');
    }
    return 'Rs. $buffer';
  }
}
