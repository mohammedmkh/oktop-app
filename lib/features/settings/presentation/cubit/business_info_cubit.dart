import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/settings/domain/entities/business_info.dart';
import 'package:oktop_app/features/settings/domain/usecases/get_business_info_usecase.dart';

/// The business and app details for the settings screen; `null` until read.
class BusinessInfoCubit extends Cubit<BusinessInfo?> {
  final GetBusinessInfoUseCase getBusinessInfoUseCase;

  BusinessInfoCubit({required this.getBusinessInfoUseCase}) : super(null);

  Future<void> load() async => emit(await getBusinessInfoUseCase());
}
