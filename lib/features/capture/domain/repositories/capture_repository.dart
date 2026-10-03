import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';

abstract class CaptureRepository {
  /// One page from the camera (or the gallery) already cropped and straightened. `null` = the user cancelled.
  Future<Either<Failure, String?>> scanPage({required bool fromGallery});

  /// Does the scanned page look like a notebook page and a usable photo? Decided on the phone.
  Future<Either<Failure, PageCheck>> checkPage(String path);

  /// The page as the server takes it: JPEG, long side about 1600 px, at most 5 MB.
  Future<Either<Failure, PreparedPage>> preparePage(String path);
}
