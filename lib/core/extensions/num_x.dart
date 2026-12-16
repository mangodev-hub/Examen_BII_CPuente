import 'package:intl/intl.dart';

extension NumX on num {
  // 5,897
  String humanizedCount({int? decimalDigits}) {
    return NumberFormat.decimalPatternDigits(decimalDigits: decimalDigits)
        .format(this);
  }

  String humanizedCurrency(String code) {
    return NumberFormat.simpleCurrency(name: code).format(this);
  }

  // 1.2K
  String humanizedCompact() {
    return NumberFormat.compact().format(this);
  }
}
