// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'Oktop';

  @override
  String get capturePageButton => 'تصوير صفحة';

  @override
  String get captureTitle => 'تصوير صفحة الدفتر';

  @override
  String get captureScan => 'تصوير صفحة';

  @override
  String get captureFromGallery => 'من المعرض';

  @override
  String get captureRetake => 'أعد التصوير';

  @override
  String get captureUseAnyway => 'استخدمها على أي حال';

  @override
  String get captureDoubtTitle => 'هل هذه صفحة دفتر؟';

  @override
  String get captureScanning => 'جاري فتح الكاميرا...';

  @override
  String get captureChecking => 'نتأكد من الصورة...';

  @override
  String get capturePreparing => 'نجهّز الصفحة للرفع...';

  @override
  String get captureReady => 'الصفحة جاهزة للرفع';

  @override
  String get doubtNotAPage =>
      'لا نرى صفحة دفتر في هذه الصورة. وجّه الكاميرا نحو الصفحة.';

  @override
  String get doubtMaybeNotAPage => 'لسنا متأكدين أن هذه صفحة دفتر.';

  @override
  String get doubtBlurry => 'الصورة ضبابية. ثبّت الهاتف وأعد التصوير.';

  @override
  String get doubtDark => 'الإضاءة ضعيفة. صوّر في مكان أكثر إضاءة.';

  @override
  String get doubtTooSmall => 'الصورة صغيرة. قرّب الهاتف من الصفحة.';

  @override
  String get failurePermissionDenied =>
      'نحتاج إذن الكاميرا لتصوير الصفحة. فعّله من إعدادات الهاتف.';

  @override
  String get failureImageTooLarge => 'تعذّر تصغير الصورة. جرّب صفحة أخرى.';

  @override
  String get failureGeneric => 'تعذّر تصوير الصفحة. حاول مرة أخرى.';
}
