import 'package:oktop_app/features/capture/domain/entities/page_check.dart';

/// TEMPORARY: the Arabic texts of the capture screen, in one place. Task 2.3 moves them to the translation
/// files (`app_ar.arb`); nothing else in the feature holds a user-facing text.
abstract class CaptureMessages {
  static const String title = 'تصوير صفحة الدفتر';
  static const String scan = 'تصوير صفحة';
  static const String fromGallery = 'من المعرض';
  static const String retake = 'أعد التصوير';
  static const String useAnyway = 'استخدمها على أي حال';
  static const String doubtTitle = 'هل هذه صفحة دفتر؟';
  static const String scanning = 'جاري فتح الكاميرا...';
  static const String checking = 'نتأكد من الصورة...';
  static const String preparing = 'نجهّز الصفحة للرفع...';
  static const String ready = 'الصفحة جاهزة للرفع';

  static String doubt(PageDoubt d) => switch (d) {
        PageDoubt.notAPage =>
          'لا نرى صفحة دفتر في هذه الصورة. وجّه الكاميرا نحو الصفحة.',
        PageDoubt.maybeNotAPage => 'لسنا متأكدين أن هذه صفحة دفتر.',
        PageDoubt.blurry => 'الصورة ضبابية. ثبّت الهاتف وأعد التصوير.',
        PageDoubt.dark => 'الإضاءة ضعيفة. صوّر في مكان أكثر إضاءة.',
        PageDoubt.tooSmall => 'الصورة صغيرة. قرّب الهاتف من الصفحة.',
      };

  /// The message for a failure code from the device (see `CaptureDeviceException`).
  static String failure(String code) => switch (code) {
        'permission_denied' =>
          'نحتاج إذن الكاميرا لتصوير الصفحة. فعّله من إعدادات الهاتف.',
        'image_too_large' => 'تعذّر تصغير الصورة. جرّب صفحة أخرى.',
        _ => 'تعذّر تصوير الصفحة. حاول مرة أخرى.',
      };
}
