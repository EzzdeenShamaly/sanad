/// Turns Arabic digits (٠-٩ and ۰-۹) into 0-9 and drops the outer spaces, so
/// a number is saved the same way whatever keyboard wrote it.
String normalizeDigits(String text) =>
    text.trim().replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
      final code = match[0]!.codeUnitAt(0);
      return '${code - (code >= 0x06F0 ? 0x06F0 : 0x0660)}';
    });

/// A Palestinian ID number is exactly 9 digits.
bool isValidIdNumber(String text) =>
    RegExp(r'^[0-9]{9}$').hasMatch(normalizeDigits(text));
