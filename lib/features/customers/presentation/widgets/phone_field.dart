import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:oktop_app/core/utils/dial_code.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';

/// A phone in two boxes (Z229): the country code, the business's by default and editable (970 → 972), and the number
/// as people write it, with or without its `0`. [onChanged] gets the number as the notebook keeps it (`cleanPhone`);
/// a whole number pasted (`+972 59…`) fills both boxes. A new [value] from outside (a picked contact) refills them.
class PhoneField extends StatefulWidget {
  const PhoneField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.enabled = true,
  });

  final String value;
  final ValueChanged<String> onChanged;
  final String label;
  final bool enabled;

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

/// Arabic-Indic digits typed become western ones as they are typed.
final _western = TextInputFormatter.withFunction((old, value) {
  final text = Money.toWesternDigits(value.text);
  return text == value.text ? value : value.copyWith(text: text);
});

class _PhoneFieldState extends State<PhoneField> {
  final _code = TextEditingController();
  final _number = TextEditingController();
  late String _kept;

  @override
  void initState() {
    super.initState();
    _fill(widget.value);
  }

  @override
  void didUpdateWidget(PhoneField old) {
    super.didUpdateWidget(old);
    if (widget.value != _kept) _fill(widget.value);
  }

  @override
  void dispose() {
    _code.dispose();
    _number.dispose();
    super.dispose();
  }

  void _fill(String kept) {
    _kept = kept;
    final parts = splitPhone(kept);
    _code.text = parts.number.isEmpty ? homeDialCode : parts.code;
    _number.text = parts.number;
  }

  void _changed() {
    final number = Money.toWesternDigits(_number.text);
    final kept = joinPhone(_code.text, number);
    // a whole number pasted in the number box: show it split
    final digits = number.replaceAll(RegExp(r'[^0-9]'), '');
    if (number.startsWith('+') ||
        digits.startsWith('00') ||
        digits.length > phoneLength) {
      _fill(kept);
    }
    _kept = kept;
    widget.onChanged(kept);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _number,
            enabled: widget.enabled,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            inputFormatters: [
              _western,
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s\-]')),
              LengthLimitingTextInputFormatter(16),
            ],
            decoration: InputDecoration(labelText: widget.label),
            onChanged: (_) => _changed(),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 84,
          // a code reads left to right: «+970», never «970+»
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _code,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              inputFormatters: [
                // an Arabic keyboard types ٩٧٢: taken as 972, not thrown away
                _western,
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3),
              ],
              decoration: const InputDecoration(prefixText: '+'),
              onChanged: (_) => _changed(),
            ),
          ),
        ),
      ],
    );
  }
}
