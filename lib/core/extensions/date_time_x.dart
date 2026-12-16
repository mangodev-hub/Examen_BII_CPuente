import 'package:intl/intl.dart';

extension DateTimeX on DateTime? {
  // 24 julio 2016, 14:44
  String formattedDateTime(String languageCode) {
    if (this == null) return 'N/A';

    return DateFormat('d MMMM yyyy, HH:mm', languageCode).format(this!);
  }

  // 24 jul 2016
  String formattedDate(String languageCode) {
    if (this == null) return 'N/A';

    return DateFormat('d MMM yyyy', languageCode).format(this!);
  }

  // viernes, 24 julio
  String formattedWeekdayDate(String languageCode) {
    if (this == null) return 'N/A';

    return DateFormat('EEEE, d MMMM', languageCode).format(this!);
  }

  // 14:44
  String get formattedTime {
    if (this == null) return 'N/A';

    return DateFormat('HH:mm').format(this!);
  }

  // Hoy · Ayer · 24 jul 2016
  String formattedDayOrDate(String languageCode) {
    if (this == null) return 'N/A';

    if (isToday) return 'Hoy';
    if (isYesterday) return 'Ayer';

    return formattedDate(languageCode);
  }

  // 2016-07-24, solo para peticiones
  String get formattedForBackend {
    if (this == null) return '';

    return DateFormat('yyyy-MM-dd').format(this!);
  }

  bool get isToday {
    if (this == null) return false;

    final DateTime now = DateTime.now();

    return this!.year == now.year &&
        this!.month == now.month &&
        this!.day == now.day;
  }

  bool get isYesterday {
    if (this == null) return false;

    final DateTime yesterday = DateTime.now().subtract(const Duration(days: 1));

    return this!.year == yesterday.year &&
        this!.month == yesterday.month &&
        this!.day == yesterday.day;
  }
}
