import 'package:dartz/dartz.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_device_exception.dart';
import 'package:oktop_app/features/capture/data/datasources/device_image_reader.dart';
import 'package:oktop_app/features/capture/data/datasources/document_scanner_data_source.dart';
import 'package:oktop_app/features/capture/data/datasources/image_compress_data_source.dart';
import 'package:oktop_app/features/capture/data/datasources/image_labeling_data_source.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/page_content_gate.dart';
import 'package:oktop_app/features/capture/domain/logic/page_quality.dart';
import 'package:oktop_app/features/capture/domain/repositories/capture_repository.dart';

class CaptureRepositoryImpl extends CaptureRepository {
  CaptureRepositoryImpl({
    required this.scanner,
    required this.labeling,
    required this.reader,
    required this.compressor,
  });

  final DocumentScannerDataSource scanner;
  final ImageLabelingDataSource labeling;
  final DeviceImageReader reader;
  final ImageCompressDataSource compressor;

  // None of this touches the network, so there is no connectivity check; every failure is a device failure.
  @override
  Future<Either<Failure, String?>> scanPage({required bool fromGallery}) async {
    try {
      return Right(await scanner.scanOnePage(fromGallery: fromGallery));
    } on CaptureDeviceException catch (e) {
      return Left(Failure(code: e.code));
    } catch (e) {
      return Left(Failure(code: 'unknown', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PageCheck>> checkPage(String path) async {
    try {
      final image = await reader.read(path);
      final labels = await labeling.label(path);
      final content = judgeContent(labels);
      final doubts = <PageDoubt>[
        if (content != null) content,
        ...PageQuality.measure(image.gray)
            .doubts(width: image.width, height: image.height),
      ];
      return Right(PageCheck(doubts));
    } catch (e) {
      return Left(Failure(code: 'unknown', errMessage: e.toString()));
    }
  }

  @override
  Future<Either<Failure, PreparedPage>> preparePage(String path) async {
    try {
      final image = await reader.read(path);
      return Right(await compressor.prepare(path,
          width: image.width, height: image.height));
    } on CaptureDeviceException catch (e) {
      return Left(Failure(code: e.code));
    } catch (e) {
      return Left(Failure(code: 'unknown', errMessage: e.toString()));
    }
  }
}
