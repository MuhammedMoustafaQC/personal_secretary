import 'dart:math';
import 'package:intl/intl.dart';

/// Extension methods for number formatting (double, int).
///
/// Provides currency and number formatting methods.
extension DoubleExtensions on double {
  /// Format as currency (EGP)
  /// Example: 1234.56 -> "1,234.56 EGP"
  String toCurrency({String symbol = 'EGP', int decimalDigits = 2}) {
    final formatter = NumberFormat.currency(
      symbol: symbol,
      decimalDigits: decimalDigits,
      locale: 'en_US',
    );
    return formatter.format(this);
  }

  /// Format as compact currency
  /// Example: 1234567.89 -> "1.23M EGP"
  String toCompactCurrency({String symbol = 'EGP'}) {
    final formatter = NumberFormat.compactCurrency(
      symbol: symbol,
      decimalDigits: 2,
      locale: 'en_US',
    );
    return formatter.format(this);
  }

  /// Format with thousand separators
  /// Example: 1234567.89 -> "1,234,567.89"
  String toFormattedNumber({int decimalDigits = 2}) {
    final formatter = NumberFormat('#,##0.${'0' * decimalDigits}', 'en_US');
    return formatter.format(this);
  }

  /// Format as percentage
  /// Example: 0.75 -> "75%"
  String toPercentage({int decimalDigits = 0}) {
    final formatter = NumberFormat.percentPattern();
    formatter.minimumFractionDigits = decimalDigits;
    formatter.maximumFractionDigits = decimalDigits;
    return formatter.format(this);
  }

  /// Round to specific decimal places
  double roundToDecimal(int decimalPlaces) {
    final factor = pow(10, decimalPlaces).toDouble();
    return (this * factor).round() / factor;
  }

  /// Check if number is positive
  bool get isPositive => this > 0;

  /// Check if number is negative
  bool get isNegative => this < 0;

  /// Get absolute value
  double get absolute => abs();
}

extension IntExtensions on int {
  /// Format as currency (EGP)
  String toCurrency({String symbol = 'EGP'}) {
    return toDouble().toCurrency(symbol: symbol, decimalDigits: 0);
  }

  /// Format with thousand separators
  /// Example: 1234567 -> "1,234,567"
  String toFormattedNumber() {
    final formatter = NumberFormat('#,##0', 'en_US');
    return formatter.format(this);
  }

  /// Convert to ordinal (1st, 2nd, 3rd, etc.)
  String toOrdinal() {
    if (this % 100 >= 11 && this % 100 <= 13) {
      return '${this}th';
    }
    switch (this % 10) {
      case 1:
        return '${this}st';
      case 2:
        return '${this}nd';
      case 3:
        return '${this}rd';
      default:
        return '${this}th';
    }
  }

  /// Convert to Roman numerals (1-3999)
  String toRoman() {
    if (this < 1 || this > 3999) {
      return toString();
    }

    const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const symbols = [
      'M',
      'CM',
      'D',
      'CD',
      'C',
      'XC',
      'L',
      'XL',
      'X',
      'IX',
      'V',
      'IV',
      'I'
    ];

    var result = '';
    var remaining = this;

    for (var i = 0; i < values.length; i++) {
      while (remaining >= values[i]) {
        result += symbols[i];
        remaining -= values[i];
      }
    }

    return result;
  }

  /// Check if even
  bool get isEven => this % 2 == 0;

  /// Check if odd
  bool get isOdd => this % 2 != 0;
}
