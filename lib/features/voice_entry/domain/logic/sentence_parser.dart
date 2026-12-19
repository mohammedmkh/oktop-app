import 'package:oktop_app/core/utils/arabic_search.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/voice_entry/domain/logic/spoken_numbers.dart';

/// What a sentence says to record.
enum SpokenKind {
  /// A customer took on credit.
  customerDebt,

  /// A customer paid.
  customerRepayment,

  /// Goods bought from a trader on credit.
  traderPurchase,

  /// Money paid to a trader.
  traderPayment,
  expense,
  income,
}

/// A person of the debts book the sentence may name.
class SpokenPerson {
  const SpokenPerson(
      {required this.id, required this.name, required this.isTrader});

  final String id;
  final String name;
  final bool isTrader;
}

/// One entry read from a sentence. [person] is set when exactly one person fits; [candidates] when several do, and the
/// vendor picks. Nothing is recorded from this: the vendor confirms first.
class SpokenEntry {
  const SpokenEntry({
    required this.kind,
    required this.hundredths,
    this.currency,
    this.person,
    this.candidates = const [],
    this.nameWords = '',
    this.note = '',
  });

  /// `null` when the words did not say what to record.
  final SpokenKind? kind;

  /// The amount in hundredths of the unit (8.5 → 850); `null` when no amount was heard.
  final int? hundredths;

  /// ISO code when a currency was said («دولار»), else the business currency is used.
  final String? currency;
  final SpokenPerson? person;
  final List<SpokenPerson> candidates;

  /// The name as heard, shown when no one matches.
  final String nameWords;
  final String note;

  bool get needsPerson =>
      kind != SpokenKind.expense &&
      kind != SpokenKind.income &&
      kind != null &&
      person == null;

  bool get ready => kind != null && hundredths != null && !needsPerson;
}

/// Reads a typed or spoken Arabic sentence into entries, on the phone with no connection: the verb says what happened, the
/// number says how much, and the rest is matched with the people of the debts book. Anything it cannot read it leaves
/// empty and the vendor fills in; it never guesses a person.
abstract class SentenceParser {
  static const _currencies = {
    'شيكل': 'ILS',
    'شيقل': 'ILS',
    'شاقل': 'ILS',
    'شيكلات': 'ILS',
    '₪': 'ILS',
    'دولار': 'USD',
    'دولارات': 'USD',
    r'$': 'USD',
    'دينار': 'JOD',
    'دنانير': 'JOD',
  };

  // verbs, the way `foldArabic` writes them
  static const _customerDebt = {'اخذ', 'اخد', 'سلفت', 'سلفته', 'اقرضت'};
  static const _customerPaid = {'سدد', 'رجع', 'دفع', 'ادي', 'جاب'};
  static const _bought = {
    'جبت',
    'اشتريت',
    'شريت',
    'استلمت',
    'استلفت',
    'استدنت',
    'اقترضت'
  };
  static const _paidOut = {'دفعت', 'سددت', 'رجعت', 'اعطيت'};
  static const _spent = {'صرفت', 'مصروف', 'خسرت'};
  static const _earned = {'قبضت', 'بعت', 'دخل'};
  static const _tooTook = {'اخذت'};
  static const _debtMarks = {'عليه', 'عليها', 'دين'};

  static const _skip = {
    'مني',
    'لي',
    'من',
    'ل',
    'على',
    'ع',
    'عن',
    'في',
    'ب',
    'بدين',
    'بالدين',
    'اللي',
    'عليه',
    'عليها',
    'دين',
    'له',
    'مبلغ',
    'بمبلغ',
    'حساب',
    'الحساب',
    'و',
    'ثم',
    'بعدين',
  };

  static final _punctuation = RegExp('[،؛؟!:؟"«»()]');

  /// The entries a sentence holds, in the order said (empty when it holds none).
  ///
  /// [personal] (Z240): every person can be either side, so the verb alone says the direction and the type of the person
  /// changes nothing here.
  static List<SpokenEntry> parse(String text, List<SpokenPerson> people,
      {bool personal = false}) {
    final clauses = _clauses(text);
    // the words are read folded; a note is shown the way it was said
    final said = <String, String>{};
    for (final w in text.replaceAll(_punctuation, ' ').split(' ')) {
      if (w.isNotEmpty) said.putIfAbsent(foldArabic(w), () => w);
    }
    return [
      for (final c in clauses)
        if (_entry(c, people, said, personal) case final e?) e
    ];
  }

  static List<List<String>> _clauses(String text) {
    final words = foldArabic(text.replaceAll(_punctuation, ' '))
        .split(' ')
        .where((w) => w.isNotEmpty)
        .toList();
    final out = <List<String>>[];
    var cur = <String>[];
    bool hasNumber() => cur.any(SpokenNumbers.isNumber);
    for (final w in words) {
      final glued = w.length > 2 && w.startsWith('و');
      final breaks = w == 'ثم' ||
          w == 'بعدين' ||
          // «و» opens a new entry only after an amount, and not when it only joins the number («مية وخمسين»)
          (hasNumber() &&
              (w == 'و' ||
                  (glued &&
                      !SpokenNumbers.isNumber(w) &&
                      !SpokenNumbers.isNumber(w.substring(1)))));
      if (breaks && cur.isNotEmpty) {
        out.add(cur);
        cur = <String>[];
        if (glued) {
          cur.add(w.substring(1));
        }
        continue;
      }
      cur.add(w);
    }
    if (cur.isNotEmpty) out.add(cur);
    // a piece with no amount and no verb is not another entry («شكولاتة وبسكوت»): it goes back to the one before it
    final merged = <List<String>>[];
    for (final c in out) {
      final empty = !c.any(SpokenNumbers.isNumber) && !c.any(_isVerb);
      if (empty && merged.isNotEmpty) {
        merged.last.addAll(['و${c.first}', ...c.skip(1)]);
      } else {
        merged.add(c);
      }
    }
    return merged;
  }

  static SpokenEntry? _entry(List<String> words, List<SpokenPerson> people,
      Map<String, String> said, bool personal) {
    String? currency;
    final rest = <String>[];
    for (var w in words) {
      // a currency sign glued to the amount («30₪»)
      for (final sign in ['₪', r'$']) {
        if (w.length > 1 && w.endsWith(sign)) {
          currency = _currencies[sign];
          w = w.substring(0, w.length - 1);
        }
      }
      if (_currencies.containsKey(w)) {
        currency = _currencies[w];
      } else {
        rest.add(w);
      }
    }
    // the first run of number words is the amount
    var from = -1;
    var to = -1;
    for (var i = 0; i < rest.length; i++) {
      if (SpokenNumbers.isNumber(rest[i])) {
        if (from < 0) from = i;
        to = i;
      } else if (from >= 0 && rest[i] != 'و') {
        break;
      }
    }
    final amount = from < 0
        ? null
        : SpokenNumbers.parse([
            for (var i = from; i <= to; i++)
              if (rest[i] != 'و') rest[i]
          ]);

    final others = <String>[];
    // what is said after the amount is the reason («مقابل بضاعة»), not the name
    final after = <String>[];
    String? verb;
    // «محمود زقوت دين عليه خمسة»: no verb, the debt is said by «عليه» or «دين»
    final saysDebt = rest.any(_debtMarks.contains);
    for (var i = 0; i < rest.length; i++) {
      if (from >= 0 && i >= from && i <= to) continue;
      final w = rest[i];
      if (verb == null && _isVerb(w)) {
        verb = w;
      } else if (!_skip.contains(w) && w != 'و') {
        (from >= 0 && i > to ? after : others).add(w);
      }
    }
    // the amount said first («خمسين سامي»): the words after it are the name
    if (others.isEmpty && after.isNotEmpty) {
      others.addAll(after);
      after.clear();
    }
    if (verb == null && amount == null) return null;

    var kind = _kindOf(verb) ??
        (saysDebt && amount != null ? SpokenKind.customerDebt : null);
    // who: the words left over, matched against the book
    final pool = personal
        ? people
        : switch (kind) {
            SpokenKind.customerDebt || SpokenKind.customerRepayment => [
                for (final p in people)
                  if (!p.isTrader) p
              ],
            SpokenKind.traderPurchase || SpokenKind.traderPayment => [
                for (final p in people)
                  if (p.isTrader) p
              ],
            _ => people,
          };
    final phrase = others.join(' ');
    var found = phrase.isEmpty ? <SpokenPerson>[] : _match(pool, phrase);
    // «للجنيدي» / «لسامي»: the glued «ل» of the verb's object
    if (found.isEmpty &&
        others.isNotEmpty &&
        others.first.length > 3 &&
        others.first.startsWith('ل')) {
      final first = others.first.startsWith('لل')
          ? 'ال${others.first.substring(2)}'
          : others.first.substring(1);
      found = _match(pool, [first, ...others.skip(1)].join(' '));
    }
    // not among the people of that kind: he may be in the other list («أخذ» said of a trader), so look in the whole book
    if (found.isEmpty && phrase.isNotEmpty && pool.length != people.length) {
      found = _match(people, phrase);
    }
    SpokenPerson? person;
    var candidates = const <SpokenPerson>[];
    if (found.length == 1) {
      person = found.first;
    } else if (found.length > 1) {
      candidates = found.take(5).toList();
    }
    // a verb that fits a customer's or a trader's payment is told by who is named
    if (person != null && !personal) {
      if (kind == SpokenKind.expense && _paidOut.contains(verb)) {
        kind = person.isTrader
            ? SpokenKind.traderPayment
            : SpokenKind.customerRepayment;
      } else if (kind == SpokenKind.traderPayment && !person.isTrader) {
        kind = SpokenKind.customerRepayment;
      } else if (kind == SpokenKind.customerRepayment && person.isTrader) {
        kind = SpokenKind.traderPayment;
      } else if (kind == SpokenKind.customerDebt && person.isTrader) {
        kind = SpokenKind.traderPurchase;
      } else if (kind == SpokenKind.traderPurchase && !person.isTrader) {
        kind = SpokenKind.customerDebt;
      }
    }
    final isExpenseLike =
        kind == SpokenKind.expense || kind == SpokenKind.income;
    final reason = isExpenseLike ? [...others, ...after] : after;
    return SpokenEntry(
      kind: kind,
      hundredths: amount,
      currency: currency,
      person: person,
      candidates: candidates,
      nameWords: phrase,
      note: reason.map((w) => said[w] ?? w).join(' '),
    );
  }

  static bool _isVerb(String w) =>
      _customerDebt.contains(w) ||
      _customerPaid.contains(w) ||
      _bought.contains(w) ||
      _paidOut.contains(w) ||
      _spent.contains(w) ||
      _earned.contains(w) ||
      _tooTook.contains(w);

  static SpokenKind? _kindOf(String? verb) {
    if (verb == null) return null;
    if (_customerDebt.contains(verb)) return SpokenKind.customerDebt;
    if (_customerPaid.contains(verb)) return SpokenKind.customerRepayment;
    if (_bought.contains(verb) || _tooTook.contains(verb)) {
      return SpokenKind.traderPurchase;
    }
    if (_paidOut.contains(verb)) return SpokenKind.traderPayment;
    if (_spent.contains(verb)) return SpokenKind.expense;
    if (_earned.contains(verb)) return SpokenKind.income;
    return null;
  }

  /// The people whose name holds every word said; the one whose whole name was said wins alone.
  static List<SpokenPerson> _match(List<SpokenPerson> pool, String phrase) {
    final said = foldArabic(phrase);
    final whole = [
      for (final p in pool)
        if (foldArabic(p.name) == said) p
    ];
    if (whole.length == 1) return whole;
    final known = [for (final p in pool) KnownContact(id: p.id, name: p.name)];
    final ids = {
      for (final k in ContactMatcher.similar(known, phrase, limit: 8)) k.id
    };
    final close = [
      for (final p in pool)
        if (ids.contains(p.id)) p
    ];
    final holding = [
      for (final p in close)
        if (matchesSearch(phrase, name: p.name)) p
    ];
    return holding.isNotEmpty ? holding : close;
  }
}
