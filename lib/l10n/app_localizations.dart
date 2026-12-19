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
  /// **'زاده-دفتر'**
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
  /// **'رقم الجوال أو البريد أو كلمة السر غير صحيحة.'**
  String get errInvalidCredentials;

  /// No description provided for @errTenantSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف هذا النشاط التجاري. تواصل مع الدعم.'**
  String get errTenantSuspended;

  /// No description provided for @errDeviceTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الهاتف مسجَّل لحساب آخر. امسح بيانات التطبيق من إعدادات الهاتف ثم أعد المحاولة، أو اطلب من الدعم فصل الجهاز.'**
  String get errDeviceTaken;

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
  /// **'لديك بيانات لم تُرسل بعد. اتصل بالإنترنت وانتظر المزامنة ثم حاول مرة أخرى.'**
  String get errUnsentData;

  /// No description provided for @errOtherBusinessUnsent.
  ///
  /// In ar, this message translates to:
  /// **'على هذا الهاتف قيود لم تُرسل بعد لدفتر «{business}». ادخل بحسابه واتركه يتزامن أولاً.'**
  String errOtherBusinessUnsent(String business);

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
  /// **'رقم الجوال أو البريد الإلكتروني'**
  String get loginEmail;

  /// No description provided for @loginPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get loginPassword;

  /// No description provided for @changePasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'غيّر كلمة السر'**
  String get changePasswordTitle;

  /// No description provided for @changePasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر التي معك مؤقتة. اختر كلمة سر جديدة قبل أن تبدأ.'**
  String get changePasswordHint;

  /// No description provided for @changePasswordCurrent.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية (المؤقتة)'**
  String get changePasswordCurrent;

  /// No description provided for @changePasswordNew.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get changePasswordNew;

  /// No description provided for @changePasswordConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أعد كتابة كلمة السر الجديدة'**
  String get changePasswordConfirm;

  /// No description provided for @changePasswordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل'**
  String get changePasswordTooShort;

  /// No description provided for @changePasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الكلمتان غير متطابقتين'**
  String get changePasswordMismatch;

  /// No description provided for @changePasswordSame.
  ///
  /// In ar, this message translates to:
  /// **'اختر كلمة مختلفة عن الحالية'**
  String get changePasswordSame;

  /// No description provided for @changePasswordSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ ومتابعة'**
  String get changePasswordSave;

  /// No description provided for @changePasswordRejected.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية غير صحيحة، أو الجديدة ضعيفة. جرّب كلمة أطول فيها أرقام وحروف.'**
  String get changePasswordRejected;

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

  /// No description provided for @syncServerDown.
  ///
  /// In ar, this message translates to:
  /// **'السيرفر لا يردّ'**
  String get syncServerDown;

  /// No description provided for @catchUpTitle.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ تحديث دفترك'**
  String get catchUpTitle;

  /// No description provided for @catchUpSub.
  ///
  /// In ar, this message translates to:
  /// **'نجلب آخر الحركات والأرصدة من السيرفر، حتى لا ترى رصيداً قديماً.'**
  String get catchUpSub;

  /// No description provided for @catchUpPreparing.
  ///
  /// In ar, this message translates to:
  /// **'نجهّز دفترك…'**
  String get catchUpPreparing;

  /// No description provided for @catchUpCount.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} حركة'**
  String catchUpCount(String done, String total);

  /// No description provided for @catchUpCountOnly.
  ///
  /// In ar, this message translates to:
  /// **'وصل {done} تغييراً'**
  String catchUpCountOnly(String done);

  /// No description provided for @catchUpEta.
  ///
  /// In ar, this message translates to:
  /// **'باقٍ حوالي {minutes} د'**
  String catchUpEta(int minutes);

  /// No description provided for @catchUpEtaLess.
  ///
  /// In ar, this message translates to:
  /// **'باقٍ أقل من دقيقة'**
  String get catchUpEtaLess;

  /// No description provided for @catchUpPaused.
  ///
  /// In ar, this message translates to:
  /// **'متوقف مؤقتاً'**
  String get catchUpPaused;

  /// No description provided for @catchUpFoot.
  ///
  /// In ar, this message translates to:
  /// **'إذا انقطع النت يكمل من حيث توقف، ولا يضيع شيء سجّلته على هذا الجوال.'**
  String get catchUpFoot;

  /// No description provided for @catchUpServerTitle.
  ///
  /// In ar, this message translates to:
  /// **'السيرفر بطيء الآن'**
  String get catchUpServerTitle;

  /// No description provided for @catchUpServerBody.
  ///
  /// In ar, this message translates to:
  /// **'جوالك متصل بالإنترنت، لكن السيرفر لم يردّ بعد. نعيد المحاولة بعد قليل…'**
  String get catchUpServerBody;

  /// No description provided for @catchUpOfflineTitle.
  ///
  /// In ar, this message translates to:
  /// **'انقطع الإنترنت'**
  String get catchUpOfflineTitle;

  /// No description provided for @catchUpOfflineBody.
  ///
  /// In ar, this message translates to:
  /// **'نكمل من حيث توقفنا حين يعود الاتصال.'**
  String get catchUpOfflineBody;

  /// No description provided for @catchUpFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر التحديث'**
  String get catchUpFailedTitle;

  /// No description provided for @catchUpFailedBody.
  ///
  /// In ar, this message translates to:
  /// **'نعيد المحاولة بعد قليل… ({code})'**
  String catchUpFailedBody(String code);

  /// No description provided for @catchUpRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة الآن'**
  String get catchUpRetry;

  /// No description provided for @catchUpSkip.
  ///
  /// In ar, this message translates to:
  /// **'متابعة بدون تحديث'**
  String get catchUpSkip;

  /// No description provided for @catchUpSkipHint.
  ///
  /// In ar, this message translates to:
  /// **'«متابعة بدون تحديث» تفتح الدفتر بآخر ما وصل، مع تنبيه أن الأرصدة قد لا تكون محدّثة.'**
  String get catchUpSkipHint;

  /// No description provided for @catchUpStale.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة قد لا تكون محدّثة'**
  String get catchUpStale;

  /// No description provided for @catchUpResume.
  ///
  /// In ar, this message translates to:
  /// **'أكمل التحديث'**
  String get catchUpResume;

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
  /// **'يبقى دفترك على هذا الهاتف، ويفتح كما هو عند دخولك بنفس الحساب. ما لم يُرسل بعد يُرسَل عند الدخول.'**
  String get settingsLogoutBody;

  /// No description provided for @settingsLogoutErase.
  ///
  /// In ar, this message translates to:
  /// **'خروج ومسح الدفتر'**
  String get settingsLogoutErase;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @captureHomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصوير الدفتر'**
  String get captureHomeTitle;

  /// No description provided for @captureRemaining.
  ///
  /// In ar, this message translates to:
  /// **'باقي اليوم: {left} من {limit}'**
  String captureRemaining(int left, int limit);

  /// No description provided for @captureHint.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الصفحة كاملة في ضوء واضح'**
  String get captureHint;

  /// No description provided for @captureKeptOffline.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد إنترنت. حفظنا الصورة وسنرسلها عند الاتصال'**
  String get captureKeptOffline;

  /// No description provided for @pageStatusWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الإنترنت'**
  String get pageStatusWaiting;

  /// No description provided for @pageStatusNotNotebook.
  ///
  /// In ar, this message translates to:
  /// **'ليست صفحة دفتر'**
  String get pageStatusNotNotebook;

  /// No description provided for @pageNotNotebookBody.
  ///
  /// In ar, this message translates to:
  /// **'لم نجد فيها أسماء ومبالغ. صوّر صفحة من دفتر الديون.'**
  String get pageNotNotebookBody;

  /// No description provided for @pageBusyHint.
  ///
  /// In ar, this message translates to:
  /// **'أكمل شغلك، ستظهر هنا عند الانتهاء'**
  String get pageBusyHint;

  /// No description provided for @pageShootAgain.
  ///
  /// In ar, this message translates to:
  /// **'صوّر من جديد'**
  String get pageShootAgain;

  /// No description provided for @pageDelete.
  ///
  /// In ar, this message translates to:
  /// **'احذف الصورة'**
  String get pageDelete;

  /// No description provided for @reviewRowDoubt.
  ///
  /// In ar, this message translates to:
  /// **'⚠ تأكّد من هذا السطر'**
  String get reviewRowDoubt;

  /// No description provided for @reviewRowSkipped.
  ///
  /// In ar, this message translates to:
  /// **'لن يُحفظ'**
  String get reviewRowSkipped;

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

  /// No description provided for @captureDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الصفحة'**
  String get captureDate;

  /// No description provided for @captureDateToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get captureDateToday;

  /// No description provided for @captureUpload.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الصفحة للقراءة'**
  String get captureUpload;

  /// No description provided for @captureUploading.
  ///
  /// In ar, this message translates to:
  /// **'جاري إرسال الصفحة...'**
  String get captureUploading;

  /// No description provided for @captureUploaded.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت الصفحة وسنقرأها الآن'**
  String get captureUploaded;

  /// No description provided for @captureUploadRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get captureUploadRetry;

  /// No description provided for @errCaptureLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى حد الصفحات لهذا الشهر. الإدخال اليدوي يعمل كالمعتاد.'**
  String get errCaptureLimit;

  /// No description provided for @errCaptureLimitDaily.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى حد الصفحات لليوم. جرّب غداً أو أدخل يدوياً.'**
  String get errCaptureLimitDaily;

  /// No description provided for @errCaptureNotInPlan.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الصفحات غير متاحة في اشتراكك.'**
  String get errCaptureNotInPlan;

  /// No description provided for @errNotReady.
  ///
  /// In ar, this message translates to:
  /// **'الصفحة غير جاهزة بعد.'**
  String get errNotReady;

  /// No description provided for @homePages.
  ///
  /// In ar, this message translates to:
  /// **'صفحاتي'**
  String get homePages;

  /// No description provided for @pageOf.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {date}'**
  String pageOf(String date);

  /// No description provided for @pageStatusQueued.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار القراءة'**
  String get pageStatusQueued;

  /// No description provided for @pageStatusProcessing.
  ///
  /// In ar, this message translates to:
  /// **'جاري القراءة...'**
  String get pageStatusProcessing;

  /// No description provided for @pageStatusReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهزة للمراجعة'**
  String get pageStatusReady;

  /// No description provided for @pageStatusFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت القراءة'**
  String get pageStatusFailed;

  /// No description provided for @pageStatusCommitted.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة'**
  String get pageStatusCommitted;

  /// No description provided for @pageStatusUndone.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get pageStatusUndone;

  /// No description provided for @pageStatusDiscarded.
  ///
  /// In ar, this message translates to:
  /// **'مُهملة'**
  String get pageStatusDiscarded;

  /// No description provided for @pageReview.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة'**
  String get pageReview;

  /// No description provided for @pageRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة القراءة'**
  String get pageRetry;

  /// No description provided for @pageUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get pageUndo;

  /// No description provided for @pageUndoTitle.
  ///
  /// In ar, this message translates to:
  /// **'التراجع عن هذه الصفحة؟'**
  String get pageUndoTitle;

  /// No description provided for @pageUndoBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُلغى كل القيود التي أنشأتها هذه الصفحة.'**
  String get pageUndoBody;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الصفحة'**
  String get reviewTitle;

  /// No description provided for @reviewLoading.
  ///
  /// In ar, this message translates to:
  /// **'جاري تحميل نتيجة القراءة...'**
  String get reviewLoading;

  /// No description provided for @reviewSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ {count} قيد'**
  String reviewSave(int count);

  /// No description provided for @reviewNothingSelected.
  ///
  /// In ar, this message translates to:
  /// **'اختر قيداً واحداً على الأقل'**
  String get reviewNothingSelected;

  /// No description provided for @reviewRowNumber.
  ///
  /// In ar, this message translates to:
  /// **'سطر {n}'**
  String reviewRowNumber(int n);

  /// No description provided for @reviewFieldName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get reviewFieldName;

  /// No description provided for @reviewFieldCustomer.
  ///
  /// In ar, this message translates to:
  /// **'الزبون'**
  String get reviewFieldCustomer;

  /// No description provided for @reviewFieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'الجوال'**
  String get reviewFieldPhone;

  /// No description provided for @reviewFieldAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get reviewFieldAmount;

  /// No description provided for @reviewFieldNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get reviewFieldNote;

  /// No description provided for @reviewFieldDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get reviewFieldDate;

  /// No description provided for @reviewRowAlready.
  ///
  /// In ar, this message translates to:
  /// **'مسجّل سابقاً'**
  String get reviewRowAlready;

  /// No description provided for @reviewRowCrossed.
  ///
  /// In ar, this message translates to:
  /// **'مشطوب في الدفتر'**
  String get reviewRowCrossed;

  /// No description provided for @reviewRowRestore.
  ///
  /// In ar, this message translates to:
  /// **'أعده'**
  String get reviewRowRestore;

  /// No description provided for @reviewWarnRepeat.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصفحة تبدو مكررة لصفحة سبق تصويرها.'**
  String get reviewWarnRepeat;

  /// No description provided for @reviewWarnWrongDate.
  ///
  /// In ar, this message translates to:
  /// **'قد تكون الصفحة ليوم {date}.'**
  String reviewWarnWrongDate(String date);

  /// No description provided for @reviewUseDate.
  ///
  /// In ar, this message translates to:
  /// **'استخدم هذا التاريخ لكل الأسطر'**
  String get reviewUseDate;

  /// No description provided for @reviewWarnWritten.
  ///
  /// In ar, this message translates to:
  /// **'مكتوب في الصفحة تاريخ {date}.'**
  String reviewWarnWritten(String date);

  /// No description provided for @reviewContinuation.
  ///
  /// In ar, this message translates to:
  /// **'هذه تكملة لصفحة سابقة.'**
  String get reviewContinuation;

  /// No description provided for @reviewAmountInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغاً صحيحاً'**
  String get reviewAmountInvalid;

  /// No description provided for @reviewCustomerRequired.
  ///
  /// In ar, this message translates to:
  /// **'اسم الزبون مطلوب'**
  String get reviewCustomerRequired;

  /// No description provided for @unknownName.
  ///
  /// In ar, this message translates to:
  /// **'بدون اسم'**
  String get unknownName;

  /// No description provided for @ledgerSearch.
  ///
  /// In ar, this message translates to:
  /// **'بحث بالاسم أو الجوال'**
  String get ledgerSearch;

  /// No description provided for @ledgerRange.
  ///
  /// In ar, this message translates to:
  /// **'نطاق التاريخ'**
  String get ledgerRange;

  /// No description provided for @ledgerAllDays.
  ///
  /// In ar, this message translates to:
  /// **'كل الأيام'**
  String get ledgerAllDays;

  /// No description provided for @ledgerEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قيود'**
  String get ledgerEmpty;

  /// No description provided for @entryDuplicateBadge.
  ///
  /// In ar, this message translates to:
  /// **'مشتبه بتكرار'**
  String get entryDuplicateBadge;

  /// No description provided for @entryKindDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين'**
  String get entryKindDebt;

  /// No description provided for @entryKindRepayment.
  ///
  /// In ar, this message translates to:
  /// **'سداد'**
  String get entryKindRepayment;

  /// No description provided for @entryNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دفعة'**
  String get entryNewTitle;

  /// No description provided for @entryNewDebt.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دين'**
  String get entryNewDebt;

  /// No description provided for @entryNewRepayment.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل سداد'**
  String get entryNewRepayment;

  /// No description provided for @entryEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القيد'**
  String get entryEditTitle;

  /// No description provided for @entrySave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get entrySave;

  /// No description provided for @entryTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت'**
  String get entryTime;

  /// No description provided for @entryCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get entryCurrency;

  /// No description provided for @entryAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get entryAmountLabel;

  /// No description provided for @entryDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل القيد'**
  String get entryDetailsTitle;

  /// No description provided for @entryEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get entryEdit;

  /// No description provided for @entryVoid.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء القيد'**
  String get entryVoid;

  /// No description provided for @entryRestore.
  ///
  /// In ar, this message translates to:
  /// **'استعادة القيد'**
  String get entryRestore;

  /// No description provided for @entryVoidedDone.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي القيد'**
  String get entryVoidedDone;

  /// No description provided for @entryUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get entryUndo;

  /// No description provided for @entryVoidTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء هذا القيد؟'**
  String get entryVoidTitle;

  /// No description provided for @entryVoidBody.
  ///
  /// In ar, this message translates to:
  /// **'ينتقل إلى «القيود الملغاة» في الإعدادات، وتستطيع استعادته أو تعديله أو حذفه نهائياً من هناك.'**
  String get entryVoidBody;

  /// No description provided for @entrySourceCapture.
  ///
  /// In ar, this message translates to:
  /// **'من صفحة مصوّرة'**
  String get entrySourceCapture;

  /// No description provided for @entrySourceManual.
  ///
  /// In ar, this message translates to:
  /// **'إدخال يدوي'**
  String get entrySourceManual;

  /// No description provided for @entrySourceTill.
  ///
  /// In ar, this message translates to:
  /// **'من الكاشير (مجموع اليوم)'**
  String get entrySourceTill;

  /// No description provided for @entryDuplicateTitle.
  ///
  /// In ar, this message translates to:
  /// **'قد يكون هذا القيد مكرراً'**
  String get entryDuplicateTitle;

  /// No description provided for @entryDuplicateKeep.
  ///
  /// In ar, this message translates to:
  /// **'ليس مكرراً، أبقِه'**
  String get entryDuplicateKeep;

  /// No description provided for @entryDuplicateDiscard.
  ///
  /// In ar, this message translates to:
  /// **'مكرر، احذفه'**
  String get entryDuplicateDiscard;

  /// No description provided for @entryDuplicateMerge.
  ///
  /// In ar, this message translates to:
  /// **'ادمجهما'**
  String get entryDuplicateMerge;

  /// No description provided for @customersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get customersTitle;

  /// No description provided for @customersOnlyOwing.
  ///
  /// In ar, this message translates to:
  /// **'عليهم دين'**
  String get customersOnlyOwing;

  /// No description provided for @customersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد زبائن'**
  String get customersEmpty;

  /// No description provided for @customerOwes.
  ///
  /// In ar, this message translates to:
  /// **'عليه {amount}'**
  String customerOwes(String amount);

  /// No description provided for @customerSettled.
  ///
  /// In ar, this message translates to:
  /// **'مسدّد'**
  String get customerSettled;

  /// No description provided for @customerCredit.
  ///
  /// In ar, this message translates to:
  /// **'له رصيد {amount}'**
  String customerCredit(String amount);

  /// No description provided for @customerBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get customerBalance;

  /// No description provided for @customerEntries.
  ///
  /// In ar, this message translates to:
  /// **'القيود'**
  String get customerEntries;

  /// No description provided for @customerPayAll.
  ///
  /// In ar, this message translates to:
  /// **'سداد كامل'**
  String get customerPayAll;

  /// No description provided for @homeCustomers.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get homeCustomers;

  /// No description provided for @ledgerNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'هذا العرض يحتاج إنترنت، لأن بياناته أقدم من آخر {days} يوماً المحفوظة على هاتفك.'**
  String ledgerNeedsInternet(int days);

  /// No description provided for @ledgerRetry.
  ///
  /// In ar, this message translates to:
  /// **'أعد المحاولة'**
  String get ledgerRetry;

  /// No description provided for @ledgerFromServer.
  ///
  /// In ar, this message translates to:
  /// **'من الإنترنت، ولا تُحفظ على هاتفك'**
  String get ledgerFromServer;

  /// No description provided for @customerOlder.
  ///
  /// In ar, this message translates to:
  /// **'عرض القيود الأقدم'**
  String get customerOlder;

  /// No description provided for @customerOlderTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيود أقدم (من الإنترنت)'**
  String get customerOlderTitle;

  /// No description provided for @settingsBusiness.
  ///
  /// In ar, this message translates to:
  /// **'النشاط التجاري'**
  String get settingsBusiness;

  /// No description provided for @settingsLedgerType.
  ///
  /// In ar, this message translates to:
  /// **'نوع الدفتر'**
  String get settingsLedgerType;

  /// No description provided for @settingsLedgerPayments.
  ///
  /// In ar, this message translates to:
  /// **'حوالات ومدفوعات'**
  String get settingsLedgerPayments;

  /// No description provided for @settingsLedgerDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون'**
  String get settingsLedgerDebts;

  /// No description provided for @settingsLedgerNotSet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعدّ بعد'**
  String get settingsLedgerNotSet;

  /// No description provided for @settingsCurrency.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get settingsCurrency;

  /// No description provided for @settingsLocalDays.
  ///
  /// In ar, this message translates to:
  /// **'المحفوظ على هاتفك'**
  String get settingsLocalDays;

  /// No description provided for @settingsLocalAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الحركات من أول يوم'**
  String get settingsLocalAll;

  /// No description provided for @settingsLocalDaysValue.
  ///
  /// In ar, this message translates to:
  /// **'آخر {days} يوماً'**
  String settingsLocalDaysValue(int days);

  /// No description provided for @settingsAppVersion.
  ///
  /// In ar, this message translates to:
  /// **'إصدار التطبيق'**
  String get settingsAppVersion;

  /// No description provided for @syncSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف هذا النشاط التجاري. تواصل مع الدعم.'**
  String get syncSuspended;

  /// No description provided for @syncUpgrade.
  ///
  /// In ar, this message translates to:
  /// **'يلزم تحديث التطبيق لمتابعة المزامنة.'**
  String get syncUpgrade;

  /// No description provided for @errSubscriptionInactive.
  ///
  /// In ar, this message translates to:
  /// **'انتهى اشتراكك: تستطيع عرض بياناتك فقط. جدّد الاشتراك لتسجيل قيود جديدة، وما سجّلته قبل الانتهاء محفوظ ويُرسل.'**
  String get errSubscriptionInactive;

  /// No description provided for @navCash.
  ///
  /// In ar, this message translates to:
  /// **'دفتر النقدية'**
  String get navCash;

  /// No description provided for @navDebts.
  ///
  /// In ar, this message translates to:
  /// **'دفتر الديون'**
  String get navDebts;

  /// No description provided for @navMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navMore;

  /// No description provided for @cashBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get cashBalance;

  /// No description provided for @cashIncome.
  ///
  /// In ar, this message translates to:
  /// **'الدخل'**
  String get cashIncome;

  /// No description provided for @cashExpense.
  ///
  /// In ar, this message translates to:
  /// **'المصروف'**
  String get cashExpense;

  /// No description provided for @cashAddIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get cashAddIncome;

  /// No description provided for @cashAddExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get cashAddExpense;

  /// No description provided for @cashRecent.
  ///
  /// In ar, this message translates to:
  /// **'المعاملات'**
  String get cashRecent;

  /// No description provided for @cashRecentEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا معاملات بعد. سجّل أول دخل أو مصروف.'**
  String get cashRecentEmpty;

  /// No description provided for @entryKindIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get entryKindIncome;

  /// No description provided for @entryKindExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get entryKindExpense;

  /// No description provided for @entryNewIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل جديد'**
  String get entryNewIncome;

  /// No description provided for @entryNewExpenseTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصروف جديد'**
  String get entryNewExpenseTitle;

  /// No description provided for @entryNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'ماذا كان؟'**
  String get entryNoteHint;

  /// No description provided for @settingsCurrencies.
  ///
  /// In ar, this message translates to:
  /// **'العملات'**
  String get settingsCurrencies;

  /// No description provided for @settingsCurrenciesHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختر حتى 3 عملات تتعامل بها. الأولى هي الافتراضية وتظهر مسبقاً في كل قيد.'**
  String get settingsCurrenciesHelp;

  /// No description provided for @currencyDefault.
  ///
  /// In ar, this message translates to:
  /// **'الافتراضية'**
  String get currencyDefault;

  /// No description provided for @currencyMakeDefault.
  ///
  /// In ar, this message translates to:
  /// **'اجعلها افتراضية'**
  String get currencyMakeDefault;

  /// No description provided for @currencyMaxReached.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى 3 عملات'**
  String get currencyMaxReached;

  /// No description provided for @customerBalancesNone.
  ///
  /// In ar, this message translates to:
  /// **'لا ديون'**
  String get customerBalancesNone;

  /// No description provided for @entryDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get entryDateLabel;

  /// No description provided for @customersOwedToYou.
  ///
  /// In ar, this message translates to:
  /// **'ديون لك عند العملاء'**
  String get customersOwedToYou;

  /// No description provided for @setupWelcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً! جهّز دفترك'**
  String get setupWelcome;

  /// No description provided for @setupCurrenciesTitle.
  ///
  /// In ar, this message translates to:
  /// **'بأي عملة تتعامل؟'**
  String get setupCurrenciesTitle;

  /// No description provided for @setupOpeningTitle.
  ///
  /// In ar, this message translates to:
  /// **'كم في الدرج الآن؟'**
  String get setupOpeningTitle;

  /// No description provided for @setupOpeningHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختياري. منه يبدأ رصيدك النقدي، ثم يزيد بالدخل وينقص بالمصروف.'**
  String get setupOpeningHelp;

  /// No description provided for @setupOpeningField.
  ///
  /// In ar, this message translates to:
  /// **'النقد الحالي'**
  String get setupOpeningField;

  /// No description provided for @setupStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get setupStart;

  /// No description provided for @errCaptureDisabled.
  ///
  /// In ar, this message translates to:
  /// **'قراءة الصور متوقفة مؤقتاً. الإدخال اليدوي يعمل كالمعتاد.'**
  String get errCaptureDisabled;

  /// No description provided for @reviewConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get reviewConfirm;

  /// No description provided for @reviewConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم التأكيد'**
  String get reviewConfirmed;

  /// No description provided for @reviewWrittenInNotebook.
  ///
  /// In ar, this message translates to:
  /// **'المكتوب في الدفتر: {text}'**
  String reviewWrittenInNotebook(String text);

  /// No description provided for @reviewPickCustomer.
  ///
  /// In ar, this message translates to:
  /// **'من هو؟ اختر من زبائنك:'**
  String get reviewPickCustomer;

  /// No description provided for @reviewConfirmAll.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الكل ({count})'**
  String reviewConfirmAll(int count);

  /// No description provided for @reviewConfirmRest.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد المتبقي ({count})'**
  String reviewConfirmRest(int count);

  /// No description provided for @reviewNeedConfirm.
  ///
  /// In ar, this message translates to:
  /// **'أكّد {count} سطراً للمتابعة'**
  String reviewNeedConfirm(int count);

  /// No description provided for @reviewNewCustomer.
  ///
  /// In ar, this message translates to:
  /// **'عميل جديد سيُضاف إلى دفترك'**
  String get reviewNewCustomer;

  /// No description provided for @reviewNotCustomer.
  ///
  /// In ar, this message translates to:
  /// **'ليس من زبائنك'**
  String get reviewNotCustomer;

  /// No description provided for @reviewRowDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف السطر'**
  String get reviewRowDelete;

  /// No description provided for @reviewRowDeleted.
  ///
  /// In ar, this message translates to:
  /// **'محذوف، لن يُحفظ'**
  String get reviewRowDeleted;

  /// No description provided for @reviewRowUndo.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get reviewRowUndo;

  /// No description provided for @reviewKindLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع السطر'**
  String get reviewKindLabel;

  /// No description provided for @reviewGuideTooltip.
  ///
  /// In ar, this message translates to:
  /// **'كيف أكتب الصفحة؟'**
  String get reviewGuideTooltip;

  /// No description provided for @guideTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف أكتب الصفحة؟'**
  String get guideTitle;

  /// No description provided for @guideIntro.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كل سطر مبلغاً وبجانبه ما تريد. النظام يقرأ المبلغ، ويعرف نوع السطر من كلمة واحدة تكتبها.'**
  String get guideIntro;

  /// No description provided for @guideIncomeTitle.
  ///
  /// In ar, this message translates to:
  /// **'دخل نقدي'**
  String get guideIncomeTitle;

  /// No description provided for @guideIncomeBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المبلغ وأي كلام بجانبه ولا تضف كلمة خاصة. الكلام يصير ملاحظة. مثل: ٣٠ حجات شكولاتة'**
  String get guideIncomeBody;

  /// No description provided for @guideExpenseTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get guideExpenseTitle;

  /// No description provided for @guideExpenseBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة «مصروف» بجانب المبلغ، فيُخصم من رصيد النقدية. مثل: ٥٠ كهرباء مصروف'**
  String get guideExpenseBody;

  /// No description provided for @guideDebtTitle.
  ///
  /// In ar, this message translates to:
  /// **'دين على عميل'**
  String get guideDebtTitle;

  /// No description provided for @guideDebtBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب «دين على» ثم اسم العميل. يُضاف إلى دفتر الديون ولا يدخل في النقدية. مثل: ١٠ دين على محمد مخيمر'**
  String get guideDebtBody;

  /// No description provided for @guideRepaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'سداد دين'**
  String get guideRepaymentTitle;

  /// No description provided for @guideRepaymentBody.
  ///
  /// In ar, this message translates to:
  /// **'اكتب «سداد من» أو «دفع دين» أو «واصل» ثم اسم العميل. ينقص من دينه ويدخل النقدية. مثل: ٤ سداد من محمد مخيمر'**
  String get guideRepaymentBody;

  /// No description provided for @guideCurrencyTitle.
  ///
  /// In ar, this message translates to:
  /// **'العملة'**
  String get guideCurrencyTitle;

  /// No description provided for @guideCurrencyBody.
  ///
  /// In ar, this message translates to:
  /// **'إن لم تكتب عملة فهي عملتك الافتراضية. اكتب اسم العملة أو رمزها بجانب المبلغ إن كانت عملة أخرى (دولار، دينار).'**
  String get guideCurrencyBody;

  /// No description provided for @guideAfter.
  ///
  /// In ar, this message translates to:
  /// **'قبل الحفظ ترى كل سطر في بطاقة تبيّن مكانه، وتؤكده بنفسك.'**
  String get guideAfter;

  /// No description provided for @errEntriesLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت إلى الحد الأقصى من القيود في باقتك المجانية ({limit} قيداً). لا يُحذف شيء ولا يضيع، لكن لا يمكن إضافة قيود جديدة قبل ترقية الباقة.'**
  String errEntriesLimit(int limit);

  /// No description provided for @limitContactTitle.
  ///
  /// In ar, this message translates to:
  /// **'للترقية تواصل معنا على واتساب'**
  String get limitContactTitle;

  /// No description provided for @limitContactNoNumber.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا لنفعّل لك باقة مناسبة.'**
  String get limitContactNoNumber;

  /// No description provided for @limitCopyNumber.
  ///
  /// In ar, this message translates to:
  /// **'نسخ الرقم'**
  String get limitCopyNumber;

  /// No description provided for @limitNumberCopied.
  ///
  /// In ar, this message translates to:
  /// **'تم نسخ الرقم'**
  String get limitNumberCopied;

  /// No description provided for @addCustomerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عميل'**
  String get addCustomerTitle;

  /// No description provided for @addCustomerFromContacts.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من جهات الاتصال'**
  String get addCustomerFromContacts;

  /// No description provided for @addCustomerName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get addCustomerName;

  /// No description provided for @addCustomerPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get addCustomerPhone;

  /// No description provided for @addCustomerConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get addCustomerConfirm;

  /// No description provided for @addCustomerDenied.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالوصول إلى جهات الاتصال. يمكنك كتابة الاسم والرقم بنفسك، أو السماح من إعدادات الهاتف.'**
  String get addCustomerDenied;

  /// No description provided for @addCustomerNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم العميل.'**
  String get addCustomerNameRequired;

  /// No description provided for @customersAddDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين جديد'**
  String get customersAddDebt;

  /// No description provided for @remindersTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل الديون'**
  String get remindersTitle;

  /// No description provided for @remindersSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get remindersSoon;

  /// No description provided for @remindersToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get remindersToday;

  /// No description provided for @remindersOld.
  ///
  /// In ar, this message translates to:
  /// **'قديم'**
  String get remindersOld;

  /// No description provided for @remindersWaiting.
  ///
  /// In ar, this message translates to:
  /// **'{n} بانتظار التذكير'**
  String remindersWaiting(int n);

  /// No description provided for @remindersDueTotal.
  ///
  /// In ar, this message translates to:
  /// **'المستحق للتحصيل اليوم'**
  String get remindersDueTotal;

  /// No description provided for @reminderWhatsappShort.
  ///
  /// In ar, this message translates to:
  /// **'تذكير واتساب'**
  String get reminderWhatsappShort;

  /// No description provided for @remindersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تذكير هنا. افتح صفحة عميل عليه دين واختر «تذكير بالتحصيل».'**
  String get remindersEmpty;

  /// No description provided for @reminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بالتحصيل'**
  String get reminderTitle;

  /// No description provided for @reminderNone.
  ///
  /// In ar, this message translates to:
  /// **'لا تذكير مجدول'**
  String get reminderNone;

  /// No description provided for @reminderNextWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع القادم'**
  String get reminderNextWeek;

  /// No description provided for @reminderNextMonth.
  ///
  /// In ar, this message translates to:
  /// **'الشهر القادم'**
  String get reminderNextMonth;

  /// No description provided for @reminderCustomDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ مخصص'**
  String get reminderCustomDate;

  /// No description provided for @reminderClear.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التذكير'**
  String get reminderClear;

  /// No description provided for @reminderNoPermission.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسمح بالإشعارات: حُفظ التذكير في القائمة لكن لن يصلك إشعار. فعّلها من إعدادات الهاتف.'**
  String get reminderNoPermission;

  /// No description provided for @reviewKnownCustomer.
  ///
  /// In ar, this message translates to:
  /// **'زبون موجود في قائمتك'**
  String get reviewKnownCustomer;

  /// No description provided for @ledgerToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get ledgerToday;

  /// No description provided for @ledgerYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get ledgerYesterday;

  /// No description provided for @ledgerWeekdays.
  ///
  /// In ar, this message translates to:
  /// **'الاثنين,الثلاثاء,الأربعاء,الخميس,الجمعة,السبت,الأحد'**
  String get ledgerWeekdays;

  /// No description provided for @ledgerFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get ledgerFilterAll;

  /// No description provided for @ledgerDayIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل {amount}'**
  String ledgerDayIncome(String amount);

  /// No description provided for @ledgerDayExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف {amount}'**
  String ledgerDayExpense(String amount);

  /// No description provided for @ledgerFromPhoto.
  ///
  /// In ar, this message translates to:
  /// **'من صورة'**
  String get ledgerFromPhoto;

  /// No description provided for @navPaperAi.
  ///
  /// In ar, this message translates to:
  /// **'تصوير'**
  String get navPaperAi;

  /// No description provided for @paperAiWaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظارك'**
  String get paperAiWaiting;

  /// No description provided for @paperAiDone.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظها'**
  String get paperAiDone;

  /// No description provided for @paperAiShoot.
  ///
  /// In ar, this message translates to:
  /// **'صوّر ورقة'**
  String get paperAiShoot;

  /// No description provided for @paperAiWaitingEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صفحات بانتظارك. صوّر صفحة من دفترك.'**
  String get paperAiWaitingEmpty;

  /// No description provided for @paperAiDoneEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحفظ أي صفحة بعد.'**
  String get paperAiDoneEmpty;

  /// No description provided for @paperAiHowToWrite.
  ///
  /// In ar, this message translates to:
  /// **'كيف أكتب الصفحة؟'**
  String get paperAiHowToWrite;

  /// No description provided for @settingsRecords.
  ///
  /// In ar, this message translates to:
  /// **'السجل (كل القيود)'**
  String get settingsRecords;

  /// No description provided for @trashDeleteForever.
  ///
  /// In ar, this message translates to:
  /// **'حذف نهائي'**
  String get trashDeleteForever;

  /// No description provided for @trashDeleteForeverTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف هذا القيد نهائياً؟'**
  String get trashDeleteForeverTitle;

  /// No description provided for @trashDeleteForeverBody.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن استرجاعه بعد ذلك. يلزمك إنترنت لإتمام الحذف.'**
  String get trashDeleteForeverBody;

  /// No description provided for @trashDeleted.
  ///
  /// In ar, this message translates to:
  /// **'تم الحذف النهائي'**
  String get trashDeleted;

  /// No description provided for @guideExampleCaption.
  ///
  /// In ar, this message translates to:
  /// **'صفحة مكتوبة بخط اليد. اضغط عليها لتكبيرها. صوّر صفحتك كاملة وواضحة بهذا الشكل.'**
  String get guideExampleCaption;

  /// No description provided for @actionCall.
  ///
  /// In ar, this message translates to:
  /// **'اتصال'**
  String get actionCall;

  /// No description provided for @actionCollect.
  ///
  /// In ar, this message translates to:
  /// **'تحصيل'**
  String get actionCollect;

  /// No description provided for @actionRemind.
  ///
  /// In ar, this message translates to:
  /// **'مراسلة'**
  String get actionRemind;

  /// No description provided for @actionRemindShort.
  ///
  /// In ar, this message translates to:
  /// **'تذكير'**
  String get actionRemindShort;

  /// No description provided for @lastRepaymentToday.
  ///
  /// In ar, this message translates to:
  /// **'آخر تسديد اليوم'**
  String get lastRepaymentToday;

  /// No description provided for @lastRepaymentAgo.
  ///
  /// In ar, this message translates to:
  /// **'آخر تسديد قبل {days} يومًا'**
  String lastRepaymentAgo(int days);

  /// No description provided for @appLockTitle.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get appLockTitle;

  /// No description provided for @appLockOn.
  ///
  /// In ar, this message translates to:
  /// **'يعمل: ببصمة الجوال أو رمزه'**
  String get appLockOn;

  /// No description provided for @appLockOff.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get appLockOff;

  /// No description provided for @appLockReason.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد هويتك لفتح دفترك'**
  String get appLockReason;

  /// No description provided for @appLockLocked.
  ///
  /// In ar, this message translates to:
  /// **'الدفتر مقفول'**
  String get appLockLocked;

  /// No description provided for @appLockOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get appLockOpen;

  /// No description provided for @appLockNoPhoneLock.
  ///
  /// In ar, this message translates to:
  /// **'فعّل بصمة أو رمز قفل من إعدادات الجوال أولاً.'**
  String get appLockNoPhoneLock;

  /// No description provided for @personEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get personEdit;

  /// No description provided for @personEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الاسم والجوال'**
  String get personEditTitle;

  /// No description provided for @personSameName.
  ///
  /// In ar, this message translates to:
  /// **'يوجد بنفس الاسم: {names}'**
  String personSameName(String names);

  /// No description provided for @personSamePhone.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم مسجّل لـ: {names}. لا يتكرر الرقم لزبونين على السيرفر، فيبقى رقمه القديم هناك ويُحفظ الاسم.'**
  String personSamePhone(String names);

  /// No description provided for @personSaveAnyway.
  ///
  /// In ar, this message translates to:
  /// **'حفظ على أي حال'**
  String get personSaveAnyway;

  /// No description provided for @personPhoneLength.
  ///
  /// In ar, this message translates to:
  /// **'يبدو رقم الجوال ناقصاً أو زائداً: بعد المقدمة 9 أرقام عادةً.'**
  String get personPhoneLength;

  /// No description provided for @actionStatement.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب'**
  String get actionStatement;

  /// No description provided for @addCustomerShort.
  ///
  /// In ar, this message translates to:
  /// **'إضافة زبون'**
  String get addCustomerShort;

  /// No description provided for @addTrader.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تاجر'**
  String get addTrader;

  /// No description provided for @addPersonTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شخص'**
  String get addPersonTitle;

  /// No description provided for @addPersonAsk.
  ///
  /// In ar, this message translates to:
  /// **'زبون أم تاجر؟'**
  String get addPersonAsk;

  /// No description provided for @addPersonPickKind.
  ///
  /// In ar, this message translates to:
  /// **'اختر: زبون أم تاجر'**
  String get addPersonPickKind;

  /// No description provided for @addTraderConfirm.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التاجر'**
  String get addTraderConfirm;

  /// No description provided for @addTraderName.
  ///
  /// In ar, this message translates to:
  /// **'اسم التاجر أو الشركة'**
  String get addTraderName;

  /// No description provided for @balanceAfter.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد'**
  String get balanceAfter;

  /// No description provided for @cashCustomerRepayment.
  ///
  /// In ar, this message translates to:
  /// **'تسديد'**
  String get cashCustomerRepayment;

  /// No description provided for @cashTraderPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة لتاجر'**
  String get cashTraderPayment;

  /// No description provided for @cashInBox.
  ///
  /// In ar, this message translates to:
  /// **'في الصندوق الآن'**
  String get cashInBox;

  /// No description provided for @cashInToday.
  ///
  /// In ar, this message translates to:
  /// **'دخل اليوم'**
  String get cashInToday;

  /// No description provided for @cashOutToday.
  ///
  /// In ar, this message translates to:
  /// **'مصروف اليوم'**
  String get cashOutToday;

  /// No description provided for @customerBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد: عليه لك'**
  String get customerBalanceTitle;

  /// No description provided for @traderBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد: له عندك'**
  String get traderBalanceTitle;

  /// No description provided for @customerOwesLabel.
  ///
  /// In ar, this message translates to:
  /// **'عليه'**
  String get customerOwesLabel;

  /// No description provided for @traderOwedLabel.
  ///
  /// In ar, this message translates to:
  /// **'له عندك'**
  String get traderOwedLabel;

  /// No description provided for @customerOwesNow.
  ///
  /// In ar, this message translates to:
  /// **'عليه الآن'**
  String get customerOwesNow;

  /// No description provided for @traderOwedNow.
  ///
  /// In ar, this message translates to:
  /// **'له الآن'**
  String get traderOwedNow;

  /// No description provided for @customerTook.
  ///
  /// In ar, this message translates to:
  /// **'أخذ بالدين'**
  String get customerTook;

  /// No description provided for @customerPaid.
  ///
  /// In ar, this message translates to:
  /// **'سدّد'**
  String get customerPaid;

  /// No description provided for @traderBought.
  ///
  /// In ar, this message translates to:
  /// **'اشتريت منه'**
  String get traderBought;

  /// No description provided for @traderPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعت له'**
  String get traderPaid;

  /// No description provided for @customerWillOwe.
  ///
  /// In ar, this message translates to:
  /// **'سيصبح عليه'**
  String get customerWillOwe;

  /// No description provided for @traderWillOwe.
  ///
  /// In ar, this message translates to:
  /// **'سيصبح له'**
  String get traderWillOwe;

  /// No description provided for @traderPayAll.
  ///
  /// In ar, this message translates to:
  /// **'ادفع كامل'**
  String get traderPayAll;

  /// No description provided for @daySat.
  ///
  /// In ar, this message translates to:
  /// **'سبت'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In ar, this message translates to:
  /// **'أحد'**
  String get daySun;

  /// No description provided for @dayMon.
  ///
  /// In ar, this message translates to:
  /// **'اثنين'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ar, this message translates to:
  /// **'ثلاثاء'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ar, this message translates to:
  /// **'أربعاء'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ar, this message translates to:
  /// **'خميس'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ar, this message translates to:
  /// **'جمعة'**
  String get dayFri;

  /// No description provided for @dayNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي'**
  String get dayNet;

  /// No description provided for @filterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get filterAll;

  /// No description provided for @filterOwing.
  ///
  /// In ar, this message translates to:
  /// **'عليهم دين'**
  String get filterOwing;

  /// No description provided for @filterWeOwe.
  ///
  /// In ar, this message translates to:
  /// **'لهم عندك'**
  String get filterWeOwe;

  /// No description provided for @filterLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرون'**
  String get filterLate;

  /// No description provided for @filterSettled.
  ///
  /// In ar, this message translates to:
  /// **'مسدّدون'**
  String get filterSettled;

  /// No description provided for @fromDebtsBook.
  ///
  /// In ar, this message translates to:
  /// **'من دفتر الديون'**
  String get fromDebtsBook;

  /// No description provided for @kindCustomer.
  ///
  /// In ar, this message translates to:
  /// **'زبون'**
  String get kindCustomer;

  /// No description provided for @kindTrader.
  ///
  /// In ar, this message translates to:
  /// **'تاجر'**
  String get kindTrader;

  /// No description provided for @kindCustomerHint.
  ///
  /// In ar, this message translates to:
  /// **'يأخذ منك بالدين ويسدّد'**
  String get kindCustomerHint;

  /// No description provided for @kindTraderHint.
  ///
  /// In ar, this message translates to:
  /// **'تشتري منه وتدفع له'**
  String get kindTraderHint;

  /// No description provided for @lastMove.
  ///
  /// In ar, this message translates to:
  /// **'آخر حركة'**
  String get lastMove;

  /// No description provided for @noMovesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات بعد'**
  String get noMovesYet;

  /// No description provided for @navSales.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات'**
  String get navSales;

  /// No description provided for @navStock.
  ///
  /// In ar, this message translates to:
  /// **'المخزون'**
  String get navStock;

  /// No description provided for @shopNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشاشة تُقرأ من دفاتر المحل، وتحتاج اتصالاً بالإنترنت.'**
  String get shopNeedsInternet;

  /// No description provided for @shopRetry.
  ///
  /// In ar, this message translates to:
  /// **'حاول مجدداً'**
  String get shopRetry;

  /// No description provided for @shopTodaySales.
  ///
  /// In ar, this message translates to:
  /// **'مبيعات اليوم'**
  String get shopTodaySales;

  /// No description provided for @shopOrders.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة'**
  String shopOrders(int count);

  /// No description provided for @shopVsYesterday.
  ///
  /// In ar, this message translates to:
  /// **'{change}% عن أمس'**
  String shopVsYesterday(int change);

  /// No description provided for @shopProfitToday.
  ///
  /// In ar, this message translates to:
  /// **'ربح اليوم'**
  String get shopProfitToday;

  /// No description provided for @shopProfitUnknown.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف (صنف بلا تكلفة)'**
  String get shopProfitUnknown;

  /// No description provided for @shopWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر ٧ أيام'**
  String get shopWeek;

  /// No description provided for @shopTopProducts.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر مبيعاً هذا الأسبوع'**
  String get shopTopProducts;

  /// No description provided for @shopNoSales.
  ///
  /// In ar, this message translates to:
  /// **'لا مبيعات بعد'**
  String get shopNoSales;

  /// No description provided for @shopProducts.
  ///
  /// In ar, this message translates to:
  /// **'عدد المنتجات'**
  String get shopProducts;

  /// No description provided for @shopLowStock.
  ///
  /// In ar, this message translates to:
  /// **'أصناف قاربت على النفاد'**
  String get shopLowStock;

  /// No description provided for @shopNothingLow.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء ناقص الآن'**
  String get shopNothingLow;

  /// No description provided for @shopLeft.
  ///
  /// In ar, this message translates to:
  /// **'بقي {left} (الحد {min})'**
  String shopLeft(String left, String min);

  /// No description provided for @shopStockHint.
  ///
  /// In ar, this message translates to:
  /// **'تُضاف المنتجات وتُعدَّل كمياتها من الكاشير.'**
  String get shopStockHint;

  /// No description provided for @shopLayoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب الشاشة الرئيسية'**
  String get shopLayoutTitle;

  /// No description provided for @shopLayoutWithStock.
  ///
  /// In ar, this message translates to:
  /// **'مع المنتجات والمخزون'**
  String get shopLayoutWithStock;

  /// No description provided for @shopLayoutWithStockHint.
  ///
  /// In ar, this message translates to:
  /// **'المبيعات · المخزون · الديون · المزيد'**
  String get shopLayoutWithStockHint;

  /// No description provided for @shopLayoutWithoutStock.
  ///
  /// In ar, this message translates to:
  /// **'بدون المنتجات والمخزون'**
  String get shopLayoutWithoutStock;

  /// No description provided for @shopLayoutWithoutStockHint.
  ///
  /// In ar, this message translates to:
  /// **'الديون · المبيعات · التقارير · المزيد'**
  String get shopLayoutWithoutStockHint;

  /// No description provided for @moreRejected.
  ///
  /// In ar, this message translates to:
  /// **'قيود لم يقبلها النظام ({count})'**
  String moreRejected(int count);

  /// No description provided for @moreRejectedHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لترى السبب'**
  String get moreRejectedHint;

  /// No description provided for @rejectedTitle.
  ///
  /// In ar, this message translates to:
  /// **'قيود لم تُقبل'**
  String get rejectedTitle;

  /// No description provided for @rejectedBody.
  ///
  /// In ar, this message translates to:
  /// **'هذه القيود محفوظة على جوالك فقط ولم تدخل الحساب. سجّلها من جديد بعد تصحيح السبب.'**
  String get rejectedBody;

  /// No description provided for @rejectReason.
  ///
  /// In ar, this message translates to:
  /// **'{reason, select, unknown_customer{الزبون غير موجود (ربما حُذف)} foreign_currency_not_supported{العملات الأجنبية غير مفعّلة لمحلك} rate_missing{لا يوجد سعر لهذه العملة في هذا اليوم} no_foreign_debt{لا يوجد عليه دين بهذه العملة} exceeds_foreign_balance{المبلغ أكبر من دينه بهذه العملة} invalid_amount{المبلغ غير صحيح} kind_not_for_customer{هذا النوع لا يُسجَّل على زبون} entry_voided{القيد ملغى، استرجعه أولاً} unknown_entry{القيد غير موجود} period_closed{الفترة مقفلة، اختر تاريخاً أحدث} permission_denied{لا تملك صلاحية لهذا} invalid_payload{بيانات غير صحيحة} entries_limit_reached{وصلت إلى حد القيود في باقتك} other{سبب آخر: {reason}}}'**
  String rejectReason(String reason);

  /// No description provided for @moreSync.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة'**
  String get moreSync;

  /// No description provided for @moreSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم على الواتساب'**
  String get moreSupport;

  /// No description provided for @moreSupportHint.
  ///
  /// In ar, this message translates to:
  /// **'نرد خلال ساعات العمل'**
  String get moreSupportHint;

  /// No description provided for @moreSupportHello.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً، أحتاج مساعدة في تطبيق زاده-دفتر'**
  String get moreSupportHello;

  /// No description provided for @navReports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get navReports;

  /// No description provided for @periodWeek.
  ///
  /// In ar, this message translates to:
  /// **'آخر 7 أيام'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get periodMonth;

  /// No description provided for @periodQuarter.
  ///
  /// In ar, this message translates to:
  /// **'آخر 90 يوماً'**
  String get periodQuarter;

  /// No description provided for @personNoEntries.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات بعد. اضغط «أخذ» أو «سدّد» تحت.'**
  String get personNoEntries;

  /// No description provided for @quickCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get quickCancel;

  /// No description provided for @quickDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get quickDone;

  /// No description provided for @quickNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get quickNote;

  /// No description provided for @noteSuggestionsLabel.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظاتك السابقة'**
  String get noteSuggestionsLabel;

  /// No description provided for @noteSuggestionsNone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ملاحظة سابقة بهذا النص'**
  String get noteSuggestionsNone;

  /// No description provided for @noteSuggestionsMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get noteSuggestionsMore;

  /// No description provided for @quickToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get quickToday;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// No description provided for @quickDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين سريع'**
  String get quickDebt;

  /// No description provided for @quickPurchase.
  ///
  /// In ar, this message translates to:
  /// **'شراء سريع'**
  String get quickPurchase;

  /// No description provided for @reportDebtsAndRepayments.
  ///
  /// In ar, this message translates to:
  /// **'ديون وتسديدات الزبائن'**
  String get reportDebtsAndRepayments;

  /// No description provided for @periodCustom.
  ///
  /// In ar, this message translates to:
  /// **'مخصّص'**
  String get periodCustom;

  /// No description provided for @reportNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي موقفك الآن'**
  String get reportNet;

  /// No description provided for @reportNetHint.
  ///
  /// In ar, this message translates to:
  /// **'ما لك على الزبائن ناقص ما عليك للتجار'**
  String get reportNetHint;

  /// No description provided for @reportCustomersOweYou.
  ///
  /// In ar, this message translates to:
  /// **'لك على الزبائن'**
  String get reportCustomersOweYou;

  /// No description provided for @reportAtCustomers.
  ///
  /// In ar, this message translates to:
  /// **'عند {n} زبوناً'**
  String reportAtCustomers(int n);

  /// No description provided for @reportYouOweTraders.
  ///
  /// In ar, this message translates to:
  /// **'عليك للتجار'**
  String get reportYouOweTraders;

  /// No description provided for @reportToTraders.
  ///
  /// In ar, this message translates to:
  /// **'لـ {n} تجار'**
  String reportToTraders(int n);

  /// No description provided for @reportCashNow.
  ///
  /// In ar, this message translates to:
  /// **'النقدية في الصندوق الآن'**
  String get reportCashNow;

  /// No description provided for @reportCashFrom.
  ///
  /// In ar, this message translates to:
  /// **'من دفتر النقدية'**
  String get reportCashFrom;

  /// No description provided for @statCustomers.
  ///
  /// In ar, this message translates to:
  /// **'زبون'**
  String get statCustomers;

  /// No description provided for @statOwing.
  ///
  /// In ar, this message translates to:
  /// **'عليهم دين'**
  String get statOwing;

  /// No description provided for @statLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخرون +30 يوم'**
  String get statLate;

  /// No description provided for @statTraders.
  ///
  /// In ar, this message translates to:
  /// **'تجار'**
  String get statTraders;

  /// No description provided for @reportTopDebtors.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من عليهم ديون'**
  String get reportTopDebtors;

  /// No description provided for @reportLastMove.
  ///
  /// In ar, this message translates to:
  /// **'آخر حركة: {date}'**
  String reportLastMove(String date);

  /// No description provided for @reportNoMove.
  ///
  /// In ar, this message translates to:
  /// **'بلا حركة بعد'**
  String get reportNoMove;

  /// No description provided for @reportPeriodTitle.
  ///
  /// In ar, this message translates to:
  /// **'حركة المدة'**
  String get reportPeriodTitle;

  /// No description provided for @reportRange.
  ///
  /// In ar, this message translates to:
  /// **'{from} – {to}'**
  String reportRange(String from, String to);

  /// No description provided for @reportVsYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get reportVsYesterday;

  /// No description provided for @reportVsLastWeek.
  ///
  /// In ar, this message translates to:
  /// **'الأسبوع السابق'**
  String get reportVsLastWeek;

  /// No description provided for @reportVsLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'نفس الأيام من الشهر الماضي'**
  String get reportVsLastMonth;

  /// No description provided for @reportVsBefore.
  ///
  /// In ar, this message translates to:
  /// **'المدة السابقة'**
  String get reportVsBefore;

  /// No description provided for @reportUp.
  ///
  /// In ar, this message translates to:
  /// **'↑ {p}% عن {vs}'**
  String reportUp(int p, String vs);

  /// No description provided for @reportDown.
  ///
  /// In ar, this message translates to:
  /// **'↓ {p}% عن {vs}'**
  String reportDown(int p, String vs);

  /// No description provided for @reportSame.
  ///
  /// In ar, this message translates to:
  /// **'مثل {vs}'**
  String reportSame(String vs);

  /// No description provided for @reportCollect.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التحصيل'**
  String get reportCollect;

  /// No description provided for @reportCollectText.
  ///
  /// In ar, this message translates to:
  /// **'من كل 100 دين جديد، رجع لك {n}'**
  String reportCollectText(String n);

  /// No description provided for @reportCollectPrev.
  ///
  /// In ar, this message translates to:
  /// **'المدة السابقة: {p}%'**
  String reportCollectPrev(int p);

  /// No description provided for @chartCustomers.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get chartCustomers;

  /// No description provided for @chartTraders.
  ///
  /// In ar, this message translates to:
  /// **'التجار'**
  String get chartTraders;

  /// No description provided for @chartCash.
  ///
  /// In ar, this message translates to:
  /// **'النقدية'**
  String get chartCash;

  /// No description provided for @reportMostActive.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الزبائن حركة'**
  String get reportMostActive;

  /// No description provided for @reportActiveLine.
  ///
  /// In ar, this message translates to:
  /// **'{n} حركة · أخذ {took} · سدّد {paid}'**
  String reportActiveLine(int n, String took, String paid);

  /// No description provided for @reportEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا حركات في هذه المدة'**
  String get reportEmpty;

  /// No description provided for @reportNewDebts.
  ///
  /// In ar, this message translates to:
  /// **'ديون جديدة'**
  String get reportNewDebts;

  /// No description provided for @reportRepayments.
  ///
  /// In ar, this message translates to:
  /// **'تسديدات'**
  String get reportRepayments;

  /// No description provided for @reportPurchases.
  ///
  /// In ar, this message translates to:
  /// **'مشتريات من التجار'**
  String get reportPurchases;

  /// No description provided for @reportTraderPayments.
  ///
  /// In ar, this message translates to:
  /// **'دفعات للتجار'**
  String get reportTraderPayments;

  /// No description provided for @reportIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل نقدي'**
  String get reportIncome;

  /// No description provided for @reportExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مصروفات'**
  String get reportExpenses;

  /// No description provided for @reportSendWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التقرير على الواتساب'**
  String get reportSendWhatsapp;

  /// No description provided for @searchCustomers.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو رقم الجوال'**
  String get searchCustomers;

  /// No description provided for @sortPeople.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب'**
  String get sortPeople;

  /// No description provided for @sortBy.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب حسب'**
  String get sortBy;

  /// No description provided for @sortLastMove.
  ///
  /// In ar, this message translates to:
  /// **'آخر حركة'**
  String get sortLastMove;

  /// No description provided for @sortNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث إضافة'**
  String get sortNewest;

  /// No description provided for @sortLargest.
  ///
  /// In ar, this message translates to:
  /// **'الأكبر مبلغًا'**
  String get sortLargest;

  /// No description provided for @sortSmallest.
  ///
  /// In ar, this message translates to:
  /// **'الأصغر مبلغًا'**
  String get sortSmallest;

  /// No description provided for @sortName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم (أ ← ي)'**
  String get sortName;

  /// No description provided for @sortShortLargest.
  ///
  /// In ar, this message translates to:
  /// **'الأكبر'**
  String get sortShortLargest;

  /// No description provided for @sortShortSmallest.
  ///
  /// In ar, this message translates to:
  /// **'الأصغر'**
  String get sortShortSmallest;

  /// No description provided for @sortShortName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get sortShortName;

  /// No description provided for @sortShortLastMove.
  ///
  /// In ar, this message translates to:
  /// **'آخر حركة'**
  String get sortShortLastMove;

  /// No description provided for @sortShortNewest.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث'**
  String get sortShortNewest;

  /// No description provided for @sortedBy.
  ///
  /// In ar, this message translates to:
  /// **'مرتّب: {sort}'**
  String sortedBy(String sort);

  /// No description provided for @voiceBarHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب قيدًا: «أبو أحمد أخذ بمية»'**
  String get voiceBarHint;

  /// No description provided for @voiceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل بالجملة'**
  String get voiceTitle;

  /// No description provided for @voiceInputHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: سامي سدد خمسين'**
  String get voiceInputHint;

  /// No description provided for @voiceRead.
  ///
  /// In ar, this message translates to:
  /// **'افهم'**
  String get voiceRead;

  /// No description provided for @voiceHeard.
  ///
  /// In ar, this message translates to:
  /// **'فهمت التالي'**
  String get voiceHeard;

  /// No description provided for @voiceNothing.
  ///
  /// In ar, this message translates to:
  /// **'ما فهمت الجملة. جرّب مثل: «أبو أحمد أخذ بمية»'**
  String get voiceNothing;

  /// No description provided for @voiceKindCustomerDebt.
  ///
  /// In ar, this message translates to:
  /// **'أخذ بالدين'**
  String get voiceKindCustomerDebt;

  /// No description provided for @voiceKindCustomerRepaid.
  ///
  /// In ar, this message translates to:
  /// **'سدّد'**
  String get voiceKindCustomerRepaid;

  /// No description provided for @voiceKindTraderBought.
  ///
  /// In ar, this message translates to:
  /// **'مشتريات من تاجر'**
  String get voiceKindTraderBought;

  /// No description provided for @voiceKindTraderPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعة لتاجر'**
  String get voiceKindTraderPaid;

  /// No description provided for @voiceKindExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get voiceKindExpense;

  /// No description provided for @voiceKindIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get voiceKindIncome;

  /// No description provided for @voiceWhich.
  ///
  /// In ar, this message translates to:
  /// **'أقرب النتائج إلى «{name}». أيهم تقصد؟'**
  String voiceWhich(String name);

  /// No description provided for @voiceHeardQuote.
  ///
  /// In ar, this message translates to:
  /// **'قلت: «{text}»'**
  String voiceHeardQuote(String text);

  /// No description provided for @voiceInBook.
  ///
  /// In ar, this message translates to:
  /// **'{kind} · في دفترك'**
  String voiceInBook(String kind);

  /// No description provided for @voiceNewPerson.
  ///
  /// In ar, this message translates to:
  /// **'جديد · سيُضاف إلى دفترك'**
  String get voiceNewPerson;

  /// No description provided for @voiceNewName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get voiceNewName;

  /// No description provided for @voiceFieldDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get voiceFieldDate;

  /// No description provided for @voiceFieldPerson.
  ///
  /// In ar, this message translates to:
  /// **'الشخص'**
  String get voiceFieldPerson;

  /// No description provided for @voiceFieldNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get voiceFieldNote;

  /// No description provided for @voiceChange.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get voiceChange;

  /// No description provided for @voiceAddNote.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get voiceAddNote;

  /// No description provided for @voiceToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get voiceToday;

  /// No description provided for @voiceNoNote.
  ///
  /// In ar, this message translates to:
  /// **'بدون'**
  String get voiceNoNote;

  /// No description provided for @voiceDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get voiceDone;

  /// No description provided for @reportBorrowedP.
  ///
  /// In ar, this message translates to:
  /// **'ما استلفته منهم'**
  String get reportBorrowedP;

  /// No description provided for @reportPaidBackP.
  ///
  /// In ar, this message translates to:
  /// **'ما سدّدته لهم'**
  String get reportPaidBackP;

  /// No description provided for @reportNetHintP.
  ///
  /// In ar, this message translates to:
  /// **'ما لي عند الناس ناقص ما عليّ لهم'**
  String get reportNetHintP;

  /// No description provided for @reportPeopleOweYouP.
  ///
  /// In ar, this message translates to:
  /// **'لي عند الناس'**
  String get reportPeopleOweYouP;

  /// No description provided for @reportAtPeopleP.
  ///
  /// In ar, this message translates to:
  /// **'عند {n} أشخاص'**
  String reportAtPeopleP(int n);

  /// No description provided for @reportYouOwePeopleP.
  ///
  /// In ar, this message translates to:
  /// **'عليّ للناس'**
  String get reportYouOwePeopleP;

  /// No description provided for @reportToPeopleP.
  ///
  /// In ar, this message translates to:
  /// **'لـ {n} أشخاص'**
  String reportToPeopleP(int n);

  /// No description provided for @statPeopleP.
  ///
  /// In ar, this message translates to:
  /// **'شخص'**
  String get statPeopleP;

  /// No description provided for @chartOwedToMeP.
  ///
  /// In ar, this message translates to:
  /// **'لي عندهم'**
  String get chartOwedToMeP;

  /// No description provided for @chartIOweP.
  ///
  /// In ar, this message translates to:
  /// **'عليّ لهم'**
  String get chartIOweP;

  /// No description provided for @reportDebtsAndRepaymentsP.
  ///
  /// In ar, this message translates to:
  /// **'ديون وتسديدات الناس'**
  String get reportDebtsAndRepaymentsP;

  /// No description provided for @reportMostActiveP.
  ///
  /// In ar, this message translates to:
  /// **'أكثر الناس حركة'**
  String get reportMostActiveP;

  /// No description provided for @addPerson.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شخص'**
  String get addPerson;

  /// No description provided for @peopleOwedToMe.
  ///
  /// In ar, this message translates to:
  /// **'لي عند الناس'**
  String get peopleOwedToMe;

  /// No description provided for @peopleIOwe.
  ///
  /// In ar, this message translates to:
  /// **'عليّ لهم'**
  String get peopleIOwe;

  /// No description provided for @peopleEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد في دفترك بعد. أضف أول شخص.'**
  String get peopleEmpty;

  /// No description provided for @voiceMicNoSpeech.
  ///
  /// In ar, this message translates to:
  /// **'ما سمعت شيئًا. جرّب مرة أخرى وتكلّم قريبًا من الجوال.'**
  String get voiceMicNoSpeech;

  /// No description provided for @voiceMicNeedsNet.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون يحتاج إنترنتًا الآن. ليعمل بلا إنترنت نزّل اللغة العربية للتعرّف على الكلام من إعدادات الجوال، أو اكتب الجملة.'**
  String get voiceMicNeedsNet;

  /// No description provided for @voiceWhatHappened.
  ///
  /// In ar, this message translates to:
  /// **'ماذا حصل؟'**
  String get voiceWhatHappened;

  /// No description provided for @voiceUnknownPerson.
  ///
  /// In ar, this message translates to:
  /// **'ما لقيت «{name}» في دفترك. أضفه أولًا ثم أعد الجملة.'**
  String voiceUnknownPerson(String name);

  /// No description provided for @voiceNoPerson.
  ///
  /// In ar, this message translates to:
  /// **'من هو؟ اذكر الاسم في الجملة.'**
  String get voiceNoPerson;

  /// No description provided for @voiceNoAmount.
  ///
  /// In ar, this message translates to:
  /// **'ما سمعت المبلغ. أعد الجملة مع المبلغ.'**
  String get voiceNoAmount;

  /// No description provided for @voiceBalanceNow.
  ///
  /// In ar, this message translates to:
  /// **'رصيده الآن'**
  String get voiceBalanceNow;

  /// No description provided for @voiceBalanceAfter.
  ///
  /// In ar, this message translates to:
  /// **'بعد القيد'**
  String get voiceBalanceAfter;

  /// No description provided for @voiceSave.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد وحفظ'**
  String get voiceSave;

  /// No description provided for @voiceEditText.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الجملة'**
  String get voiceEditText;

  /// No description provided for @voiceSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحفظ'**
  String get voiceSaved;

  /// No description provided for @voiceListening.
  ///
  /// In ar, this message translates to:
  /// **'أسمعك… قل القيد'**
  String get voiceListening;

  /// No description provided for @voiceMicOff.
  ///
  /// In ar, this message translates to:
  /// **'الميكروفون غير متاح أو لم تسمح بالتسجيل. اكتب الجملة.'**
  String get voiceMicOff;

  /// No description provided for @voiceMicTap.
  ///
  /// In ar, this message translates to:
  /// **'اضغط وتكلّم'**
  String get voiceMicTap;

  /// No description provided for @searchTraders.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن تاجر'**
  String get searchTraders;

  /// No description provided for @statementTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف حساب'**
  String get statementTitle;

  /// No description provided for @tabCustomers.
  ///
  /// In ar, this message translates to:
  /// **'الزبائن'**
  String get tabCustomers;

  /// No description provided for @tabTraders.
  ///
  /// In ar, this message translates to:
  /// **'التجار'**
  String get tabTraders;

  /// No description provided for @totalOwedToYou.
  ///
  /// In ar, this message translates to:
  /// **'لك على الزبائن'**
  String get totalOwedToYou;

  /// No description provided for @totalWeOwe.
  ///
  /// In ar, this message translates to:
  /// **'عليك للتجار'**
  String get totalWeOwe;

  /// No description provided for @totalReceivedMonth.
  ///
  /// In ar, this message translates to:
  /// **'استلمت هذا الشهر'**
  String get totalReceivedMonth;

  /// No description provided for @totalPaidMonth.
  ///
  /// In ar, this message translates to:
  /// **'دفعت هذا الشهر'**
  String get totalPaidMonth;

  /// No description provided for @personInCredit.
  ///
  /// In ar, this message translates to:
  /// **'رصيد لصالحه'**
  String get personInCredit;

  /// No description provided for @tradersEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا تجار بعد. أضف التاجر الذي تشتري منه بالدين.'**
  String get tradersEmpty;

  /// No description provided for @lateDays.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {days} يوم'**
  String lateDays(int days);

  /// No description provided for @movesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} حركة'**
  String movesCount(int count);

  /// No description provided for @reportSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث في {count} حركة'**
  String reportSearch(int count);

  /// No description provided for @reminderMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {name}، رصيدك لدى {business}: {amounts}. شكراً لك.'**
  String reminderMessage(String name, String business, String amounts);

  /// No description provided for @personDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get personDelete;

  /// No description provided for @currenciesChooseHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر العملات التي تظهر لك عند التسجيل. الأرصدة القديمة تبقى ظاهرة.'**
  String get currenciesChooseHint;

  /// No description provided for @personDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حُذف {name}'**
  String personDeleted(String name);

  /// No description provided for @personDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف {name}؟'**
  String personDeleteTitle(String name);

  /// No description provided for @personDeleteLoss.
  ///
  /// In ar, this message translates to:
  /// **'عليه {amount}. إذا حذفته يُسجَّل المبلغ خسارة.'**
  String personDeleteLoss(String amount);

  /// No description provided for @personDeleteGain.
  ///
  /// In ar, this message translates to:
  /// **'له {amount} عندك. إذا حذفته يُسجَّل المبلغ ربحاً.'**
  String personDeleteGain(String amount);

  /// No description provided for @personDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'يختفي من قوائمك، ويمكنك استرجاعه من «المحذوفين» في صفحة المزيد.'**
  String get personDeleteBody;

  /// No description provided for @deletedTitle.
  ///
  /// In ar, this message translates to:
  /// **'المحذوفين'**
  String get deletedTitle;

  /// No description provided for @deletedHint.
  ///
  /// In ar, this message translates to:
  /// **'من حذفتهم، ويمكن استرجاعهم'**
  String get deletedHint;

  /// No description provided for @deletedEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محذوفون'**
  String get deletedEmpty;

  /// No description provided for @deletedRestore.
  ///
  /// In ar, this message translates to:
  /// **'استرجاع'**
  String get deletedRestore;

  /// No description provided for @deletedRestored.
  ///
  /// In ar, this message translates to:
  /// **'رجع {name}. يظهر بعد المزامنة.'**
  String deletedRestored(String name);

  /// No description provided for @deletedLoss.
  ///
  /// In ar, this message translates to:
  /// **'خسارة {amount}'**
  String deletedLoss(String amount);

  /// No description provided for @deletedGain.
  ///
  /// In ar, this message translates to:
  /// **'ربح {amount}'**
  String deletedGain(String amount);

  /// No description provided for @reportWrittenOff.
  ///
  /// In ar, this message translates to:
  /// **'ديون مشطوبة (خسارة)'**
  String get reportWrittenOff;

  /// No description provided for @reportForgiven.
  ///
  /// In ar, this message translates to:
  /// **'أرباح من حسابات محذوفة'**
  String get reportForgiven;

  /// No description provided for @entryRefused.
  ///
  /// In ar, this message translates to:
  /// **'لم يُقبل — غير محسوب'**
  String get entryRefused;

  /// No description provided for @backupTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية'**
  String get backupTitle;

  /// No description provided for @backupHint.
  ///
  /// In ar, this message translates to:
  /// **'احفظ ملفاً بكل بياناتك على الواتساب أو Drive'**
  String get backupHint;

  /// No description provided for @backupSubject.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية من زاده-دفتر'**
  String get backupSubject;

  /// No description provided for @backupShareText.
  ///
  /// In ar, this message translates to:
  /// **'نسخة احتياطية من دفتري. احتفظ بها ولا تعدّلها.'**
  String get backupShareText;

  /// No description provided for @backupFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء النسخة الاحتياطية، حاول مرة أخرى'**
  String get backupFailed;

  /// No description provided for @reminderDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّ'**
  String get reminderDone;

  /// No description provided for @reminderWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'مراسلة على الواتساب'**
  String get reminderWhatsapp;

  /// No description provided for @pickPersonTitle.
  ///
  /// In ar, this message translates to:
  /// **'على من؟'**
  String get pickPersonTitle;

  /// No description provided for @pickTraderTitle.
  ///
  /// In ar, this message translates to:
  /// **'من أي تاجر؟'**
  String get pickTraderTitle;

  /// No description provided for @pickPersonSearch.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو الجوال'**
  String get pickPersonSearch;

  /// No description provided for @pickPersonNew.
  ///
  /// In ar, this message translates to:
  /// **'زبون جديد'**
  String get pickPersonNew;

  /// No description provided for @pickPersonNewP.
  ///
  /// In ar, this message translates to:
  /// **'شخص جديد'**
  String get pickPersonNewP;

  /// No description provided for @personTookP.
  ///
  /// In ar, this message translates to:
  /// **'أخذ مني'**
  String get personTookP;

  /// No description provided for @personPaidP.
  ///
  /// In ar, this message translates to:
  /// **'سدّد لي'**
  String get personPaidP;

  /// No description provided for @personBalanceTitleP.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد بينكما'**
  String get personBalanceTitleP;

  /// No description provided for @kindPersonP.
  ///
  /// In ar, this message translates to:
  /// **'شخص'**
  String get kindPersonP;

  /// No description provided for @cashPersonPaymentP.
  ///
  /// In ar, this message translates to:
  /// **'دفعة لشخص'**
  String get cashPersonPaymentP;

  /// No description provided for @pickTraderNew.
  ///
  /// In ar, this message translates to:
  /// **'تاجر جديد'**
  String get pickTraderNew;

  /// No description provided for @pickPersonNone.
  ///
  /// In ar, this message translates to:
  /// **'لا أحد بهذا الاسم'**
  String get pickPersonNone;

  /// No description provided for @quickRate.
  ///
  /// In ar, this message translates to:
  /// **'{symbol}1 = {rate}'**
  String quickRate(String symbol, String rate);

  /// No description provided for @quickRateMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سعر اليوم'**
  String get quickRateMissing;

  /// No description provided for @quickRateTitle.
  ///
  /// In ar, this message translates to:
  /// **'سعر {currency} اليوم بـ {books}'**
  String quickRateTitle(String currency, String books);

  /// No description provided for @quickRateHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً 3.65'**
  String get quickRateHint;

  /// No description provided for @debtLimitTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدّ الدين خلال الشهر'**
  String get debtLimitTitle;

  /// No description provided for @debtLimitNone.
  ///
  /// In ar, this message translates to:
  /// **'غير محدّد'**
  String get debtLimitNone;

  /// No description provided for @debtLimitHint.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه عند اقتراب الزبون من الحد'**
  String get debtLimitHint;

  /// No description provided for @debtLimitSheetHint.
  ///
  /// In ar, this message translates to:
  /// **'أقصى ما تريد أن يأخذه الزبون الواحد دَيناً في الشهر. يُحسب من أول الشهر، ويبدأ من الصفر كل شهر.'**
  String get debtLimitSheetHint;

  /// No description provided for @debtLimitNote.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه فقط: لا يمنع تسجيل أي دين. يظهر التحذير بالأصفر عند 80% وبالأحمر عند 100%.'**
  String get debtLimitNote;

  /// No description provided for @debtLimitSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get debtLimitSave;

  /// No description provided for @balanceBefore.
  ///
  /// In ar, this message translates to:
  /// **'رصيد سابق قبل {date}'**
  String balanceBefore(String date);

  /// No description provided for @balanceBeforeAll.
  ///
  /// In ar, this message translates to:
  /// **'رصيد سابق'**
  String get balanceBeforeAll;

  /// No description provided for @subscriptionEndsToday.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي اشتراكك اليوم. تواصل معنا للتجديد.'**
  String get subscriptionEndsToday;

  /// No description provided for @subscriptionEndsIn.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{ينتهي اشتراكك غداً.} =2{ينتهي اشتراكك بعد يومين.} other{ينتهي اشتراكك بعد {days} أيام.}} تواصل معنا للتجديد.'**
  String subscriptionEndsIn(int days);

  /// No description provided for @subscriptionGrace.
  ///
  /// In ar, this message translates to:
  /// **'انتهى اشتراكك: تستطيع التسجيل حتى نهاية يوم {date} فقط.'**
  String subscriptionGrace(String date);

  /// No description provided for @subscriptionStoppedBody.
  ///
  /// In ar, this message translates to:
  /// **'توقف التسجيل لأن اشتراكك انتهى. بياناتك محفوظة، جدّد الاشتراك لتكمل.'**
  String get subscriptionStoppedBody;

  /// No description provided for @subscriptionRenewedBody.
  ///
  /// In ar, this message translates to:
  /// **'تم تجديد اشتراكك، تستطيع التسجيل من جديد.'**
  String get subscriptionRenewedBody;

  /// No description provided for @subscriptionNoticeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك زاده-دفتر'**
  String get subscriptionNoticeTitle;

  /// No description provided for @subscriptionSoonBody.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي اشتراكك خلال {days} أيام. جدّده حتى لا يتوقف التسجيل.'**
  String subscriptionSoonBody(int days);

  /// No description provided for @subscriptionTodayBody.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي اشتراكك اليوم. جدّده حتى لا يتوقف التسجيل.'**
  String get subscriptionTodayBody;

  /// No description provided for @debtLimitClear.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحد'**
  String get debtLimitClear;

  /// No description provided for @debtLimitInvalid.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغاً صحيحاً'**
  String get debtLimitInvalid;

  /// No description provided for @debtLimitStrip.
  ///
  /// In ar, this message translates to:
  /// **'حد الشهر'**
  String get debtLimitStrip;

  /// No description provided for @debtLimitReachedNote.
  ///
  /// In ar, this message translates to:
  /// **'وصل الحد. تأكد قبل أن تزيد عليه.'**
  String get debtLimitReachedNote;

  /// No description provided for @debtLimitBadge.
  ///
  /// In ar, this message translates to:
  /// **'وصل الحد'**
  String get debtLimitBadge;

  /// No description provided for @debtLimitWarn.
  ///
  /// In ar, this message translates to:
  /// **'هذا الدين سيجعل {name} {after} من {limit} هذا الشهر ({percent}%). تجاوز الحد، ويمكنك المتابعة.'**
  String debtLimitWarn(String name, String after, String limit, int percent);

  /// No description provided for @actionStatementPdf.
  ///
  /// In ar, this message translates to:
  /// **'كشف PDF'**
  String get actionStatementPdf;

  /// No description provided for @statementLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'آخر شهر'**
  String get statementLastMonth;

  /// No description provided for @statementThreeMonths.
  ///
  /// In ar, this message translates to:
  /// **'3 شهور'**
  String get statementThreeMonths;

  /// No description provided for @statementAll.
  ///
  /// In ar, this message translates to:
  /// **'الكشف كله'**
  String get statementAll;

  /// No description provided for @statementFrom.
  ///
  /// In ar, this message translates to:
  /// **'من تاريخ'**
  String get statementFrom;

  /// No description provided for @statementFromStart.
  ///
  /// In ar, this message translates to:
  /// **'من أول حركة'**
  String get statementFromStart;

  /// No description provided for @statementTo.
  ///
  /// In ar, this message translates to:
  /// **'إلى تاريخ'**
  String get statementTo;

  /// No description provided for @statementOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'هذه المدة موجودة على الجوال، فيعمل بدون إنترنت.'**
  String get statementOnPhone;

  /// No description provided for @statementNeedsInternet.
  ///
  /// In ar, this message translates to:
  /// **'فيها ما هو أقدم من 3 شهور، ويحتاج إنترنت.'**
  String get statementNeedsInternet;

  /// No description provided for @statementPrepare.
  ///
  /// In ar, this message translates to:
  /// **'تجهيز التقرير PDF'**
  String get statementPrepare;

  /// No description provided for @statementAsText.
  ///
  /// In ar, this message translates to:
  /// **'أو أرسله رسالة نصية على واتساب'**
  String get statementAsText;

  /// No description provided for @statementPreparing.
  ///
  /// In ar, this message translates to:
  /// **'جاري تجهيز التقرير…'**
  String get statementPreparing;

  /// No description provided for @statementProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} حركة'**
  String statementProgress(int done, int total);

  /// No description provided for @statementReady.
  ///
  /// In ar, this message translates to:
  /// **'التقرير جاهز'**
  String get statementReady;

  /// No description provided for @statementSendWhatsapp.
  ///
  /// In ar, this message translates to:
  /// **'إرسال على واتساب'**
  String get statementSendWhatsapp;

  /// No description provided for @statementOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح / حفظ / طباعة'**
  String get statementOpen;

  /// No description provided for @statementAnother.
  ///
  /// In ar, this message translates to:
  /// **'اختيار مدة أخرى'**
  String get statementAnother;

  /// No description provided for @statementIssued.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإصدار: {date}'**
  String statementIssued(String date);

  /// No description provided for @statementPeriod.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get statementPeriod;

  /// No description provided for @statementPeriodRange.
  ///
  /// In ar, this message translates to:
  /// **'من {from} إلى {to}'**
  String statementPeriodRange(String from, String to);

  /// No description provided for @statementPeriodAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الحساب حتى {to}'**
  String statementPeriodAll(String to);

  /// No description provided for @statementDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get statementDate;

  /// No description provided for @statementDescription.
  ///
  /// In ar, this message translates to:
  /// **'البيان'**
  String get statementDescription;

  /// No description provided for @statementDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين'**
  String get statementDebt;

  /// No description provided for @statementOpening.
  ///
  /// In ar, this message translates to:
  /// **'رصيد سابق (كل ما قبله)'**
  String get statementOpening;

  /// No description provided for @statementPeriodTotal.
  ///
  /// In ar, this message translates to:
  /// **'مجموع المدة'**
  String get statementPeriodTotal;

  /// No description provided for @statementDue.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب من الزبون حتى {date}'**
  String statementDue(String date);

  /// No description provided for @statementDueTrader.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب للتاجر حتى {date}'**
  String statementDueTrader(String date);

  /// No description provided for @statementCredit.
  ///
  /// In ar, this message translates to:
  /// **'رصيد لصالح الزبون'**
  String get statementCredit;

  /// No description provided for @statementCreditTrader.
  ///
  /// In ar, this message translates to:
  /// **'رصيد لنا عند التاجر'**
  String get statementCreditTrader;

  /// No description provided for @statementFooter.
  ///
  /// In ar, this message translates to:
  /// **'صدر من تطبيق زاده-دفتر'**
  String get statementFooter;

  /// No description provided for @reminderSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكير تحصيل الديون'**
  String get reminderSettingsTitle;

  /// No description provided for @reminderSettingsTime.
  ///
  /// In ar, this message translates to:
  /// **'وقت التذكير'**
  String get reminderSettingsTime;

  /// No description provided for @reminderSettingsTimeHint.
  ///
  /// In ar, this message translates to:
  /// **'الساعة {time}، في اليوم الذي تحدده للزبون'**
  String reminderSettingsTimeHint(String time);

  /// No description provided for @reminderSettingsList.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد التحصيل'**
  String get reminderSettingsList;

  /// No description provided for @reminderSettingsListHint.
  ///
  /// In ar, this message translates to:
  /// **'لإضافة موعد: افتح صفحة الزبون ثم «تذكير بالتحصيل»'**
  String get reminderSettingsListHint;

  /// No description provided for @backupExcel.
  ///
  /// In ar, this message translates to:
  /// **'Excel'**
  String get backupExcel;

  /// No description provided for @backupExcelHint.
  ///
  /// In ar, this message translates to:
  /// **'جدول تفتحه وتقرأه وتطبعه: الأشخاص وأرصدتهم، وكل الحركات'**
  String get backupExcelHint;

  /// No description provided for @backupJson.
  ///
  /// In ar, this message translates to:
  /// **'JSON'**
  String get backupJson;

  /// No description provided for @backupJsonHint.
  ///
  /// In ar, this message translates to:
  /// **'الملف الكامل للنظام، للدعم أو للاسترجاع'**
  String get backupJsonHint;

  /// No description provided for @backupExport.
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get backupExport;

  /// No description provided for @backupPreparing.
  ///
  /// In ar, this message translates to:
  /// **'جاري تجهيز النسخة…'**
  String get backupPreparing;

  /// No description provided for @backupProgress.
  ///
  /// In ar, this message translates to:
  /// **'{done} من {total} قيد'**
  String backupProgress(int done, int total);

  /// No description provided for @backupReady.
  ///
  /// In ar, this message translates to:
  /// **'النسخة جاهزة'**
  String get backupReady;

  /// No description provided for @backupCounts.
  ///
  /// In ar, this message translates to:
  /// **'{people} شخص · {entries} قيد'**
  String backupCounts(int people, int entries);

  /// No description provided for @backupPartial.
  ///
  /// In ar, this message translates to:
  /// **'فيها كل الأشخاص وأرصدتهم، والحركات من {day}.'**
  String backupPartial(String day);

  /// No description provided for @backupShare.
  ///
  /// In ar, this message translates to:
  /// **'حفظ أو إرسال'**
  String get backupShare;

  /// No description provided for @backupSaveOnPhone.
  ///
  /// In ar, this message translates to:
  /// **'حفظ على الجوال'**
  String get backupSaveOnPhone;

  /// No description provided for @backupSaved.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت النسخة في التنزيلات: {path}'**
  String backupSaved(String path);

  /// No description provided for @backupSavedPicked.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت النسخة في المكان الذي اخترته'**
  String get backupSavedPicked;

  /// No description provided for @noticesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get noticesTitle;

  /// No description provided for @noticesReadAll.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get noticesReadAll;

  /// No description provided for @noticesClearAll.
  ///
  /// In ar, this message translates to:
  /// **'مسح الكل'**
  String get noticesClearAll;

  /// No description provided for @noticesToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get noticesToday;

  /// No description provided for @noticesOlder.
  ///
  /// In ar, this message translates to:
  /// **'أقدم'**
  String get noticesOlder;

  /// No description provided for @noticesEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا إشعارات'**
  String get noticesEmpty;

  /// No description provided for @noticesEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد التحصيل وتنبيهات الاشتراك تظهر هنا، حتى بعد أن تمسحها من شريط الجوال.'**
  String get noticesEmptyHint;

  /// No description provided for @noticeCollect.
  ///
  /// In ar, this message translates to:
  /// **'موعد تحصيل: {name}'**
  String noticeCollect(String name);

  /// No description provided for @noticeCollectBody.
  ///
  /// In ar, this message translates to:
  /// **'عليه {amount} · اضغط لفتح صفحته'**
  String noticeCollectBody(String amount);

  /// No description provided for @noticeSoon.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{ينتهي اشتراكك غداً} =2{ينتهي اشتراكك بعد يومين} other{ينتهي اشتراكك بعد {days} أيام}}'**
  String noticeSoon(int days);

  /// No description provided for @noticeRenewHint.
  ///
  /// In ar, this message translates to:
  /// **'جدّده حتى لا يتوقف التسجيل.'**
  String get noticeRenewHint;

  /// No description provided for @noticeStopped.
  ///
  /// In ar, this message translates to:
  /// **'توقف التسجيل'**
  String get noticeStopped;

  /// No description provided for @noticeRenewed.
  ///
  /// In ar, this message translates to:
  /// **'تم تجديد اشتراكك'**
  String get noticeRenewed;

  /// No description provided for @noticeRejected.
  ///
  /// In ar, this message translates to:
  /// **'قيد لم يقبله السيرفر'**
  String get noticeRejected;

  /// No description provided for @noticeRejectedHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لمعرفة السبب'**
  String get noticeRejectedHint;

  /// No description provided for @noticeContact.
  ///
  /// In ar, this message translates to:
  /// **'تواصل معنا على واتساب'**
  String get noticeContact;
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
