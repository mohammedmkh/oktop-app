import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/connection/network_info.dart';
import 'package:oktop_app/core/errors/expentions.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/shop/data/datasources/shop_remote_data_source.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/domain/repositories/shop_repository.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class ShopRepositoryImpl implements ShopRepository {
  ShopRepositoryImpl(
      {required this.networkInfo, required this.remote, required this.state});

  final NetworkInfo networkInfo;
  final ShopRemoteDataSource remote;
  final SyncStateStore state;

  static const _layoutKey = 'shopLayout';

  @override
  Future<Either<Failure, ShopDay>> today() async {
    if (!await networkInfo.isConnected) {
      return Left(Failure(code: 'NETWORK_ERROR'));
    }
    try {
      return Right(await remote.today());
    } on ServerException catch (e) {
      return Left(e.errorModel.toFailure());
    } catch (e) {
      return Left(Failure(code: 'UNKNOWN', errMessage: e.toString()));
    }
  }

  @override
  Future<bool> isExtended() async {
    final e = await state.readJson(SyncStateStore.entitlementsKey);
    return e is Map &&
        e['features'] is Map &&
        (e['features'] as Map)['notebook_extended'] == true;
  }

  @override
  Future<ShopLayout> layout() async =>
      await state.read(_layoutKey) == ShopLayout.withoutStock.name
          ? ShopLayout.withoutStock
          : ShopLayout.withStock;

  @override
  Future<void> setLayout(ShopLayout layout) =>
      state.write(_layoutKey, layout.name);
}
