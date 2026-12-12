import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/currencies/domain/entities/currency_settings.dart';
import 'package:oktop_app/features/currencies/domain/repositories/currencies_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class CurrenciesRepositoryImpl extends CurrenciesRepository {
  CurrenciesRepositoryImpl({
    required this.db,
    required this.state,
    required this.api,
    required this.networkInfo,
  });

  final AppDatabase db;
  final SyncStateStore state;
  final ApiConsumer api;
  final NetworkInfo networkInfo;

  @override
  Stream<CurrencySettings> watch() => db
      .customSelect('select 1', readsFrom: {db.syncState})
      .watch()
      .asyncMap((_) => read());

  @override
  Future<CurrencySettings> read() async {
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    final list = await state.readJson(SyncStateStore.currenciesKey);
    final available = <CurrencyChoice>[
      if (list is List)
        for (final c in list.cast<Map<String, dynamic>>())
          if (c['enabled'] != false)
            CurrencyChoice(
              code: c['code'] as String,
              symbol: c['symbol'] as String? ?? c['code'] as String,
              exponent: (c['exponent'] as num).toInt(),
              label: (c['label'] is Map
                      ? (c['label'] as Map)['ar'] as String?
                      : null) ??
                  c['code'] as String,
            ),
    ];
    final def = tenant is Map ? tenant['currency'] as String? ?? '' : '';
    // the operator decides the currencies (Z211, one switch with the till): every currency the server marks enabled is the
    // business's, its own first; the vendor no longer picks them
    // of those, the vendor may hide some from what the app offers (never its own currency)
    final settings = await state.readJson(SyncStateStore.settingsKey);
    final hidden = settings is Map && settings['hiddenCurrencies'] is List
        ? {for (final c in settings['hiddenCurrencies'] as List) '$c'}
        : const <String>{};
    return CurrencySettings(
      available: available,
      chosen: [
        if (def.isNotEmpty) def,
        for (final c in available)
          if (c.code != def && !hidden.contains(c.code)) c.code,
      ],
    );
  }

  @override
  Future<Map<String, int>> openingCash() async {
    final settings = await state.readJson(SyncStateStore.settingsKey);
    final raw = settings is Map ? settings['openingCash'] : null;
    return raw is Map
        ? {
            for (final e in raw.entries)
              e.key as String: (e.value as num).toInt()
          }
        : <String, int>{};
  }

  @override
  Future<Either<Failure, void>> save(List<String> chosen) async {
    if (chosen.isEmpty || chosen.length > maxBusinessCurrencies) {
      return Left(Failure(code: 'VALIDATION_FAILED'));
    }
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await api.put(EndPoints.ledgerCurrencies,
          data: {'default': chosen.first, 'currencies': chosen});
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
    // the server accepted it: the phone's copy follows without waiting for the next sync
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    if (tenant is Map) {
      await state.writeJson(
          SyncStateStore.tenantKey, {...tenant, 'currency': chosen.first});
    }
    final settings = await state.readJson(SyncStateStore.settingsKey);
    await state.writeJson(SyncStateStore.settingsKey, {
      if (settings is Map) ...settings,
      'currencies': chosen.skip(1).toList(),
    });
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> saveOpeningCash(
      Map<String, int> opening) async {
    final clean = {
      for (final e in opening.entries)
        if (e.value > 0) e.key: e.value,
    };
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await api.patch(EndPoints.settings, data: {'openingCash': clean});
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
    final settings = await state.readJson(SyncStateStore.settingsKey);
    await state.writeJson(SyncStateStore.settingsKey, {
      if (settings is Map) ...settings,
      'openingCash': clean,
    });
    return const Right(null);
  }
}
