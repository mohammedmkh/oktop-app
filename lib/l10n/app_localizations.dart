import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'Oktop'**
  String get appName;

  /// No description provided for @capturePageButton.
  ///
  /// In ar, this message translates to:
  /// **'تصوير صفحة'**
  String get capturePageButton;

  /// No description provided for @captureTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصوير صفحة الدفتر'**
  String get captureTitle;

  /// No description provided for @captureScan.
  ///
  /// In ar, this message translates to:
  /// **'تصوير صفحة'**
  String get captureScan;

  /// No description provided for @captureFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'من المعرض'**
  String get captureFromGallery;

  /// No description provided for @captureRetake.
  ///
  /// In ar, this message translates to:
  /// **'أعد التصوير'**
  String get captureRetake;

  /// No description provided for @captureUseAnyway.
  ///
  /// In ar, this message translates to:
  /// **'استخدمها على أي حال'**
  String get captureUseAnyway;

  /// No description provided for @captureDoubtTitle.
  ///
  /// In ar, this message translates to:
  /// **'هل هذه صفحة دفتر؟'**
  String get captureDoubtTitle;

  /// No description provided for @captureScanning.
  ///
  /// In ar, this message translates to:
  /// **'جاري فتح الكاميرا...'**
  String get captureScanning;

  /// No description provided for @captureChecking.
  ///
  /// In ar, this message translates to:
  /// **'نتأكد من الصورة...'**
  String get captureChecking;

  /// No description provided for @capturePreparing.
  ///
  /// In ar, this message translates to:
  /// **'نجهّز الصفحة للرفع...'**
  String get capturePreparing;

  /// No description provided for @captureReady.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة جاهزة للرفع'**
  String get captureReady;

  /// No description provided for @doubtNotAPage.
  ///
  /// In ar, this message translates to:
  /// **'لا نرى صفحة دفتر في هذه الصورة. وجّه الكاميرا نحو الصفحة.'**
  String get doubtNotAPage;

  /// No description provided for @doubtMaybeNotAPage.
  ///
  /// In ar, this message translates to:
  /// **'لسنا متأكدين أن هذه صفحة دفتر.'**
  String get doubtMaybeNotAPage;

  /// No description provided for @doubtBlurry.
  ///
  /// In ar, this message translates to:
  /// **'الصورة ضبابية. ثبّت الهاتف وأعد التصوير.'**
  String get doubtBlurry;

  /// No description provided for @doubtDark.
  ///
  /// In ar, this message translates to:
  /// **'الإضاءة ضعيفة. صوّر في مكان أكثر إضاءة.'**
  String get doubtDark;

  /// No description provided for @doubtTooSmall.
  ///
  /// In ar, this message translates to:
  /// **'الصورة صغيرة. قرّب الهاتف من الصفحة.'**
  String get doubtTooSmall;

  /// No description provided for @failurePermissionDenied.
  ///
  /// In ar, this message translates to:
  /// **'نحتاج إذن الكاميرا لتصوير الصفحة. فعّله من إعدادات الهاتف.'**
  String get failurePermissionDenied;

  /// No description provided for @failureImageTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تصغير الصورة. جرّب صفحة أخرى.'**
  String get failureImageTooLarge;

  /// No description provided for @failureGeneric.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تصوير الصفحة. حاول مرة أخرى.'**
  String get failureGeneric;

  /// No description provided for @errNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. تأكد من الشبكة وحاول مرة أخرى.'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال بطيء وانتهت المهلة. حاول مرة أخرى.'**
  String get errTimeout;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة السر غير صحيحة.'**
  String get errInvalidCredentials;

  /// No description provided for @errTenantSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف هذا النشاط التجاري. تواصل مع الدعم.'**
  String get errTenantSuspended;

  /// No description provided for @errDeviceLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأقصى من الأجهزة في اشتراكك.'**
  String get errDeviceLimit;

  /// No description provided for @errDeviceRevoked.
  ///
  /// In ar, this message translates to:
  /// **'تم إزالة هذا الهاتف من حسابك. سجّل الدخول من جديد.'**
  String get errDeviceRevoked;

  /// No description provided for @errRateLimited.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلاً ثم أعد المحاولة.'**
  String get errRateLimited;

  /// No description provided for @errTenantSelection.
  ///
  /// In ar, this message translates to:
  /// **'حسابك مرتبط بأكثر من نشاط تجاري، وهذا غير مدعوم في التطبيق بعد.'**
  String get errTenantSelection;

  /// No description provided for @errUnsentData.
  ///
  /// In ar, this message translates to:
  /// **'لديك بيانات لم تُرسل بعد. اتصل بالإنترنت وانتظر المزامنة ثم سجّل الخروج.'**
  String get errUnsentData;

  /// No description provided for @errUpgradeRequired.
  ///
  /// In ar, this message translates to:
  /// **'يلزم تحديث التطبيق للمتابعة.'**
  String get errUpgradeRequired;

  /// No description provided for @errGeneric.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get errGeneric;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ادخل بحساب نشاطك التجاري'**
  String get loginSubtitle;

  /// No description provided for @loginEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get loginPassword;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get loginButton;

  /// No description provided for @loginFieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get loginFieldRequired;

  /// No description provided for @loginNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'الدخول يحتاج إنترنت أول مرة، وبعدها يعمل التطبيق بدونه.'**
  String get loginNeedsInternet;

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navRecords.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get navRecords;

  /// No description provided for @navSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get navSettings;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @syncUpToDate.
  ///
  /// In ar, this message translates to:
  /// **'محدّث'**
  String get syncUpToDate;

  /// No description provided for @syncSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جاري المزامنة...'**
  String get syncSyncing;

  /// No description provided for @syncOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال'**
  String get syncOffline;

  /// No description provided for @syncPending.
  ///
  /// In ar, this message translates to:
  /// **'{count} بانتظار الرفع'**
  String syncPending(int count);

  /// No description provided for @syncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت المزامنة'**
  String get syncFailed;

  /// No description provided for @syncRevoked.
  ///
  /// In ar, this message translates to:
  /// **'تم إزالة هذا الهاتف. بياناتك محفوظة للقراءة فقط.'**
  String get syncRevoked;

  /// No description provided for @syncLastAt.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة {time}'**
  String syncLastAt(String time);

  /// No description provided for @syncNever.
  ///
  /// In ar, this message translates to:
  /// **'لم تتم المزامنة بعد'**
  String get syncNever;

  /// No description provided for @homeToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get homeToday;

  /// No description provided for @homeTodayCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} حوالة'**
  String homeTodayCount(int count);

  /// No description provided for @homeUnconfirmed.
  ///
  /// In ar, this message translates to:
  /// **'غير مؤكدة'**
  String get homeUnconfirmed;

  /// No description provided for @homeDebts.
  ///
  /// In ar, this message translates to:
  /// **'الديون'**
  String get homeDebts;

  /// No description provided for @homeAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get homeAdd;

  /// No description provided for @homeCapture.
  ///
  /// In ar, this message translates to:
  /// **'تصوير'**
  String get homeCapture;

  /// No description provided for @homeSampleNote.
  ///
  /// In ar, this message translates to:
  /// **'أرقام تجريبية، سنربطها بسجلّك قريباً.'**
  String get homeSampleNote;

  /// No description provided for @settingsAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get settingsAccount;

  /// No description provided for @settingsLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get settingsLogout;

  /// No description provided for @settingsLogoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get settingsLogoutTitle;

  /// No description provided for @settingsLogoutBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُمسح بيانات هذا الهاتف وتحتاج إنترنت للدخول مرة أخرى.'**
  String get settingsLogoutBody;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @setupTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعداد دفترك'**
  String get setupTitle;

  /// No description provided for @setupChooseType.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تسجّل في دفترك؟'**
  String get setupChooseType;

  /// No description provided for @setupPayments.
  ///
  /// In ar, this message translates to:
  /// **'حوالات ومدفوعات'**
  String get setupPayments;

  /// No description provided for @setupPaymentsHint.
  ///
  /// In ar, this message translates to:
  /// **'ما يصلك من الناس: حوالات، دفعات، قبض.'**
  String get setupPaymentsHint;

  /// No description provided for @setupDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون'**
  String get setupDebts;

  /// No description provided for @setupDebtsHint.
  ///
  /// In ar, this message translates to:
  /// **'ما يستدينه زبائنك منك، وما يسدّدونه.'**
  String get setupDebtsHint;

  /// No description provided for @setupColumnsTitle.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة الدفتر'**
  String get setupColumnsTitle;

  /// No description provided for @setupColumnsHint.
  ///
  /// In ar, this message translates to:
  /// **'غيّر الأسماء كما تحب، وأخفِ ما لا تحتاجه.'**
  String get setupColumnsHint;

  /// No description provided for @setupLockedColumn.
  ///
  /// In ar, this message translates to:
  /// **'أساسي'**
  String get setupLockedColumn;

  /// No description provided for @setupExtraTitle.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة إضافية (نص)'**
  String get setupExtraTitle;

  /// No description provided for @setupExtraHint.
  ///
  /// In ar, this message translates to:
  /// **'مثل: رقم الطاولة، اسم الموظف. حتى {max} أعمدة.'**
  String setupExtraHint(int max);

  /// No description provided for @setupExtraAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عمود'**
  String get setupExtraAdd;

  /// No description provided for @setupExtraLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم العمود'**
  String get setupExtraLabel;

  /// No description provided for @setupShowTime.
  ///
  /// In ar, this message translates to:
  /// **'إظهار وقت الإدخال'**
  String get setupShowTime;

  /// No description provided for @setupWarning.
  ///
  /// In ar, this message translates to:
  /// **'بعد التأكيد لا يمكنك تعديل الأعمدة بنفسك. راجعها جيداً.'**
  String get setupWarning;

  /// No description provided for @setupConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وبدء التسجيل'**
  String get setupConfirm;

  /// No description provided for @setupBack.
  ///
  /// In ar, this message translates to:
  /// **'تغيير النوع'**
  String get setupBack;

  /// No description provided for @errLedgerInvalid.
  ///
  /// In ar, this message translates to:
  /// **'الأعمدة غير صالحة. راجع الأسماء وحاول مرة أخرى.'**
  String get errLedgerInvalid;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
