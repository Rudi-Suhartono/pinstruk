import 'package:intl/intl.dart';

class CurrencyFormatting {
  static NumberFormat? _cachedFormatter;
  
  static String format(num amount) {
    _cachedFormatter = NumberFormat.currency(locale: 'id', name: 'IDR', decimalDigits: 0, symbol: '');

    return _cachedFormatter!.format(amount);
  } 
}