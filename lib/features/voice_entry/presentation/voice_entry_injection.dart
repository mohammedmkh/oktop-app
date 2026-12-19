import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/voice_entry/presentation/cubit/sentence_cubit.dart';

void initVoiceEntryDependencies() {
  getIt.registerFactory(() => SentenceCubit(
        watchCustomersUseCase: getIt(),
        getEntryFormContextUseCase: getIt(),
        addEntryUseCase: getIt(),
        addCustomerUseCase: getIt(),
        getNoteHistoryUseCase: getIt(),
        watchPersonalUseCase: getIt(),
      ));
}
