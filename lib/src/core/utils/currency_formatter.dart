import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _format = NumberFormat.currency(
    locale: 'ar_DZ',
    symbol: 'د.ج',
    decimalDigits: 2,
  );

  static String format(double amount) {
    return _format.format(amount);
  }
}
