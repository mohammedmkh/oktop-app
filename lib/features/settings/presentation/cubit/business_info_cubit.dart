import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/usecases/get_business_info_usecase.dart';

/// The business and app details for the settings screen; `null` until read.
class BusinessInfoCubit extends Cubit<BusinessInfo?> {
  final GetBusinessInfoUseCase getBusinessInfoUseCase;

  final SaveMonthlyDebtLimitUseCase saveMonthlyDebtLimitUseCase;

  BusinessInfoCubit({
    required this.getBusinessInfoUseCase,
    required this.saveMonthlyDebtLimitUseCase,
  }) : super(null);

  Future<void> load() async => emit(await getBusinessInfoUseCase());

  /// Saves the monthly debt limit (minor units, 0 = none); the failure, or `null` when it was saved.
  Future<Failure?> saveMonthlyDebtLimit(int minor) async {
    final result = await saveMonthlyDebtLimitUseCase(minor);
    return result.fold((f) => f, (_) {
      load();
      return null;
    });
  }
}
