import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/database/api/api_config.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/services/device_id_provider.dart';
import 'package:oktop_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';

class AuthRepositoryImpl extends AuthRepository {
  AuthRepositoryImpl({
    required this.networkInfo,
    required this.remote,
    required this.tokens,
    required this.deviceId,
    required this.syncState,
    required this.sync,
  });

  final NetworkInfo networkInfo;
  final AuthRemoteDataSource remote;
  final TokenStore tokens;
  final DeviceIdProvider deviceId;
  final SyncStateStore syncState;
  final SyncRepository sync;

  @override
  Future<Either<Failure, void>> login(
      {required String email, required String password}) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      final data = await remote.login(
        email: email,
        password: password,
        device: {
          'id': await deviceId.get(),
          'name':
              '${Platform.isAndroid ? 'Android' : Platform.operatingSystem} phone',
          'platform': Platform.isAndroid
              ? 'android'
              : (Platform.isIOS ? 'ios' : 'other'),
          'appVersion': ApiConfig.appVersion,
        },
      );
      if (data['status'] != 'authenticated') {
        // a person with several businesses: not supported on the phone yet
        return Left(Failure(code: 'TENANT_SELECTION_REQUIRED'));
      }
      final t = data['tokens'] as Map;
      // the same business finds its notebook as it was left (Z228); a different one must not see the previous one's
      // data, but what never reached the server is never erased: that business has to sign in and send it first
      final stored = await syncState.readJson(SyncStateStore.tenantKey);
      final previous = stored is Map ? stored : null;
      final tenantId = (data['tenant'] as Map)['id'] as String;
      if (previous != null && previous['id'] != tenantId) {
        if (await sync.pendingCount() > 0) {
          try {
            await remote.logout(t['refreshToken'] as String);
          } catch (_) {}
          return Left(Failure(
              code: 'OTHER_BUSINESS_UNSENT',
              extensions: {'business': previous['name']?.toString() ?? ''}));
        }
        await syncState.wipeAll();
      }

      await tokens.save(
        accessToken: t['accessToken'] as String,
        refreshToken: t['refreshToken'] as String,
      );
      final must = (data['user'] as Map?)?['mustChangePassword'] == true;
      await syncState.write(
          SyncStateStore.mustChangePasswordKey, must ? '1' : '0');
      return const Right(null);
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> changePassword(
      {required String current, required String next}) async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      await remote.changePassword(current: current, next: next);
      await syncState.write(SyncStateStore.mustChangePasswordKey, '0');
      return const Right(null);
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<bool> mustChangePassword() async =>
      await syncState.read(SyncStateStore.mustChangePasswordKey) == '1';

  @override
  Future<Either<Failure, void>> logout({bool erase = false}) async {
    // a plain sign-out keeps the notebook, unsent facts included, for the next sign-in (Z228); erasing it would lose them
    if (erase && await sync.pendingCount() > 0) {
      return Left(Failure(code: 'UNSENT_DATA'));
    }
    // tell the server when we can; signing out must work offline too
    final refresh = await tokens.refreshToken;
    if (refresh != null) {
      try {
        await remote.logout(refresh);
      } catch (_) {}
    }
    await tokens.clear();
    if (erase) await syncState.wipeAll();
    return const Right(null);
  }

  @override
  Future<bool> hasSession() async => await tokens.refreshToken != null;
}
