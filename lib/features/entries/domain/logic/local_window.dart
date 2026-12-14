/// The days the phone keeps: today and the [days] before it (`localWindowDays` from the server, 90 by default).
/// The ONE place that decides whether a request is answered from the phone or from the server: every screen that
/// reads entries asks this, none compares dates on its own.
class LocalWindow {
  LocalWindow({required this.days, required DateTime today})
      : firstDay = _iso(DateTime(today.year, today.month, today.day)
            .subtract(Duration(days: days)));

  /// Days that reach back to the first entry: a phone that holds everything asks the server for nothing older.
  static const everything = 36500;

  final int days;

  bool get hasEverything => days >= everything;

  /// The oldest day on the phone, `YYYY-MM-DD`.
  final String firstDay;

  /// Is a read that starts on [from] (`YYYY-MM-DD`) fully on the phone? A range that starts earlier is not: it is read
  /// from the server, and what comes back is shown, not stored.
  bool isWithin(String from) => from.compareTo(firstDay) >= 0;

  /// The last day that is NOT on the phone (the day before the window), for "older entries" reads.
  String get lastOlderDay {
    final first = DateTime.parse(firstDay);
    return _iso(first.subtract(const Duration(days: 1)));
  }

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
