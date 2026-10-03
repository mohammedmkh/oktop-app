import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/features/ledger_setup/domain/entities/ledger_setup_entities.dart';
import 'package:oktop_app/features/ledger_setup/domain/logic/ledger_templates.dart';

/// `POST /v1/ledger/setup`. Throws `ServerException` (see `DioConsumer`).
class LedgerSetupRemoteDataSource {
  LedgerSetupRemoteDataSource(this._api);

  final ApiConsumer _api;

  Future<void> setup(SetupDraft draft) => _api.post(
        EndPoints.ledgerSetup,
        data: toRequest(draft),
      );

  /// Every default column of the type is listed (so the hidden ones are explicit); a label is sent only when the
  /// vendor renamed it, so the server keeps its English one otherwise.
  static Map<String, dynamic> toRequest(SetupDraft draft) => {
        'type': draft.type.value,
        'showTime': draft.showTime,
        'columns': [
          for (final c in ledgerTemplates[draft.type]!)
            {
              'key': c.key,
              if (draft.renamed.containsKey(c.key))
                'label': {'ar': draft.renamed[c.key]},
              'hidden': draft.hidden.contains(c.key),
            },
        ],
        'extra': [
          for (final label in draft.extra)
            {
              'label': {'ar': label},
            },
        ],
      };
}
