import 'dart:convert';

import 'package:drift/drift.dart';

/// A JSON object kept in a text column (the server's `fields`, `label`, `balances`...).
class JsonMapConverter extends TypeConverter<Map<String, dynamic>, String> {
  const JsonMapConverter();

  @override
  Map<String, dynamic> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as Map).cast<String, dynamic>();

  @override
  String toSql(Map<String, dynamic> value) => jsonEncode(value);
}

/// A JSON list of texts in a text column (a channel's `aliases`).
class JsonStringListConverter extends TypeConverter<List<String>, String> {
  const JsonStringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

/// `{ "ILS": 30000 }`: a customer's balance per currency, in minor units.
class BalancesConverter extends TypeConverter<Map<String, int>, String> {
  const BalancesConverter();

  @override
  Map<String, int> fromSql(String fromDb) => (jsonDecode(fromDb) as Map)
      .map((k, v) => MapEntry(k as String, (v as num).toInt()));

  @override
  String toSql(Map<String, int> value) => jsonEncode(value);
}
