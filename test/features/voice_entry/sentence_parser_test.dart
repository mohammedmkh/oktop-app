import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/voice_entry/domain/logic/sentence_parser.dart';

void main() {
  const people = [
    SpokenPerson(id: 'c1', name: 'أبو أحمد الحويطي', isTrader: false),
    SpokenPerson(id: 'c2', name: 'سامي زقوت', isTrader: false),
    SpokenPerson(id: 'c3', name: 'سامي أبو علي', isTrader: false),
    SpokenPerson(id: 't1', name: 'شركة الجنيدي للألبان', isTrader: true),
  ];
  SpokenEntry one(String s) => SentenceParser.parse(s, people).single;

  test('a customer takes on credit; the amount is said in words', () {
    final e = one('أبو أحمد أخذ بمية');
    expect(e.kind, SpokenKind.customerDebt);
    expect(e.person?.id, 'c1');
    expect(e.hundredths, 10000);
  });

  test('a trader named with a customer\'s verb is found and the kind follows',
      () {
    final e = one('أخذ الجنيدي بمية');
    expect(e.person?.id, 't1');
    expect(e.kind, SpokenKind.traderPurchase);
  });

  test('words after the amount are the note, not part of the name', () {
    final e = one('سامي زقوت أخذ بمية مقابل بضاعة');
    expect(e.person?.id, 'c2');
    expect(e.note, 'مقابل بضاعة');
  });

  test('a name, an amount and the goods: the goods are the note, both of them',
      () {
    final e = one('سامي زقوت 40 شيكل شكولاتة وبسكوت');
    expect(e.person?.id, 'c2');
    expect(e.hundredths, 4000);
    expect(e.note, 'شكولاتة وبسكوت');
  });

  test('a debt said with no verb: «دين عليه»', () {
    final e = one('سامي زقوت دين عليه خمسه شيكل');
    expect(e.kind, SpokenKind.customerDebt);
    expect(e.person?.id, 'c2');
    expect(e.hundredths, 500);
    expect(e.currency, 'ILS');
  });

  test('a repayment, an expense, digits and a decimal', () {
    expect(one('سامي زقوت سدد خمسين').kind, SpokenKind.customerRepayment);
    final x = one('صرفت ٨.٥ ع غدا');
    expect((x.kind, x.hundredths, x.note), (SpokenKind.expense, 850, 'غدا'));
  });

  test('a purchase from a trader named with a glued «ل» and a joined number',
      () {
    final e = one('جبت من الجنيدي بثلاثمية وخمسين');
    expect((e.kind, e.person?.id, e.hundredths),
        (SpokenKind.traderPurchase, 't1', 35000));
    expect(one('دفعت للجنيدي مية').kind, SpokenKind.traderPayment);
  });

  test('two entries in one sentence; two people with one name are not guessed',
      () {
    final all =
        SentenceParser.parse('جبت من الجنيدي بثلاثمية وسامي سدد خمسين', people);
    expect(all.length, 2);
    expect(all.last.person, isNull);
    expect(all.last.candidates.map((p) => p.id), containsAll(['c2', 'c3']));
    expect(all.last.ready, isFalse);
  });

  test('thousands, and a sentence that says nothing', () {
    expect(one('قبضت ثلاث الاف').hundredths, 300000);
    expect(SentenceParser.parse('مرحبا كيف الحال', people), isEmpty);
  });

  test(
      'a personal notebook: «استلفت من» a customer is read as borrowing, the person\'s type changes nothing (Z240)',
      () {
    final e =
        SentenceParser.parse('استلفت من أبو أحمد مية', people, personal: true)
            .single;
    expect((e.kind, e.person?.id, e.hundredths),
        (SpokenKind.traderPurchase, 'c1', 10000));
  });
}
