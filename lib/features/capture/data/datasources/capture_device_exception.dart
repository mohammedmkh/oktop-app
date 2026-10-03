/// Something on the phone failed while scanning, checking or preparing a page (a permission, the scanner,
/// a file). [code] is stable so the screen can pick the message.
class CaptureDeviceException implements Exception {
  CaptureDeviceException(this.code, [this.detail]);

  final String code;
  final String? detail;

  @override
  String toString() =>
      'CaptureDeviceException($code${detail == null ? '' : ': $detail'})';
}
