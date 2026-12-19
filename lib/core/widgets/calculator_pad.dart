import 'package:flutter/material.dart';
import 'package:oktop_app/core/utils/app_colors.dart';

/// The amount keypad with a calculator: digits, a decimal point, delete, and + − × ÷. It only reports keys; the
/// screen keeps the text and works out the total (see `Calculator`).
class CalculatorPad extends StatelessWidget {
  const CalculatorPad({super.key, required this.onKey, this.enabled = true});

  /// A digit, `.`, `⌫` or one of `+ − × ÷`.
  final ValueChanged<String> onKey;
  final bool enabled;

  static const _rows = [
    ['7', '8', '9', '÷'],
    ['4', '5', '6', '×'],
    ['1', '2', '3', '−'],
    ['.', '0', '⌫', '+'],
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      // the keys keep the order of a calculator in any language
      textDirection: TextDirection.ltr,
      child: Column(
        children: [
          for (final row in _rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  for (final k in row)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: _Key(
                            label: k,
                            onTap: enabled ? () => onKey(k) : null,
                            operator: !RegExp(r'^[0-9.]$').hasMatch(k)),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key(
      {required this.label, required this.onTap, required this.operator});

  final String label;
  final VoidCallback? onTap;
  final bool operator;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: operator ? AppColors.paperField : AppColors.paperCard,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.paperLine)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: SizedBox(
          height: 50,
          child: Center(
            child: label == '⌫'
                ? const Icon(Icons.backspace_outlined,
                    color: AppColors.ink2, size: 22)
                : Text(label,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: operator ? AppColors.deep : AppColors.ink)),
          ),
        ),
      ),
    );
  }
}
