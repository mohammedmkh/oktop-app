import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/features/capture/domain/usecases/capture_pages_usecases.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_state.dart';
import 'package:uuid/uuid.dart';

/// Taking one page: the photo, its day, sending it.
class CaptureCubit extends Cubit<CaptureState> {
  CaptureCubit({
    required this.pickPhotoUseCase,
    required this.sendPageUseCase,
    String Function()? newId,
    DateTime Function()? clock,
  })  : _newId = newId ?? (() => const Uuid().v7()),
        _clock = clock ?? DateTime.now,
        super(CaptureState(date: (clock ?? DateTime.now)()));

  final PickPhotoUseCase pickPhotoUseCase;
  final SendPageUseCase sendPageUseCase;
  final String Function() _newId;
  final DateTime Function() _clock;

  /// Kept through retries, so sending again reaches the same page on the server.
  String? _pageId;

  Future<void> pick({required bool fromGallery}) async {
    if (state.busy) return;
    final result = await pickPhotoUseCase(fromGallery: fromGallery);
    result.fold(
      (failure) => emit(state.copyWith(failureCode: failure.code)),
      (path) {
        if (path == null) return; // cancelled
        _pageId = _newId();
        emit(state.copyWith(path: path));
      },
    );
  }

  void setDate(DateTime date) => emit(state.copyWith(date: date));

  Future<void> send() async {
    final path = state.path;
    if (path == null || state.busy) return;
    emit(state.copyWith(busy: true));
    final d = state.date;
    final result = await sendPageUseCase(
      id: _pageId!,
      path: path,
      businessDate:
          '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
      takenAt: _clock(),
    );
    result.fold(
      (failure) =>
          emit(state.copyWith(busy: false, failureCode: failure.pageCode)),
      (sent) => emit(state.copyWith(busy: false, sent: sent)),
    );
  }
}
