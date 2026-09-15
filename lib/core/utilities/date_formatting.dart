import 'package:intl/intl.dart';

class DateFormatting {
  const DateFormatting._();

  static String time(DateTime value, String locale) => DateFormat.jm(locale).format(value.toLocal());

  static String date(DateTime value, String locale) => DateFormat.yMMMd(locale).format(value.toLocal());

  static String dateTime(DateTime value, String locale) => DateFormat.yMMMd(locale).add_jm().format(value.toLocal());

  static String weekdayDate(DateTime value, String locale) => DateFormat.MMMEd(locale).format(value.toLocal());

  static String duration(Duration value) {
    final int hours = value.inHours;
    final int minutes = value.inMinutes.remainder(60);
    if (hours <= 0) {
      return '${minutes}m';
    }
    return '${hours}h ${minutes}m';
  }

  static String relative(DateTime value, String locale) {
    final Duration diff = DateTime.now().difference(value);
    if (diff.inSeconds < 60) {
      return 'just now';
    }
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    }
    if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    }
    return date(value, locale);
  }
}
