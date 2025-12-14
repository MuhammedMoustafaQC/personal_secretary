/// Extension methods for String manipulation.
///
/// Provides commonly used string operations throughout the app.
extension StringExtensions on String {
  /// Capitalize first letter
  /// Example: "hello world" -> "Hello world"
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Capitalize each word
  /// Example: "hello world" -> "Hello World"
  String get capitalizeWords {
    if (isEmpty) return this;
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Check if string is empty or null
  bool get isNullOrEmpty => isEmpty;

  /// Check if string is not empty
  bool get isNotNullOrEmpty => isNotEmpty;

  /// Truncate string to specific length with ellipsis
  /// Example: "Hello World".truncate(8) -> "Hello..."
  String truncate(int maxLength, {String ellipsis = '...'}) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength - ellipsis.length)}$ellipsis';
  }

  /// Remove all whitespace
  String get removeWhitespace => replaceAll(RegExp(r'\s+'), '');

  /// Check if string is a valid email
  bool get isValidEmail {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(this);
  }

  /// Check if string is a valid phone number (Egyptian format)
  bool get isValidPhone {
    final phoneRegex = RegExp(r'^(01)[0-9]{9}$');
    return phoneRegex.hasMatch(removeWhitespace);
  }

  /// Parse to DateTime (returns null if invalid)
  DateTime? toDateTime() {
    try {
      return DateTime.parse(this);
    } catch (e) {
      return null;
    }
  }

  /// Parse to double (returns null if invalid)
  double? toDoubleOrNull() {
    try {
      return double.parse(this);
    } catch (e) {
      return null;
    }
  }

  /// Parse to int (returns null if invalid)
  int? toIntOrNull() {
    try {
      return int.parse(this);
    } catch (e) {
      return null;
    }
  }

  /// Reverse string
  String get reverse => split('').reversed.join();

  /// Check if string contains only digits
  bool get isNumeric => RegExp(r'^\d+$').hasMatch(this);

  /// Check if string contains only letters
  bool get isAlpha => RegExp(r'^[a-zA-Z]+$').hasMatch(this);

  /// Check if string contains only alphanumeric characters
  bool get isAlphanumeric => RegExp(r'^[a-zA-Z0-9]+$').hasMatch(this);

  /// Remove Arabic diacritics (tashkeel)
  String get removeArabicDiacritics {
    return replaceAll(RegExp(r'[\u064B-\u065F]'), '');
  }

  /// Check if string is Arabic
  bool get isArabic {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(this);
  }

  /// Mask string (for sensitive data like passwords)
  /// Example: "password123".mask() -> "********123"
  String mask({int visibleCount = 3, String maskChar = '*'}) {
    if (length <= visibleCount) return this;
    final masked = maskChar * (length - visibleCount);
    return '$masked${substring(length - visibleCount)}';
  }

  /// Get initials from name
  /// Example: "Ahmed Mohamed Ali" -> "AMA"
  String get initials {
    final words = trim().split(RegExp(r'\s+'));
    if (words.isEmpty) return '';
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    }
    return words.map((word) => word[0].toUpperCase()).join();
  }
}

/// Extension for nullable strings
extension NullableStringExtensions on String? {
  /// Check if string is null or empty
  bool get isNullOrEmpty => this == null || this!.isEmpty;

  /// Check if string is not null and not empty
  bool get isNotNullOrEmpty => this != null && this!.isNotEmpty;

  /// Get value or default
  String orDefault(String defaultValue) => this ?? defaultValue;

  /// Get value or empty string
  String get orEmpty => this ?? '';
}
