/// Utilities for rendering numerals and Latin text inside the Arabic UI.
library;

/// Converts Western Arabic numerals (0–9) into Eastern Arabic-Indic digits
/// (٠–٩) so counts and numbers read naturally in the right-to-left interface.
String toArabicDigits(Object? value) {
  final text = value.toString();
  final out = StringBuffer(text.length);
  for (var i = 0; i < text.length; i++) {
    final c = text.codeUnitAt(i);
    out.write(c >= 0x30 && c <= 0x39 ? _digit(c - 0x30) : text[i]);
  }
  return out.toString();
}

String _digit(int d) {
  switch (d) {
    case 0:
      return '٠';
    case 1:
      return '١';
    case 2:
      return '٢';
    case 3:
      return '٣';
    case 4:
      return '٤';
    case 5:
      return '٥';
    case 6:
      return '٦';
    case 7:
      return '٧';
    case 8:
      return '٨';
    case 9:
      return '٩';
    default:
      return '';
  }
}

/// Converts Arabic-Indic (`٠–٩`) and Eastern Arabic (`۰–۹`) digits to ASCII
/// `0–9`.
String toWesternDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + (rune - 0x0660));
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + (rune - 0x06F0));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

/// Parses an integer written in Western or Arabic digits, or null.
int? parseIntegerDigits(String raw) {
  final cleaned = toWesternDigits(raw.trim());
  if (cleaned.isEmpty) return null;
  return int.tryParse(cleaned);
}
