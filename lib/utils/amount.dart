import 'package:intl/intl.dart';

final _plain = RegExp(r'^-?\d+(\.\d+)?$');
final _grouped = RegExp(r'^-?\d{1,3}(,\d{3})+(\.\d+)?$');
final _display = NumberFormat('#,##0', 'en');

/// Reads "25000", "25000.5" or "25,000". Returns null for anything else.
double? parseAmount(String text) {
  final value = text.trim();
  if (_plain.hasMatch(value)) return double.parse(value);
  if (_grouped.hasMatch(value)) return double.parse(value.replaceAll(',', ''));
  return null;
}

/// An amount as shown on screen: no decimals, grouped, with the currency.
/// Text that is not a number is shown as it is.
String formatAmount(Object amount) {
  final value = amount is num ? amount : num.tryParse(amount.toString());
  return value == null
      ? '$amount SYP'
      : '${_display.format(value.truncate())} SYP';
}
