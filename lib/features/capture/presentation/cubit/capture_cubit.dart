import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/capture/domain/usecases/check_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/prepare_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/scan_page_usecase.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';

class CaptureCubit extends Cubit<CaptureState> {
  final ScanPageUseCase scanPageUseCase;
  final CheckPageUseCase checkPageUseCase;
  final PreparePageUseCase preparePageUseCase;

  CaptureCubit({
    required this.scanPageUseCase,
    required this.checkPageUseCase,
    required this.preparePageUseCase,
  }) : super(CaptureInitial());

  /// Scan a page, check it on the phone, and prepare it for upload. A page the phone doubts waits for the
  /// user's decision ([useAnyway] or another [capture]).
  Future<void> capture({bool fromGallery = false}) async {
    emit(CaptureScanningState());
    final scanned = await scanPageUseCase(fromGallery: fromGallery);
    if (scanned.isLeft()) {
      scanned.fold(
          (f) => emit(CaptureFailureState(errMessage: f.errMessage)), (_) {});
      return;
    }
    final path = scanned.getOrElse(() => null);
    if (path == null) return emit(CaptureInitial()); // the user cancelled

    emit(CaptureCheckingState());
    final checked = await checkPageUseCase(path: path);
    await checked.fold(
      (failure) async =>
          emit(CaptureFailureState(errMessage: failure.errMessage)),
      (check) async {
        if (check.isClear) return _prepare(path);
        emit(CaptureNeedsDecisionState(path: path, check: check));
      },
    );
  }

  /// The user accepts the page the phone doubted.
  Future<void> useAnyway() async {
    final current = state;
    if (current is CaptureNeedsDecisionState) await _prepare(current.path);
  }

  Future<void> _prepare(String path) async {
    emit(CapturePreparingState());
    final prepared = await preparePageUseCase(path: path);
    prepared.fold(
      (failure) => emit(CaptureFailureState(errMessage: failure.errMessage)),
      (page) => emit(CaptureReadyState(page: page)),
    );
  }

  void reset() => emit(CaptureInitial());
}
