import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_config.dart';
import 'package:oktop_app/core/database/api/api_consumer.dart';
import 'package:oktop_app/core/database/api/end_points.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class SettingsRepositoryImpl extends SettingsRepository {
  SettingsRepositoryImpl({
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
  Future<BusinessInfo> businessInfo() async {
    final tenant = await state.readJson(SyncStateStore.tenantKey);
    final settings = await state.readJson(SyncStateStore.settingsKey);
    final ledger = await (db.select(db.ledgers)..limit(1)).getSingleOrNull();
    final support = await state.readJson(SyncStateStore.supportKey);
    final currencies = await state.readJson(SyncStateStore.currenciesKey);
    final code = tenant is Map ? tenant['currency'] as String? : null;
    var exponent = 2;
    final working = <String>[if (code != null && code.isNotEmpty) code];
    if (currencies is List) {
      for (final c in currencies) {
        if (c is! Map) continue;
        if (c['code'] == code && c['exponent'] is num) {
          exponent = (c['exponent'] as num).toInt();
        }
        if (c['enabled'] != false &&
            c['code'] is String &&
            !working.contains(c['code'])) {
          working.add(c['code'] as String);
        }
      }
    }
    final tenantName = tenant is Map ? tenant['name'] as String? : null;
    // the name arrives as text, or as one text per language (`{ar: ..., en: ...}`): Arabic first, then any other
    final rawName = settings is Map ? settings['businessName'] : null;
    final businessName = rawName is String
        ? rawName
        : rawName is Map
            ? (rawName['ar'] ??
                rawName.values.firstWhere((v) => v is String && v.isNotEmpty,
                    orElse: () => null)) as String?
            : null;
    return BusinessInfo(
      name: (businessName != null && businessName.isNotEmpty)
          ? businessName
          : (tenantName ?? ''),
      ledgerType: ledger?.type,
      currency: tenant is Map ? tenant['currency'] as String? ?? '' : '',
      localWindowDays: await state.localWindowDays,
      appVersion: ApiConfig.appVersion,
      supportWhatsapp:
          support is Map ? support['whatsapp']?.toString() ?? '' : '',
      currencyExponent: exponent,
      currencies: working,
      hiddenCurrencies: [
        if (settings is Map && settings['hiddenCurrencies'] is List)
          for (final c in settings['hiddenCurrencies'] as List) '$c'
      ],
      monthlyDebtLimit: settings is Map && settings['monthlyDebtLimit'] is num
          ? (settings['monthlyDebtLimit'] as num).toInt()
          : 0,
    );
  }

  @override
  Future<Either<Failure, void>> saveMonthlyDebtLimit(int minor) async {
    if (minor < 0) return Left(Failure(code: 'VALIDATION_FAILED'));
    return _save('monthlyDebtLimit', minor);
  }

  @override
  Future<Either<Failure, void>> saveHiddenCurrencies(List<String> hidden) =>
      _save('hiddenCurrencies', hidden);

  /// One setting of the business: saved on the server, then on the phone's copy.
  Future<Either<Failure, void>> _save(String key, Object value) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await api.patch(EndPoints.settings, data: {key: value});
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
    // the server accepted it: the phone's copy follows without waiting for the next sync
    final settings = await state.readJson(SyncStateStore.settingsKey);
    await state.writeJson(SyncStateStore.settingsKey, {
      if (settings is Map) ...settings,
      key: value,
    });
    return const Right(null);
  }
}
