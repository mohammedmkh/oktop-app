import 'package:flutter/services.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';

/// A phone field: western digits only, [phoneLength] at most; a pasted `+970…` becomes `0…`.
class PhoneInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = cleanPhone(Money.toWesternDigits(newValue.text))
        .replaceAll('+', '');
    if (text.length > phoneLength) text = text.substring(0, phoneLength);
    if (text == newValue.text) return newValue;
    return TextEditingValue(
        text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
