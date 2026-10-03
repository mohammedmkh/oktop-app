/// Every number that decides whether a photographed page is accepted, in one place so it is easy to tune.
/// Chosen from trials on a Redmi Note 8 (task 1.1): ML Kit's base model names the page label `Paper`
/// (it has no "text" or "document" label), and it was 80-87% for real pages.
abstract class CaptureThresholds {
  /// `Paper` at or above this: a page, accepted without asking.
  static const double paperClear = 0.70;

  /// `Paper` below this: not a page. Between this and [paperClear] the phone is unsure and asks.
  static const double paperPossible = 0.40;

  /// A people or clothes label this sure means the picture is not a page.
  static const double vetoConfidence = 0.70;

  /// Labels (lower case) that mean the picture shows a person or clothes, not a notebook.
  static const Set<String> vetoLabels = {
    'selfie',
    'smile',
    'jeans',
    'jacket',
    'jersey',
    'shorts',
    'tie',
    'eyelash',
    'handbag',
  };

  /// The classifier is asked for labels down to this confidence.
  static const double labelFloor = 0.20;

  /// Variance of the Laplacian of the grayscale picture (at [analysisWidth] wide) below this: out of focus.
  static const double blurVariance = 40;

  /// Mean brightness (0 black, 255 white) below this: too dark.
  static const double darkBrightness = 60;

  /// Shorter side in pixels below this: too small to read handwriting.
  static const int minShortSide = 800;

  /// The picture is shrunk to this width before it is measured (speed, and noise does not count as detail).
  static const int analysisWidth = 480;

  /// The long side of the picture sent to the server, in pixels.
  static const int uploadLongSide = 1600;

  /// The server refuses an image above this (5 MB).
  static const int uploadMaxBytes = 5 * 1024 * 1024;

  /// JPEG quality tried first, then lower until the image fits [uploadMaxBytes].
  static const List<int> uploadQualities = [80, 65, 50, 35];
}
