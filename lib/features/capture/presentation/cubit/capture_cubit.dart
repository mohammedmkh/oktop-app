import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/capture/domain/usecases/check_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/prepare_page_usecase.dart';
import 'package:oktop_app/features/capture/domain/usecases/scan_page_usecase.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';
import 'package:uuid/uuid.dart';

class CaptureCubit extends Cubit<CaptureState> {
  final ScanPageUseCase scanPageUseCase;
  final CheckPageUseCase checkPageUseCase;
  final PreparePageUseCase preparePageUseCase;
  final UploadPageUseCase uploadPageUseCase;
  final String Function() _newId;
  final DateTime Function() _clock;

  CaptureCubit({
    required this.scanPageUseCase,
    required this.checkPageUseCase,
    required this.preparePageUseCase,
    required this.uploadPageUseCase,
    String Function()? newId,
    DateTime Function()? clock,
  })  : _newId = newId ?? (() => const Uuid().v7()),
        _clock = clock ?? DateTime.now,
        super(CaptureInitial());

  /// The id of the page being sent. Made when the page is ready and kept through retries, so a retry after a break
  /// reaches the same page on the server instead of making a second one.
  String? _pageId;

  /// Scan a page, check it on the phone, and prepare it for upload. A page the phone doubts waits for the
  /// user's decision ([useAnyway] or another [capture]).
  Future<void> capture({bool fromGallery = false}) async {
    emit(CaptureScanningState());
    final scanned = await scanPageUseCase(fromGallery: fromGallery);
    if (scanned.isLeft()) {
      scanned.fold((f) => emit(CaptureFailureState(code: f.code)), (_) {});
      return;
    }
    final path = scanned.getOrElse(() => null);
    if (path == null) return emit(CaptureInitial()); // the user cancelled

    emit(CaptureCheckingState());
    final checked = await checkPageUseCase(path: path);
    await checked.fold(
      (failure) async => emit(CaptureFailureState(code: failure.pageCode)),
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
      (failure) => emit(CaptureFailureState(code: failure.pageCode)),
      (page) {
        _pageId = _newId();
        emit(CaptureReadyState(page: page));
      },
    );
  }

  /// Sends the ready page (or the one whose upload failed) for reading, as the page of [businessDate] (`YYYY-MM-DD`).
  Future<void> upload({required String businessDate}) async {
    final current = state;
    final PreparedPage page;
    if (current is CaptureReadyState) {
      page = current.page;
    } else if (current is CaptureUploadFailedState) {
      page = current.page;
    } else {
      return;
    }
    emit(CaptureUploadingState(page: page));
    final result = await uploadPageUseCase(
      id: _pageId!,
      path: page.path,
      businessDate: businessDate,
      takenAt: _clock(),
    );
    result.fold(
      (failure) =>
          emit(CaptureUploadFailedState(page: page, code: failure.pageCode)),
      (_) => emit(CaptureUploadedState()),
    );
  }

  void reset() => emit(CaptureInitial());
}
