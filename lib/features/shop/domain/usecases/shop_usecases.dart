import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/shop/domain/entities/shop_day.dart';
import 'package:oktop_app/features/shop/domain/repositories/shop_repository.dart';

class GetShopDayUseCase {
  GetShopDayUseCase({required this.repository});

  final ShopRepository repository;

  Future<Either<Failure, ShopDay>> call() => repository.today();
}

/// The menu to show: null for the simple notebook, else the vendor's choice.
class GetShopLayoutUseCase {
  GetShopLayoutUseCase({required this.repository});

  final ShopRepository repository;

  Future<ShopLayout?> call() async =>
      await repository.isExtended() ? await repository.layout() : null;
}

class SetShopLayoutUseCase {
  SetShopLayoutUseCase({required this.repository});

  final ShopRepository repository;

  Future<void> call(ShopLayout layout) => repository.setLayout(layout);
}
