import 'package:flutter/services.dart';

final RegExp _nonDigitPattern = RegExp(r'[^0-9]');
final RegExp _leadingZeroPattern = RegExp(r'^0+(?=\d)');

/// Formats a VND value for display without a currency suffix.
///
/// VND values in this app are whole numbers, so any fractional part is rounded.
String formatVndInput(num value) {
  final rounded = value.round();
  final sign = rounded < 0 ? '-' : '';
  final digits = rounded.abs().toString();
  return '$sign${_groupDigits(digits)}';
}

/// Formats a VND value for display, for example `50000` as `50.000 đ`.
String formatMoney(num value) => '${formatVndInput(value)} đ';

/// Parses a formatted VND input back to its numeric value.
///
/// Returns `null` when [value] contains no digits. Separators and the currency
/// suffix are ignored.
double? parseVndInput(String value) {
  final digits = value.replaceAll(_nonDigitPattern, '');
  if (digits.isEmpty) return null;
  return double.tryParse(digits);
}

String _groupDigits(String digits) {
  final buffer = StringBuffer();
  for (var index = 0; index < digits.length; index++) {
    if (index > 0 && (digits.length - index) % 3 == 0) buffer.write('.');
    buffer.write(digits[index]);
  }
  return buffer.toString();
}

/// Keeps a non-negative, whole-number VND input grouped by thousands.
///
/// Cursor and selection offsets are mapped by their position among the digits,
/// so inserting or deleting a digit in the middle does not jump to the end.
class VndCurrencyInputFormatter extends TextInputFormatter {
  const VndCurrencyInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final rawDigits = newValue.text.replaceAll(_nonDigitPattern, '');
    if (rawDigits.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final normalizedDigits = rawDigits.replaceFirst(_leadingZeroPattern, '');
    final removedLeadingZeros = rawDigits.length - normalizedDigits.length;
    final formatted = _groupDigits(normalizedDigits);

    int mapOffset(int rawOffset) {
      final safeOffset = rawOffset.clamp(0, newValue.text.length);
      final digitsBeforeCursor = newValue.text
          .substring(0, safeOffset)
          .replaceAll(_nonDigitPattern, '')
          .length;
      final targetDigitCount = (digitsBeforeCursor - removedLeadingZeros).clamp(
        0,
        normalizedDigits.length,
      );
      if (targetDigitCount == 0) return 0;

      var seenDigits = 0;
      for (var index = 0; index < formatted.length; index++) {
        if (formatted.codeUnitAt(index) >= 48 &&
            formatted.codeUnitAt(index) <= 57) {
          seenDigits++;
          if (seenDigits == targetDigitCount) return index + 1;
        }
      }
      return formatted.length;
    }

    final selection = newValue.selection.isValid
        ? TextSelection(
            baseOffset: mapOffset(newValue.selection.baseOffset),
            extentOffset: mapOffset(newValue.selection.extentOffset),
            affinity: newValue.selection.affinity,
            isDirectional: newValue.selection.isDirectional,
          )
        : TextSelection.collapsed(offset: formatted.length);

    return TextEditingValue(text: formatted, selection: selection);
  }
}
