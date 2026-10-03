import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/capture/data/datasources/device_image_reader.dart';
import 'package:oktop_app/features/capture/data/datasources/document_scanner_data_source.dart';
import 'package:oktop_app/features/capture/data/datasources/image_compress_data_source.dart';
import 'package:oktop_app/features/capture/data/datasources/image_labeling_data_source.dart';
import 'package:oktop_app/features/capture/data/repositories/capture_repository_impl.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';
import 'package:oktop_app/features/capture/domain/usecases/check_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/prepare_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/scan_page_usecase.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';

void initCaptureDependencies() {
  // 1. Data Sources (all on the phone)
  getIt.registerLazySingleton<DocumentScannerDataSource>(
      () => DocumentScannerDataSource());
  getIt.registerLazySingleton<ImageLabelingDataSource>(
      () => ImageLabelingDataSource());
  getIt.registerLazySingleton<DeviceImageReader>(() => DeviceImageReader());
  getIt.registerLazySingleton<ImageCompressDataSource>(
      () => ImageCompressDataSource());

  // 2. Repository
  getIt.registerLazySingleton<CaptureRepository>(
    () => CaptureRepositoryImpl(
      scanner: getIt(),
      labeling: getIt(),
      reader: getIt(),
      compressor: getIt(),
    ),
  );

  // 3. Use Cases
  getIt.registerLazySingleton(() => ScanPageUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => CheckPageUseCase(repository: getIt()));
  getIt.registerLazySingleton(() => PreparePageUseCase(repository: getIt()));

  // 4. Cubit
  getIt.registerFactory<CaptureCubit>(
    () => CaptureCubit(
      scanPageUseCase: getIt(),
      checkPageUseCase: getIt(),
      preparePageUseCase: getIt(),
    ),
  );
}
