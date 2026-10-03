import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:oktop_app/features/capture/data/datasources/capture_device_exception.dart';

/// The phone's document scanner: finds the page's edges, crops and straightens it, and evens out the colours.
class DocumentScannerDataSource {
  /// One page from the camera (or the gallery). `null` when the user cancels.
  Future<String?> scanOnePage({required bool fromGallery}) async {
    try {
      final pictures = await CunningDocumentScanner.getPictures(
        noOfPages: 1,
        scannerSource:
            fromGallery ? ScannerSource.gallery : ScannerSource.camera,
      );
      if (pictures == null || pictures.isEmpty) return null;
      return pictures.first;
    } on CunningDocumentScannerException catch (e) {
      throw CaptureDeviceException(e.code ?? 'scanner_error', e.message);
    }
  }
}
