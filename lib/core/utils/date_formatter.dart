import 'package:intl/intl.dart';

class DateFormatter {
  const DateFormatter._();

  static final DateFormat _shortDate = DateFormat('MMM d');
  static final DateFormat _fullDate = DateFormat('MM/dd/yyyy');
  static final DateFormat _time = DateFormat('h:mm a');
  static final DateFormat _month = DateFormat('MMMM');
  static final DateFormat _isoDate = DateFormat('yyyy-MM-dd');

  static String shortDate(DateTime date) => _shortDate.format(date);
  static String fullDate(DateTime date) => _fullDate.format(date);
  static String time(DateTime date) => _time.format(date);
  static String monthName(DateTime date) => _month.format(date);
  static String isoDate(DateTime date) => _isoDate.format(date);

  static String rangeLabel(DateTime start, DateTime end) {
    return '${_shortDate.format(start)} - ${DateFormat('MMM d, yyyy').format(end)}';
  }
}
