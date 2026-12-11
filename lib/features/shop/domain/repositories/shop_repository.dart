import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';

abstract class ShopRepository {
  /// The shop's day; needs the internet (`NETWORK_ERROR` without it).
  Future<Either<Failure, ShopDay>> today();

  /// Did the operator turn the extended notebook on (the last sync's word)?
  Future<bool> isExtended();

  /// The menu the vendor chose for the extended notebook; with the stock until he picks.
  Future<ShopLayout> layout();

  Future<void> setLayout(ShopLayout layout);
}
