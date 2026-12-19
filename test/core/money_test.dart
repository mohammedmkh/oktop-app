import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/utils/calculator.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/entries/presentation/views/quick_entry_view.dart';

void main() {
  group('format', () {
    test('uses the currency decimals (ILS and USD 2, JOD 3)', () {
      expect(Money.format(15050, exponent: 2), '150.50');
      expect(Money.format(12500, exponent: 3), '12.500');
      expect(Money.format(1500, exponent: 0), '1,500');
    });

    test('keeps a leading zero for small amounts', () {
      expect(Money.format(5, exponent: 2), '0.05');
      expect(Money.format(0, exponent: 2), '0.00');
      expect(Money.format(7, exponent: 3), '0.007');
    });

    test('separates thousands and shows a negative balance (a credit)', () {
      expect(Money.format(125000, exponent: 2), '1,250.00');
      expect(Money.format(123456789, exponent: 2), '1,234,567.89');
      expect(Money.format(-4000, exponent: 2), '-40.00');
    });

    test('can write Arabic digits and marks', () {
      expect(Money.format(15050, exponent: 2, arabicDigits: true), '١٥٠٫٥٠');
      expect(Money.format(125000, exponent: 2, arabicDigits: true), '١٬٢٥٠٫٠٠');
    });
  });

  group('parse', () {
    test(
        'reads what a vendor types, in any digits and with either decimal mark',
        () {
      expect(Money.parse('150', exponent: 2), 15000);
      expect(Money.parse('150.5', exponent: 2), 15050);
      expect(Money.parse('150,50', exponent: 2), 15050);
      expect(Money.parse('١٥٠٫٥٠', exponent: 2), 15050);
      expect(Money.parse('١٥٠', exponent: 2), 15000);
      expect(Money.parse('  75 ', exponent: 2), 7500);
    });

    test('tells a thousands separator from a decimal mark by the currency', () {
      expect(Money.parse('1,250.00', exponent: 2), 125000);
      expect(Money.parse('1.250', exponent: 2),
          125000); // ILS has 2 decimals: a thousands mark
      expect(
          Money.parse('1.250', exponent: 3), 1250); // JOD has 3: a decimal mark
      expect(Money.parse('12.500', exponent: 3), 12500);
      expect(Money.parse('1,234,567', exponent: 2), 123456700);
    });

    test('forms that are still amounts', () {
      expect(Money.parse('.5', exponent: 2), 50);
      expect(Money.parse('5.', exponent: 2), 500);
      expect(Money.parse('0.05', exponent: 2), 5);
      expect(Money.parse('-5', exponent: 2), -500);
    });

    test('refuses what is not an amount instead of guessing', () {
      for (final bad in [
        '',
        '   ',
        'abc',
        '12a',
        '--5',
        '-',
        '.',
        '1.2.3.x',
        '5%'
      ]) {
        expect(Money.parse(bad, exponent: 2), isNull, reason: '"$bad"');
      }
    });

    test(
        'refuses more decimals than the currency has when they cannot be thousands',
        () {
      expect(Money.parse('1.5555', exponent: 2), isNull);
    });

    test('refuses a sum too large to stay exact (the server uses 2^53 - 1)',
        () {
      expect(Money.parse('90071992547409.91', exponent: 2), 9007199254740991);
      expect(Money.parse('90071992547409.92', exponent: 2), isNull);
      expect(Money.parse('99999999999999999999', exponent: 2), isNull);
    });
  });

  test('format then parse gives back the same amount, for every currency size',
      () {
    for (final exponent in [0, 2, 3]) {
      for (final minor in [
        0,
        1,
        9,
        10,
        99,
        100,
        101,
        12345,
        15050,
        999999,
        125000000,
        -1,
        -15050
      ]) {
        final text = Money.format(minor, exponent: exponent);
        expect(Money.parse(text, exponent: exponent), minor,
            reason: '$minor as "$text" ($exponent)');
        final arabic =
            Money.format(minor, exponent: exponent, arabicDigits: true);
        expect(Money.parse(arabic, exponent: exponent), minor,
            reason: '$minor as "$arabic" ($exponent)');
      }
    }
  });

  test(
      'the keypad calculator adds money in minor units and refuses what is not a total',
      () {
    expect(Calculator.evaluate('12+8.5+25', exponent: 2), 4550);
    expect(Calculator.evaluate('3×4.5', exponent: 2), 1350);
    expect(Calculator.evaluate('100÷3', exponent: 2), 3333);
    expect(Calculator.evaluate('0.1+0.2', exponent: 2), 30);
    expect(Calculator.evaluate('12+', exponent: 2), isNull);
    expect(Calculator.evaluate('5÷0', exponent: 2), isNull);
    expect(Calculator.evaluate('5−9', exponent: 2), isNull);
  });

  test(
      'the amount screen keeps each currency\'s balance apart (a dollar entry never lands on the shekel balance)',
      () {
    final b = QuickEntryView.parseBalances('ILS:6000,USD:1000');
    expect(b, {'ILS': 6000, 'USD': 1000});
    expect(QuickEntryView.parseBalances(null), isEmpty);
  });
}
