import 'package:oktop_app/features/capture/domain/entities/capture_result.dart';

/// Reads the server's result JSON into [CaptureResult].
abstract class CaptureResultModel {
  static CaptureResult fromJson(Map<String, dynamic> json) {
    final page = json['page'] as Map<String, dynamic>;
    return CaptureResult(
      captureId: json['captureId'] as String,
      businessDate: json['businessDate'] as String,
      page: PageInfo(
        kind: PageKind.parse(page['kind'] as String),
        suggestedDate: page['suggestedDate'] as String?,
        writtenDates: [
          for (final w in (page['warnings'] as List? ?? const []))
            if ((w as Map)['code'] == 'written_date_mismatch')
              w['writtenDate'] as String,
        ],
      ),
      rows: [
        for (final r in (json['rows'] as List).cast<Map<String, dynamic>>())
          _row(r),
      ],
    );
  }

  static ResultRow _row(Map<String, dynamic> r) {
    final f = r['fields'] as Map<String, dynamic>;
    final name = f['name'] as Map<String, dynamic>;
    final amount = f['amount'] as Map<String, dynamic>;
    return ResultRow(
      rowIndex: (r['rowIndex'] as num).toInt(),
      state: ResultRowState.parse(r['state'] as String),
      matchedTransactionId: r['matchedTransactionId'] as String?,
      selected: r['selected'] == true,
      name: _reading<String>(name, (v) => v as String),
      contactId: name['contactId'] as String?,
      candidates: [
        for (final id in (name['candidates'] as List? ?? const [])) id as String
      ],
      phone: _reading<String>(
          f['phone'] as Map<String, dynamic>, (v) => v as String),
      amount: _reading<int>(amount, (v) => (v as num).toInt()),
      currency: amount['currency'] as String? ?? '',
      channel: _reading<String>(
          f['channel'] as Map<String, dynamic>, (v) => v as String),
      status: _reading<String>(
          f['status'] as Map<String, dynamic>, (v) => v as String),
      note: _reading<String>(
          f['note'] as Map<String, dynamic>, (v) => v as String),
      kind: f['kind'] is Map<String, dynamic>
          ? _reading<String>(
              f['kind'] as Map<String, dynamic>, (v) => v as String)
          : const FieldReading<String>(
              raw: null,
              confidence: 0,
              isUncertain: false,
              missing: true,
              value: 'payment'),
      rowConfidence: (r['rowConfidence'] as num?)?.toDouble() ?? 0,
      isUncertain: r['isUncertain'] == true,
    );
  }

  static FieldReading<T> _reading<T>(
      Map<String, dynamic> m, T Function(Object) value) {
    final v = m['value'];
    return FieldReading<T>(
      raw: m['raw'] as String?,
      confidence: (m['confidence'] as num?)?.toDouble() ?? 0,
      isUncertain: m['isUncertain'] == true,
      missing: m['missing'] == true,
      value: v == null ? null : value(v),
    );
  }
}
