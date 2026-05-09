import 'package:intl/intl.dart';

class CurrencyFormatting {
  static NumberFormat? _cachedFormatter;
  
  static String format(num amount) {
    _cachedFormatter = NumberFormat.simpleCurrency(name: 'IDR', decimalDigits: 0);

    return _cachedFormatter!.format(amount);
  } 
}