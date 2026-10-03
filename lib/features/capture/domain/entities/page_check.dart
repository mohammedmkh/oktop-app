/// Why a photographed page might not be worth sending for reading. Everything here is decided on the
/// phone, without the network.
enum PageDoubt {
  /// The picture does not look like a page at all (a person, clothes, a landscape, a screen...).
  notAPage,

  /// It might be a page, but the phone is not sure.
  maybeNotAPage,

  /// Out of focus.
  blurry,

  /// Too dark to read.
  dark,

  /// Too few pixels to read handwriting.
  tooSmall,
}

/// The result of checking a scanned page: no doubts means it can go on to be sent.
class PageCheck {
  const PageCheck(this.doubts);

  final List<PageDoubt> doubts;

  bool get isClear => doubts.isEmpty;

  /// The doubts that say the content is wrong, as opposed to the photo being poor.
  bool get doubtsContent =>
      doubts.contains(PageDoubt.notAPage) ||
      doubts.contains(PageDoubt.maybeNotAPage);
}

/// A page ready to be uploaded: compressed, within the size the server accepts.
class PreparedPage {
  const PreparedPage({
    required this.path,
    required this.sizeBytes,
    required this.width,
    required this.height,
  });

  final String path;
  final int sizeBytes;
  final int width;
  final int height;
}
