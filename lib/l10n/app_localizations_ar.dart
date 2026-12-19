// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'زاده-دفتر';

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

  @override
  String get errNetwork =>
      'لا يوجد اتصال بالإنترنت. تأكد من الشبكة وحاول مرة أخرى.';

  @override
  String get errTimeout => 'الاتصال بطيء وانتهت المهلة. حاول مرة أخرى.';

  @override
  String get errInvalidCredentials =>
      'رقم الجوال أو البريد أو كلمة السر غير صحيحة.';

  @override
  String get errTenantSuspended =>
      'تم إيقاف هذا النشاط التجاري. تواصل مع الدعم.';

  @override
  String get errDeviceTaken =>
      'هذا الهاتف مسجَّل لحساب آخر. امسح بيانات التطبيق من إعدادات الهاتف ثم أعد المحاولة، أو اطلب من الدعم فصل الجهاز.';

  @override
  String get errDeviceLimit => 'وصلت إلى الحد الأقصى من الأجهزة في اشتراكك.';

  @override
  String get errDeviceRevoked =>
      'تم إزالة هذا الهاتف من حسابك. سجّل الدخول من جديد.';

  @override
  String get errRateLimited => 'محاولات كثيرة. انتظر قليلاً ثم أعد المحاولة.';

  @override
  String get errTenantSelection =>
      'حسابك مرتبط بأكثر من نشاط تجاري، وهذا غير مدعوم في التطبيق بعد.';

  @override
  String get errUnsentData =>
      'لديك بيانات لم تُرسل بعد. اتصل بالإنترنت وانتظر المزامنة ثم حاول مرة أخرى.';

  @override
  String errOtherBusinessUnsent(String business) {
    return 'على هذا الهاتف قيود لم تُرسل بعد لدفتر «$business». ادخل بحسابه واتركه يتزامن أولاً.';
  }

  @override
  String get errUpgradeRequired => 'يلزم تحديث التطبيق للمتابعة.';

  @override
  String get errGeneric => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginSubtitle => 'ادخل بحساب نشاطك التجاري';

  @override
  String get loginEmail => 'رقم الجوال أو البريد الإلكتروني';

  @override
  String get loginPassword => 'كلمة السر';

  @override
  String get changePasswordTitle => 'غيّر كلمة السر';

  @override
  String get changePasswordHint =>
      'كلمة السر التي معك مؤقتة. اختر كلمة سر جديدة قبل أن تبدأ.';

  @override
  String get changePasswordCurrent => 'كلمة السر الحالية (المؤقتة)';

  @override
  String get changePasswordNew => 'كلمة السر الجديدة';

  @override
  String get changePasswordConfirm => 'أعد كتابة كلمة السر الجديدة';

  @override
  String get changePasswordTooShort => '8 أحرف على الأقل';

  @override
  String get changePasswordMismatch => 'الكلمتان غير متطابقتين';

  @override
  String get changePasswordSame => 'اختر كلمة مختلفة عن الحالية';

  @override
  String get changePasswordSave => 'حفظ ومتابعة';

  @override
  String get changePasswordRejected =>
      'كلمة السر الحالية غير صحيحة، أو الجديدة ضعيفة. جرّب كلمة أطول فيها أرقام وحروف.';

  @override
  String get loginButton => 'دخول';

  @override
  String get loginFieldRequired => 'هذا الحقل مطلوب';

  @override
  String get loginNeedsInternet =>
      'الدخول يحتاج إنترنت أول مرة، وبعدها يعمل التطبيق بدونه.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navRecords => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get syncUpToDate => 'محدّث';

  @override
  String get syncSyncing => 'جاري المزامنة...';

  @override
  String get syncOffline => 'لا يوجد اتصال';

  @override
  String syncPending(int count) {
    return '$count بانتظار الرفع';
  }

  @override
  String get syncFailed => 'تعذّرت المزامنة';

  @override
  String get syncRevoked => 'تم إزالة هذا الهاتف. بياناتك محفوظة للقراءة فقط.';

  @override
  String syncLastAt(String time) {
    return 'آخر مزامنة $time';
  }

  @override
  String get syncNever => 'لم تتم المزامنة بعد';

  @override
  String get syncServerDown => 'السيرفر لا يردّ';

  @override
  String get catchUpTitle => 'جارٍ تحديث دفترك';

  @override
  String get catchUpSub =>
      'نجلب آخر الحركات والأرصدة من السيرفر، حتى لا ترى رصيداً قديماً.';

  @override
  String get catchUpPreparing => 'نجهّز دفترك…';

  @override
  String catchUpCount(String done, String total) {
    return '$done من $total حركة';
  }

  @override
  String catchUpCountOnly(String done) {
    return 'وصل $done تغييراً';
  }

  @override
  String catchUpEta(int minutes) {
    return 'باقٍ حوالي $minutes د';
  }

  @override
  String get catchUpEtaLess => 'باقٍ أقل من دقيقة';

  @override
  String get catchUpPaused => 'متوقف مؤقتاً';

  @override
  String get catchUpFoot =>
      'إذا انقطع النت يكمل من حيث توقف، ولا يضيع شيء سجّلته على هذا الجوال.';

  @override
  String get catchUpServerTitle => 'السيرفر بطيء الآن';

  @override
  String get catchUpServerBody =>
      'جوالك متصل بالإنترنت، لكن السيرفر لم يردّ بعد. نعيد المحاولة بعد قليل…';

  @override
  String get catchUpOfflineTitle => 'انقطع الإنترنت';

  @override
  String get catchUpOfflineBody => 'نكمل من حيث توقفنا حين يعود الاتصال.';

  @override
  String get catchUpFailedTitle => 'تعذّر التحديث';

  @override
  String catchUpFailedBody(String code) {
    return 'نعيد المحاولة بعد قليل… ($code)';
  }

  @override
  String get catchUpRetry => 'أعد المحاولة الآن';

  @override
  String get catchUpSkip => 'متابعة بدون تحديث';

  @override
  String get catchUpSkipHint =>
      '«متابعة بدون تحديث» تفتح الدفتر بآخر ما وصل، مع تنبيه أن الأرصدة قد لا تكون محدّثة.';

  @override
  String get catchUpStale => 'الأرصدة قد لا تكون محدّثة';

  @override
  String get catchUpResume => 'أكمل التحديث';

  @override
  String get homeToday => 'اليوم';

  @override
  String homeTodayCount(int count) {
    return '$count حوالة';
  }

  @override
  String get homeUnconfirmed => 'غير مؤكدة';

  @override
  String get homeDebts => 'الديون';

  @override
  String get homeAdd => 'إضافة';

  @override
  String get homeCapture => 'تصوير';

  @override
  String get homeSampleNote => 'أرقام تجريبية، سنربطها بسجلّك قريباً.';

  @override
  String get settingsAccount => 'الحساب';

  @override
  String get settingsLogout => 'تسجيل الخروج';

  @override
  String get settingsLogoutTitle => 'تسجيل الخروج؟';

  @override
  String get settingsLogoutBody =>
      'يبقى دفترك على هذا الهاتف، ويفتح كما هو عند دخولك بنفس الحساب. ما لم يُرسل بعد يُرسَل عند الدخول.';

  @override
  String get settingsLogoutErase => 'خروج ومسح الدفتر';

  @override
  String get cancel => 'إلغاء';

  @override
  String get captureHomeTitle => 'تصوير الدفتر';

  @override
  String captureRemaining(int left, int limit) {
    return 'باقي اليوم: $left من $limit';
  }

  @override
  String get captureHint => 'صوّر الصفحة كاملة في ضوء واضح';

  @override
  String get captureKeptOffline =>
      'لا يوجد إنترنت. حفظنا الصورة وسنرسلها عند الاتصال';

  @override
  String get pageStatusWaiting => 'بانتظار الإنترنت';

  @override
  String get pageStatusNotNotebook => 'ليست صفحة دفتر';

  @override
  String get pageNotNotebookBody =>
      'لم نجد فيها أسماء ومبالغ. صوّر صفحة من دفتر الديون.';

  @override
  String get pageBusyHint => 'أكمل شغلك، ستظهر هنا عند الانتهاء';

  @override
  String get pageShootAgain => 'صوّر من جديد';

  @override
  String get pageDelete => 'احذف الصورة';

  @override
  String get reviewRowDoubt => '⚠ تأكّد من هذا السطر';

  @override
  String get reviewRowSkipped => 'لن يُحفظ';

  @override
  String get setupTitle => 'إعداد دفترك';

  @override
  String get setupChooseType => 'ماذا تسجّل في دفترك؟';

  @override
  String get setupPayments => 'حوالات ومدفوعات';

  @override
  String get setupPaymentsHint => 'ما يصلك من الناس: حوالات، دفعات، قبض.';

  @override
  String get setupDebts => 'ديون';

  @override
  String get setupDebtsHint => 'ما يستدينه زبائنك منك، وما يسدّدونه.';

  @override
  String get setupColumnsTitle => 'أعمدة الدفتر';

  @override
  String get setupColumnsHint => 'غيّر الأسماء كما تحب، وأخفِ ما لا تحتاجه.';

  @override
  String get setupLockedColumn => 'أساسي';

  @override
  String get setupExtraTitle => 'أعمدة إضافية (نص)';

  @override
  String setupExtraHint(int max) {
    return 'مثل: رقم الطاولة، اسم الموظف. حتى $max أعمدة.';
  }

  @override
  String get setupExtraAdd => 'إضافة عمود';

  @override
  String get setupExtraLabel => 'اسم العمود';

  @override
  String get setupShowTime => 'إظهار وقت الإدخال';

  @override
  String get setupWarning =>
      'بعد التأكيد لا يمكنك تعديل الأعمدة بنفسك. راجعها جيداً.';

  @override
  String get setupConfirm => 'تأكيد وبدء التسجيل';

  @override
  String get setupBack => 'تغيير النوع';

  @override
  String get errLedgerInvalid =>
      'الأعمدة غير صالحة. راجع الأسماء وحاول مرة أخرى.';

  @override
  String get captureDate => 'تاريخ الصفحة';

  @override
  String get captureDateToday => 'اليوم';

  @override
  String get captureUpload => 'إرسال الصفحة للقراءة';

  @override
  String get captureUploading => 'جاري إرسال الصفحة...';

  @override
  String get captureUploaded => 'أُرسلت الصفحة وسنقرأها الآن';

  @override
  String get captureUploadRetry => 'أعد المحاولة';

  @override
  String get errCaptureLimit =>
      'وصلت إلى حد الصفحات لهذا الشهر. الإدخال اليدوي يعمل كالمعتاد.';

  @override
  String get errCaptureLimitDaily =>
      'وصلت إلى حد الصفحات لليوم. جرّب غداً أو أدخل يدوياً.';

  @override
  String get errCaptureNotInPlan => 'قراءة الصفحات غير متاحة في اشتراكك.';

  @override
  String get errNotReady => 'الصفحة غير جاهزة بعد.';

  @override
  String get homePages => 'صفحاتي';

  @override
  String pageOf(String date) {
    return 'صفحة $date';
  }

  @override
  String get pageStatusQueued => 'بانتظار القراءة';

  @override
  String get pageStatusProcessing => 'جاري القراءة...';

  @override
  String get pageStatusReady => 'جاهزة للمراجعة';

  @override
  String get pageStatusFailed => 'تعذّرت القراءة';

  @override
  String get pageStatusCommitted => 'محفوظة';

  @override
  String get pageStatusUndone => 'ملغاة';

  @override
  String get pageStatusDiscarded => 'مُهملة';

  @override
  String get pageReview => 'مراجعة';

  @override
  String get pageRetry => 'إعادة القراءة';

  @override
  String get pageUndo => 'تراجع';

  @override
  String get pageUndoTitle => 'التراجع عن هذه الصفحة؟';

  @override
  String get pageUndoBody => 'ستُلغى كل القيود التي أنشأتها هذه الصفحة.';

  @override
  String get reviewTitle => 'مراجعة الصفحة';

  @override
  String get reviewLoading => 'جاري تحميل نتيجة القراءة...';

  @override
  String reviewSave(int count) {
    return 'حفظ $count قيد';
  }

  @override
  String get reviewNothingSelected => 'اختر قيداً واحداً على الأقل';

  @override
  String reviewRowNumber(int n) {
    return 'سطر $n';
  }

  @override
  String get reviewFieldName => 'الاسم';

  @override
  String get reviewFieldCustomer => 'الزبون';

  @override
  String get reviewFieldPhone => 'الجوال';

  @override
  String get reviewFieldAmount => 'المبلغ';

  @override
  String get reviewFieldNote => 'ملاحظة';

  @override
  String get reviewFieldDate => 'التاريخ';

  @override
  String get reviewRowAlready => 'مسجّل سابقاً';

  @override
  String get reviewRowCrossed => 'مشطوب في الدفتر';

  @override
  String get reviewRowRestore => 'أعده';

  @override
  String get reviewWarnRepeat => 'هذه الصفحة تبدو مكررة لصفحة سبق تصويرها.';

  @override
  String reviewWarnWrongDate(String date) {
    return 'قد تكون الصفحة ليوم $date.';
  }

  @override
  String get reviewUseDate => 'استخدم هذا التاريخ لكل الأسطر';

  @override
  String reviewWarnWritten(String date) {
    return 'مكتوب في الصفحة تاريخ $date.';
  }

  @override
  String get reviewContinuation => 'هذه تكملة لصفحة سابقة.';

  @override
  String get reviewAmountInvalid => 'اكتب مبلغاً صحيحاً';

  @override
  String get reviewCustomerRequired => 'اسم الزبون مطلوب';

  @override
  String get unknownName => 'بدون اسم';

  @override
  String get ledgerSearch => 'بحث بالاسم أو الجوال';

  @override
  String get ledgerRange => 'نطاق التاريخ';

  @override
  String get ledgerAllDays => 'كل الأيام';

  @override
  String get ledgerEmpty => 'لا توجد قيود';

  @override
  String get entryDuplicateBadge => 'مشتبه بتكرار';

  @override
  String get entryKindDebt => 'دين';

  @override
  String get entryKindRepayment => 'سداد';

  @override
  String get entryNewTitle => 'إضافة دفعة';

  @override
  String get entryNewDebt => 'إضافة دين';

  @override
  String get entryNewRepayment => 'تسجيل سداد';

  @override
  String get entryEditTitle => 'تعديل القيد';

  @override
  String get entrySave => 'حفظ';

  @override
  String get entryTime => 'الوقت';

  @override
  String get entryCurrency => 'العملة';

  @override
  String get entryAmountLabel => 'المبلغ';

  @override
  String get entryDetailsTitle => 'تفاصيل القيد';

  @override
  String get entryEdit => 'تعديل';

  @override
  String get entryVoid => 'إلغاء القيد';

  @override
  String get entryRestore => 'استعادة القيد';

  @override
  String get entryVoidedDone => 'أُلغي القيد';

  @override
  String get entryUndo => 'تراجع';

  @override
  String get entryVoidTitle => 'إلغاء هذا القيد؟';

  @override
  String get entryVoidBody =>
      'ينتقل إلى «القيود الملغاة» في الإعدادات، وتستطيع استعادته أو تعديله أو حذفه نهائياً من هناك.';

  @override
  String get entrySourceCapture => 'من صفحة مصوّرة';

  @override
  String get entrySourceManual => 'إدخال يدوي';

  @override
  String get entrySourceTill => 'من الكاشير (مجموع اليوم)';

  @override
  String get entryDuplicateTitle => 'قد يكون هذا القيد مكرراً';

  @override
  String get entryDuplicateKeep => 'ليس مكرراً، أبقِه';

  @override
  String get entryDuplicateDiscard => 'مكرر، احذفه';

  @override
  String get entryDuplicateMerge => 'ادمجهما';

  @override
  String get customersTitle => 'الزبائن';

  @override
  String get customersOnlyOwing => 'عليهم دين';

  @override
  String get customersEmpty => 'لا يوجد زبائن';

  @override
  String customerOwes(String amount) {
    return 'عليه $amount';
  }

  @override
  String get customerSettled => 'مسدّد';

  @override
  String customerCredit(String amount) {
    return 'له رصيد $amount';
  }

  @override
  String get customerBalance => 'الرصيد';

  @override
  String get customerEntries => 'القيود';

  @override
  String get customerPayAll => 'سداد كامل';

  @override
  String get homeCustomers => 'الزبائن';

  @override
  String ledgerNeedsInternet(int days) {
    return 'هذا العرض يحتاج إنترنت، لأن بياناته أقدم من آخر $days يوماً المحفوظة على هاتفك.';
  }

  @override
  String get ledgerRetry => 'أعد المحاولة';

  @override
  String get ledgerFromServer => 'من الإنترنت، ولا تُحفظ على هاتفك';

  @override
  String get customerOlder => 'عرض القيود الأقدم';

  @override
  String get customerOlderTitle => 'قيود أقدم (من الإنترنت)';

  @override
  String get settingsBusiness => 'النشاط التجاري';

  @override
  String get settingsLedgerType => 'نوع الدفتر';

  @override
  String get settingsLedgerPayments => 'حوالات ومدفوعات';

  @override
  String get settingsLedgerDebts => 'ديون';

  @override
  String get settingsLedgerNotSet => 'لم يُعدّ بعد';

  @override
  String get settingsCurrency => 'العملة';

  @override
  String get settingsLocalDays => 'المحفوظ على هاتفك';

  @override
  String get settingsLocalAll => 'كل الحركات من أول يوم';

  @override
  String settingsLocalDaysValue(int days) {
    return 'آخر $days يوماً';
  }

  @override
  String get settingsAppVersion => 'إصدار التطبيق';

  @override
  String get syncSuspended => 'تم إيقاف هذا النشاط التجاري. تواصل مع الدعم.';

  @override
  String get syncUpgrade => 'يلزم تحديث التطبيق لمتابعة المزامنة.';

  @override
  String get errSubscriptionInactive =>
      'انتهى اشتراكك: تستطيع عرض بياناتك فقط. جدّد الاشتراك لتسجيل قيود جديدة، وما سجّلته قبل الانتهاء محفوظ ويُرسل.';

  @override
  String get navCash => 'دفتر النقدية';

  @override
  String get navDebts => 'دفتر الديون';

  @override
  String get navMore => 'المزيد';

  @override
  String get cashBalance => 'الرصيد';

  @override
  String get cashIncome => 'الدخل';

  @override
  String get cashExpense => 'المصروف';

  @override
  String get cashAddIncome => 'دخل';

  @override
  String get cashAddExpense => 'مصروف';

  @override
  String get cashRecent => 'المعاملات';

  @override
  String get cashRecentEmpty => 'لا معاملات بعد. سجّل أول دخل أو مصروف.';

  @override
  String get entryKindIncome => 'دخل';

  @override
  String get entryKindExpense => 'مصروف';

  @override
  String get entryNewIncome => 'دخل جديد';

  @override
  String get entryNewExpenseTitle => 'مصروف جديد';

  @override
  String get entryNoteHint => 'ماذا كان؟';

  @override
  String get settingsCurrencies => 'العملات';

  @override
  String get settingsCurrenciesHelp =>
      'اختر حتى 3 عملات تتعامل بها. الأولى هي الافتراضية وتظهر مسبقاً في كل قيد.';

  @override
  String get currencyDefault => 'الافتراضية';

  @override
  String get currencyMakeDefault => 'اجعلها افتراضية';

  @override
  String get currencyMaxReached => 'الحد الأقصى 3 عملات';

  @override
  String get customerBalancesNone => 'لا ديون';

  @override
  String get entryDateLabel => 'التاريخ';

  @override
  String get customersOwedToYou => 'ديون لك عند العملاء';

  @override
  String get setupWelcome => 'مرحباً! جهّز دفترك';

  @override
  String get setupCurrenciesTitle => 'بأي عملة تتعامل؟';

  @override
  String get setupOpeningTitle => 'كم في الدرج الآن؟';

  @override
  String get setupOpeningHelp =>
      'اختياري. منه يبدأ رصيدك النقدي، ثم يزيد بالدخل وينقص بالمصروف.';

  @override
  String get setupOpeningField => 'النقد الحالي';

  @override
  String get setupStart => 'ابدأ';

  @override
  String get errCaptureDisabled =>
      'قراءة الصور متوقفة مؤقتاً. الإدخال اليدوي يعمل كالمعتاد.';

  @override
  String get reviewConfirm => 'تأكيد';

  @override
  String get reviewConfirmed => 'تم التأكيد';

  @override
  String reviewWrittenInNotebook(String text) {
    return 'المكتوب في الدفتر: $text';
  }

  @override
  String get reviewPickCustomer => 'من هو؟ اختر من زبائنك:';

  @override
  String reviewConfirmAll(int count) {
    return 'تأكيد الكل ($count)';
  }

  @override
  String reviewConfirmRest(int count) {
    return 'تأكيد المتبقي ($count)';
  }

  @override
  String reviewNeedConfirm(int count) {
    return 'أكّد $count سطراً للمتابعة';
  }

  @override
  String get reviewNewCustomer => 'عميل جديد سيُضاف إلى دفترك';

  @override
  String get reviewNotCustomer => 'ليس من زبائنك';

  @override
  String get reviewRowDelete => 'حذف السطر';

  @override
  String get reviewRowDeleted => 'محذوف، لن يُحفظ';

  @override
  String get reviewRowUndo => 'تراجع';

  @override
  String get reviewKindLabel => 'نوع السطر';

  @override
  String get reviewGuideTooltip => 'كيف أكتب الصفحة؟';

  @override
  String get guideTitle => 'كيف أكتب الصفحة؟';

  @override
  String get guideIntro =>
      'اكتب كل سطر مبلغاً وبجانبه ما تريد. النظام يقرأ المبلغ، ويعرف نوع السطر من كلمة واحدة تكتبها.';

  @override
  String get guideIncomeTitle => 'دخل نقدي';

  @override
  String get guideIncomeBody =>
      'اكتب المبلغ وأي كلام بجانبه ولا تضف كلمة خاصة. الكلام يصير ملاحظة. مثل: ٣٠ حجات شكولاتة';

  @override
  String get guideExpenseTitle => 'مصروف';

  @override
  String get guideExpenseBody =>
      'اكتب كلمة «مصروف» بجانب المبلغ، فيُخصم من رصيد النقدية. مثل: ٥٠ كهرباء مصروف';

  @override
  String get guideDebtTitle => 'دين على عميل';

  @override
  String get guideDebtBody =>
      'اكتب «دين على» ثم اسم العميل. يُضاف إلى دفتر الديون ولا يدخل في النقدية. مثل: ١٠ دين على محمد مخيمر';

  @override
  String get guideRepaymentTitle => 'سداد دين';

  @override
  String get guideRepaymentBody =>
      'اكتب «سداد من» أو «دفع دين» أو «واصل» ثم اسم العميل. ينقص من دينه ويدخل النقدية. مثل: ٤ سداد من محمد مخيمر';

  @override
  String get guideCurrencyTitle => 'العملة';

  @override
  String get guideCurrencyBody =>
      'إن لم تكتب عملة فهي عملتك الافتراضية. اكتب اسم العملة أو رمزها بجانب المبلغ إن كانت عملة أخرى (دولار، دينار).';

  @override
  String get guideAfter =>
      'قبل الحفظ ترى كل سطر في بطاقة تبيّن مكانه، وتؤكده بنفسك.';

  @override
  String errEntriesLimit(int limit) {
    return 'وصلت إلى الحد الأقصى من القيود في باقتك المجانية ($limit قيداً). لا يُحذف شيء ولا يضيع، لكن لا يمكن إضافة قيود جديدة قبل ترقية الباقة.';
  }

  @override
  String get limitContactTitle => 'للترقية تواصل معنا على واتساب';

  @override
  String get limitContactNoNumber => 'تواصل معنا لنفعّل لك باقة مناسبة.';

  @override
  String get limitCopyNumber => 'نسخ الرقم';

  @override
  String get limitNumberCopied => 'تم نسخ الرقم';

  @override
  String get addCustomerTitle => 'إضافة عميل';

  @override
  String get addCustomerFromContacts => 'اختيار من جهات الاتصال';

  @override
  String get addCustomerName => 'الاسم';

  @override
  String get addCustomerPhone => 'رقم الجوال';

  @override
  String get addCustomerConfirm => 'تأكيد';

  @override
  String get addCustomerDenied =>
      'لم يُسمح بالوصول إلى جهات الاتصال. يمكنك كتابة الاسم والرقم بنفسك، أو السماح من إعدادات الهاتف.';

  @override
  String get addCustomerNameRequired => 'اكتب اسم العميل.';

  @override
  String get customersAddDebt => 'دين جديد';

  @override
  String get remindersTitle => 'تحصيل الديون';

  @override
  String get remindersSoon => 'قريباً';

  @override
  String get remindersToday => 'اليوم';

  @override
  String get remindersOld => 'قديم';

  @override
  String remindersWaiting(int n) {
    return '$n بانتظار التذكير';
  }

  @override
  String get remindersDueTotal => 'المستحق للتحصيل اليوم';

  @override
  String get reminderWhatsappShort => 'تذكير واتساب';

  @override
  String get remindersEmpty =>
      'لا تذكير هنا. افتح صفحة عميل عليه دين واختر «تذكير بالتحصيل».';

  @override
  String get reminderTitle => 'تذكير بالتحصيل';

  @override
  String get reminderNone => 'لا تذكير مجدول';

  @override
  String get reminderNextWeek => 'الأسبوع القادم';

  @override
  String get reminderNextMonth => 'الشهر القادم';

  @override
  String get reminderCustomDate => 'تاريخ مخصص';

  @override
  String get reminderClear => 'إلغاء التذكير';

  @override
  String get reminderNoPermission =>
      'لم يُسمح بالإشعارات: حُفظ التذكير في القائمة لكن لن يصلك إشعار. فعّلها من إعدادات الهاتف.';

  @override
  String get reviewKnownCustomer => 'زبون موجود في قائمتك';

  @override
  String get ledgerToday => 'اليوم';

  @override
  String get ledgerYesterday => 'أمس';

  @override
  String get ledgerWeekdays =>
      'الاثنين,الثلاثاء,الأربعاء,الخميس,الجمعة,السبت,الأحد';

  @override
  String get ledgerFilterAll => 'الكل';

  @override
  String ledgerDayIncome(String amount) {
    return 'دخل $amount';
  }

  @override
  String ledgerDayExpense(String amount) {
    return 'مصروف $amount';
  }

  @override
  String get ledgerFromPhoto => 'من صورة';

  @override
  String get navPaperAi => 'تصوير';

  @override
  String get paperAiWaiting => 'بانتظارك';

  @override
  String get paperAiDone => 'تم حفظها';

  @override
  String get paperAiShoot => 'صوّر ورقة';

  @override
  String get paperAiWaitingEmpty =>
      'لا توجد صفحات بانتظارك. صوّر صفحة من دفترك.';

  @override
  String get paperAiDoneEmpty => 'لم تُحفظ أي صفحة بعد.';

  @override
  String get paperAiHowToWrite => 'كيف أكتب الصفحة؟';

  @override
  String get settingsRecords => 'السجل (كل القيود)';

  @override
  String get trashDeleteForever => 'حذف نهائي';

  @override
  String get trashDeleteForeverTitle => 'حذف هذا القيد نهائياً؟';

  @override
  String get trashDeleteForeverBody =>
      'لا يمكن استرجاعه بعد ذلك. يلزمك إنترنت لإتمام الحذف.';

  @override
  String get trashDeleted => 'تم الحذف النهائي';

  @override
  String get guideExampleCaption =>
      'صفحة مكتوبة بخط اليد. اضغط عليها لتكبيرها. صوّر صفحتك كاملة وواضحة بهذا الشكل.';

  @override
  String get actionCall => 'اتصال';

  @override
  String get actionCollect => 'تحصيل';

  @override
  String get actionRemind => 'مراسلة';

  @override
  String get actionRemindShort => 'تذكير';

  @override
  String get lastRepaymentToday => 'آخر تسديد اليوم';

  @override
  String lastRepaymentAgo(int days) {
    return 'آخر تسديد قبل $days يومًا';
  }

  @override
  String get appLockTitle => 'قفل التطبيق';

  @override
  String get appLockOn => 'يعمل: ببصمة الجوال أو رمزه';

  @override
  String get appLockOff => 'متوقف';

  @override
  String get appLockReason => 'تأكيد هويتك لفتح دفترك';

  @override
  String get appLockLocked => 'الدفتر مقفول';

  @override
  String get appLockOpen => 'فتح';

  @override
  String get appLockNoPhoneLock =>
      'فعّل بصمة أو رمز قفل من إعدادات الجوال أولاً.';

  @override
  String get personEdit => 'تعديل';

  @override
  String get personEditTitle => 'تعديل الاسم والجوال';

  @override
  String personSameName(String names) {
    return 'يوجد بنفس الاسم: $names';
  }

  @override
  String personSamePhone(String names) {
    return 'هذا الرقم مسجّل لـ: $names. لا يتكرر الرقم لزبونين على السيرفر، فيبقى رقمه القديم هناك ويُحفظ الاسم.';
  }

  @override
  String get personSaveAnyway => 'حفظ على أي حال';

  @override
  String get personPhoneLength =>
      'يبدو رقم الجوال ناقصاً أو زائداً: بعد المقدمة 9 أرقام عادةً.';

  @override
  String get actionStatement => 'كشف حساب';

  @override
  String get addCustomerShort => 'إضافة زبون';

  @override
  String get addTrader => 'إضافة تاجر';

  @override
  String get addPersonTitle => 'إضافة شخص';

  @override
  String get addPersonAsk => 'زبون أم تاجر؟';

  @override
  String get addPersonPickKind => 'اختر: زبون أم تاجر';

  @override
  String get addTraderConfirm => 'حفظ التاجر';

  @override
  String get addTraderName => 'اسم التاجر أو الشركة';

  @override
  String get balanceAfter => 'الرصيد';

  @override
  String get cashCustomerRepayment => 'تسديد';

  @override
  String get cashTraderPayment => 'دفعة لتاجر';

  @override
  String get cashInBox => 'في الصندوق الآن';

  @override
  String get cashInToday => 'دخل اليوم';

  @override
  String get cashOutToday => 'مصروف اليوم';

  @override
  String get customerBalanceTitle => 'الرصيد: عليه لك';

  @override
  String get traderBalanceTitle => 'الرصيد: له عندك';

  @override
  String get customerOwesLabel => 'عليه';

  @override
  String get traderOwedLabel => 'له عندك';

  @override
  String get customerOwesNow => 'عليه الآن';

  @override
  String get traderOwedNow => 'له الآن';

  @override
  String get customerTook => 'أخذ بالدين';

  @override
  String get customerPaid => 'سدّد';

  @override
  String get traderBought => 'اشتريت منه';

  @override
  String get traderPaid => 'دفعت له';

  @override
  String get customerWillOwe => 'سيصبح عليه';

  @override
  String get traderWillOwe => 'سيصبح له';

  @override
  String get traderPayAll => 'ادفع كامل';

  @override
  String get daySat => 'سبت';

  @override
  String get daySun => 'أحد';

  @override
  String get dayMon => 'اثنين';

  @override
  String get dayTue => 'ثلاثاء';

  @override
  String get dayWed => 'أربعاء';

  @override
  String get dayThu => 'خميس';

  @override
  String get dayFri => 'جمعة';

  @override
  String get dayNet => 'صافي';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterOwing => 'عليهم دين';

  @override
  String get filterWeOwe => 'لهم عندك';

  @override
  String get filterLate => 'متأخرون';

  @override
  String get filterSettled => 'مسدّدون';

  @override
  String get fromDebtsBook => 'من دفتر الديون';

  @override
  String get kindCustomer => 'زبون';

  @override
  String get kindTrader => 'تاجر';

  @override
  String get kindCustomerHint => 'يأخذ منك بالدين ويسدّد';

  @override
  String get kindTraderHint => 'تشتري منه وتدفع له';

  @override
  String get lastMove => 'آخر حركة';

  @override
  String get noMovesYet => 'لا حركات بعد';

  @override
  String get navSales => 'المبيعات';

  @override
  String get navStock => 'المخزون';

  @override
  String get shopNeedsInternet =>
      'هذه الشاشة تُقرأ من دفاتر المحل، وتحتاج اتصالاً بالإنترنت.';

  @override
  String get shopRetry => 'حاول مجدداً';

  @override
  String get shopTodaySales => 'مبيعات اليوم';

  @override
  String shopOrders(int count) {
    return '$count فاتورة';
  }

  @override
  String shopVsYesterday(int change) {
    return '$change% عن أمس';
  }

  @override
  String get shopProfitToday => 'ربح اليوم';

  @override
  String get shopProfitUnknown => 'غير معروف (صنف بلا تكلفة)';

  @override
  String get shopWeek => 'آخر ٧ أيام';

  @override
  String get shopTopProducts => 'الأكثر مبيعاً هذا الأسبوع';

  @override
  String get shopNoSales => 'لا مبيعات بعد';

  @override
  String get shopProducts => 'عدد المنتجات';

  @override
  String get shopLowStock => 'أصناف قاربت على النفاد';

  @override
  String get shopNothingLow => 'لا شيء ناقص الآن';

  @override
  String shopLeft(String left, String min) {
    return 'بقي $left (الحد $min)';
  }

  @override
  String get shopStockHint => 'تُضاف المنتجات وتُعدَّل كمياتها من الكاشير.';

  @override
  String get shopLayoutTitle => 'ترتيب الشاشة الرئيسية';

  @override
  String get shopLayoutWithStock => 'مع المنتجات والمخزون';

  @override
  String get shopLayoutWithStockHint => 'المبيعات · المخزون · الديون · المزيد';

  @override
  String get shopLayoutWithoutStock => 'بدون المنتجات والمخزون';

  @override
  String get shopLayoutWithoutStockHint =>
      'الديون · المبيعات · التقارير · المزيد';

  @override
  String moreRejected(int count) {
    return 'قيود لم يقبلها النظام ($count)';
  }

  @override
  String get moreRejectedHint => 'اضغط لترى السبب';

  @override
  String get rejectedTitle => 'قيود لم تُقبل';

  @override
  String get rejectedBody =>
      'هذه القيود محفوظة على جوالك فقط ولم تدخل الحساب. سجّلها من جديد بعد تصحيح السبب.';

  @override
  String rejectReason(String reason) {
    String _temp0 = intl.Intl.selectLogic(
      reason,
      {
        'unknown_customer': 'الزبون غير موجود (ربما حُذف)',
        'foreign_currency_not_supported': 'العملات الأجنبية غير مفعّلة لمحلك',
        'rate_missing': 'لا يوجد سعر لهذه العملة في هذا اليوم',
        'no_foreign_debt': 'لا يوجد عليه دين بهذه العملة',
        'exceeds_foreign_balance': 'المبلغ أكبر من دينه بهذه العملة',
        'invalid_amount': 'المبلغ غير صحيح',
        'kind_not_for_customer': 'هذا النوع لا يُسجَّل على زبون',
        'entry_voided': 'القيد ملغى، استرجعه أولاً',
        'unknown_entry': 'القيد غير موجود',
        'period_closed': 'الفترة مقفلة، اختر تاريخاً أحدث',
        'permission_denied': 'لا تملك صلاحية لهذا',
        'invalid_payload': 'بيانات غير صحيحة',
        'entries_limit_reached': 'وصلت إلى حد القيود في باقتك',
        'other': 'سبب آخر: $reason',
      },
    );
    return '$_temp0';
  }

  @override
  String get moreSync => 'المزامنة';

  @override
  String get moreSupport => 'الدعم على الواتساب';

  @override
  String get moreSupportHint => 'نرد خلال ساعات العمل';

  @override
  String get moreSupportHello => 'مرحباً، أحتاج مساعدة في تطبيق زاده-دفتر';

  @override
  String get navReports => 'التقارير';

  @override
  String get periodWeek => 'آخر 7 أيام';

  @override
  String get periodMonth => 'هذا الشهر';

  @override
  String get periodQuarter => 'آخر 90 يوماً';

  @override
  String get personNoEntries => 'لا حركات بعد. اضغط «أخذ» أو «سدّد» تحت.';

  @override
  String get quickCancel => 'إلغاء';

  @override
  String get quickDone => 'تم';

  @override
  String get quickNote => 'ملاحظة';

  @override
  String get noteSuggestionsLabel => 'ملاحظاتك السابقة';

  @override
  String get noteSuggestionsNone => 'لا توجد ملاحظة سابقة بهذا النص';

  @override
  String get noteSuggestionsMore => 'المزيد';

  @override
  String get quickToday => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get quickDebt => 'دين سريع';

  @override
  String get quickPurchase => 'شراء سريع';

  @override
  String get reportDebtsAndRepayments => 'ديون وتسديدات الزبائن';

  @override
  String get periodCustom => 'مخصّص';

  @override
  String get reportNet => 'صافي موقفك الآن';

  @override
  String get reportNetHint => 'ما لك على الزبائن ناقص ما عليك للتجار';

  @override
  String get reportCustomersOweYou => 'لك على الزبائن';

  @override
  String reportAtCustomers(int n) {
    return 'عند $n زبوناً';
  }

  @override
  String get reportYouOweTraders => 'عليك للتجار';

  @override
  String reportToTraders(int n) {
    return 'لـ $n تجار';
  }

  @override
  String get reportCashNow => 'النقدية في الصندوق الآن';

  @override
  String get reportCashFrom => 'من دفتر النقدية';

  @override
  String get statCustomers => 'زبون';

  @override
  String get statOwing => 'عليهم دين';

  @override
  String get statLate => 'متأخرون +30 يوم';

  @override
  String get statTraders => 'تجار';

  @override
  String get reportTopDebtors => 'أكثر من عليهم ديون';

  @override
  String reportLastMove(String date) {
    return 'آخر حركة: $date';
  }

  @override
  String get reportNoMove => 'بلا حركة بعد';

  @override
  String get reportPeriodTitle => 'حركة المدة';

  @override
  String reportRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get reportVsYesterday => 'أمس';

  @override
  String get reportVsLastWeek => 'الأسبوع السابق';

  @override
  String get reportVsLastMonth => 'نفس الأيام من الشهر الماضي';

  @override
  String get reportVsBefore => 'المدة السابقة';

  @override
  String reportUp(int p, String vs) {
    return '↑ $p% عن $vs';
  }

  @override
  String reportDown(int p, String vs) {
    return '↓ $p% عن $vs';
  }

  @override
  String reportSame(String vs) {
    return 'مثل $vs';
  }

  @override
  String get reportCollect => 'نسبة التحصيل';

  @override
  String reportCollectText(String n) {
    return 'من كل 100 دين جديد، رجع لك $n';
  }

  @override
  String reportCollectPrev(int p) {
    return 'المدة السابقة: $p%';
  }

  @override
  String get chartCustomers => 'الزبائن';

  @override
  String get chartTraders => 'التجار';

  @override
  String get chartCash => 'النقدية';

  @override
  String get reportMostActive => 'أكثر الزبائن حركة';

  @override
  String reportActiveLine(int n, String took, String paid) {
    return '$n حركة · أخذ $took · سدّد $paid';
  }

  @override
  String get reportEmpty => 'لا حركات في هذه المدة';

  @override
  String get reportNewDebts => 'ديون جديدة';

  @override
  String get reportRepayments => 'تسديدات';

  @override
  String get reportPurchases => 'مشتريات من التجار';

  @override
  String get reportTraderPayments => 'دفعات للتجار';

  @override
  String get reportIncome => 'دخل نقدي';

  @override
  String get reportExpenses => 'مصروفات';

  @override
  String get reportSendWhatsapp => 'إرسال التقرير على الواتساب';

  @override
  String get searchCustomers => 'ابحث بالاسم أو رقم الجوال';

  @override
  String get sortPeople => 'الترتيب';

  @override
  String get sortBy => 'ترتيب حسب';

  @override
  String get sortLastMove => 'آخر حركة';

  @override
  String get sortNewest => 'الأحدث إضافة';

  @override
  String get sortLargest => 'الأكبر مبلغًا';

  @override
  String get sortSmallest => 'الأصغر مبلغًا';

  @override
  String get sortName => 'الاسم (أ ← ي)';

  @override
  String get sortShortLargest => 'الأكبر';

  @override
  String get sortShortSmallest => 'الأصغر';

  @override
  String get sortShortName => 'الاسم';

  @override
  String get sortShortLastMove => 'آخر حركة';

  @override
  String get sortShortNewest => 'الأحدث';

  @override
  String sortedBy(String sort) {
    return 'مرتّب: $sort';
  }

  @override
  String get voiceBarHint => 'اكتب قيدًا: «أبو أحمد أخذ بمية»';

  @override
  String get voiceTitle => 'تسجيل بالجملة';

  @override
  String get voiceInputHint => 'مثلًا: سامي سدد خمسين';

  @override
  String get voiceRead => 'افهم';

  @override
  String get voiceHeard => 'فهمت التالي';

  @override
  String get voiceNothing => 'ما فهمت الجملة. جرّب مثل: «أبو أحمد أخذ بمية»';

  @override
  String get voiceKindCustomerDebt => 'أخذ بالدين';

  @override
  String get voiceKindCustomerRepaid => 'سدّد';

  @override
  String get voiceKindTraderBought => 'مشتريات من تاجر';

  @override
  String get voiceKindTraderPaid => 'دفعة لتاجر';

  @override
  String get voiceKindExpense => 'مصروف';

  @override
  String get voiceKindIncome => 'دخل';

  @override
  String voiceWhich(String name) {
    return 'أقرب النتائج إلى «$name». أيهم تقصد؟';
  }

  @override
  String voiceHeardQuote(String text) {
    return 'قلت: «$text»';
  }

  @override
  String voiceInBook(String kind) {
    return '$kind · في دفترك';
  }

  @override
  String get voiceNewPerson => 'جديد · سيُضاف إلى دفترك';

  @override
  String get voiceNewName => 'الاسم';

  @override
  String get voiceFieldDate => 'التاريخ';

  @override
  String get voiceFieldPerson => 'الشخص';

  @override
  String get voiceFieldNote => 'ملاحظة';

  @override
  String get voiceChange => 'تغيير';

  @override
  String get voiceAddNote => 'إضافة';

  @override
  String get voiceToday => 'اليوم';

  @override
  String get voiceNoNote => 'بدون';

  @override
  String get voiceDone => 'تم';

  @override
  String get reportBorrowedP => 'ما استلفته منهم';

  @override
  String get reportPaidBackP => 'ما سدّدته لهم';

  @override
  String get reportNetHintP => 'ما لي عند الناس ناقص ما عليّ لهم';

  @override
  String get reportPeopleOweYouP => 'لي عند الناس';

  @override
  String reportAtPeopleP(int n) {
    return 'عند $n أشخاص';
  }

  @override
  String get reportYouOwePeopleP => 'عليّ للناس';

  @override
  String reportToPeopleP(int n) {
    return 'لـ $n أشخاص';
  }

  @override
  String get statPeopleP => 'شخص';

  @override
  String get chartOwedToMeP => 'لي عندهم';

  @override
  String get chartIOweP => 'عليّ لهم';

  @override
  String get reportDebtsAndRepaymentsP => 'ديون وتسديدات الناس';

  @override
  String get reportMostActiveP => 'أكثر الناس حركة';

  @override
  String get addPerson => 'إضافة شخص';

  @override
  String get peopleOwedToMe => 'لي عند الناس';

  @override
  String get peopleIOwe => 'عليّ لهم';

  @override
  String get peopleEmpty => 'لا أحد في دفترك بعد. أضف أول شخص.';

  @override
  String get voiceMicNoSpeech =>
      'ما سمعت شيئًا. جرّب مرة أخرى وتكلّم قريبًا من الجوال.';

  @override
  String get voiceMicNeedsNet =>
      'الميكروفون يحتاج إنترنتًا الآن. ليعمل بلا إنترنت نزّل اللغة العربية للتعرّف على الكلام من إعدادات الجوال، أو اكتب الجملة.';

  @override
  String get voiceWhatHappened => 'ماذا حصل؟';

  @override
  String voiceUnknownPerson(String name) {
    return 'ما لقيت «$name» في دفترك. أضفه أولًا ثم أعد الجملة.';
  }

  @override
  String get voiceNoPerson => 'من هو؟ اذكر الاسم في الجملة.';

  @override
  String get voiceNoAmount => 'ما سمعت المبلغ. أعد الجملة مع المبلغ.';

  @override
  String get voiceBalanceNow => 'رصيده الآن';

  @override
  String get voiceBalanceAfter => 'بعد القيد';

  @override
  String get voiceSave => 'تأكيد وحفظ';

  @override
  String get voiceEditText => 'تعديل الجملة';

  @override
  String get voiceSaved => 'تم الحفظ';

  @override
  String get voiceListening => 'أسمعك… قل القيد';

  @override
  String get voiceMicOff =>
      'الميكروفون غير متاح أو لم تسمح بالتسجيل. اكتب الجملة.';

  @override
  String get voiceMicTap => 'اضغط وتكلّم';

  @override
  String get searchTraders => 'ابحث عن تاجر';

  @override
  String get statementTitle => 'كشف حساب';

  @override
  String get tabCustomers => 'الزبائن';

  @override
  String get tabTraders => 'التجار';

  @override
  String get totalOwedToYou => 'لك على الزبائن';

  @override
  String get totalWeOwe => 'عليك للتجار';

  @override
  String get totalReceivedMonth => 'استلمت هذا الشهر';

  @override
  String get totalPaidMonth => 'دفعت هذا الشهر';

  @override
  String get personInCredit => 'رصيد لصالحه';

  @override
  String get tradersEmpty => 'لا تجار بعد. أضف التاجر الذي تشتري منه بالدين.';

  @override
  String lateDays(int days) {
    return 'متأخر $days يوم';
  }

  @override
  String movesCount(int count) {
    return '$count حركة';
  }

  @override
  String reportSearch(int count) {
    return 'ابحث في $count حركة';
  }

  @override
  String reminderMessage(String name, String business, String amounts) {
    return 'مرحباً $name، رصيدك لدى $business: $amounts. شكراً لك.';
  }

  @override
  String get personDelete => 'حذف';

  @override
  String get currenciesChooseHint =>
      'اختر العملات التي تظهر لك عند التسجيل. الأرصدة القديمة تبقى ظاهرة.';

  @override
  String personDeleted(String name) {
    return 'حُذف $name';
  }

  @override
  String personDeleteTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String personDeleteLoss(String amount) {
    return 'عليه $amount. إذا حذفته يُسجَّل المبلغ خسارة.';
  }

  @override
  String personDeleteGain(String amount) {
    return 'له $amount عندك. إذا حذفته يُسجَّل المبلغ ربحاً.';
  }

  @override
  String get personDeleteBody =>
      'يختفي من قوائمك، ويمكنك استرجاعه من «المحذوفين» في صفحة المزيد.';

  @override
  String get deletedTitle => 'المحذوفين';

  @override
  String get deletedHint => 'من حذفتهم، ويمكن استرجاعهم';

  @override
  String get deletedEmpty => 'لا يوجد محذوفون';

  @override
  String get deletedRestore => 'استرجاع';

  @override
  String deletedRestored(String name) {
    return 'رجع $name. يظهر بعد المزامنة.';
  }

  @override
  String deletedLoss(String amount) {
    return 'خسارة $amount';
  }

  @override
  String deletedGain(String amount) {
    return 'ربح $amount';
  }

  @override
  String get reportWrittenOff => 'ديون مشطوبة (خسارة)';

  @override
  String get reportForgiven => 'أرباح من حسابات محذوفة';

  @override
  String get entryRefused => 'لم يُقبل — غير محسوب';

  @override
  String get backupTitle => 'نسخة احتياطية';

  @override
  String get backupHint => 'احفظ ملفاً بكل بياناتك على الواتساب أو Drive';

  @override
  String get backupSubject => 'نسخة احتياطية من زاده-دفتر';

  @override
  String get backupShareText =>
      'نسخة احتياطية من دفتري. احتفظ بها ولا تعدّلها.';

  @override
  String get backupFailed => 'تعذّر إنشاء النسخة الاحتياطية، حاول مرة أخرى';

  @override
  String get reminderDone => 'تمّ';

  @override
  String get reminderWhatsapp => 'مراسلة على الواتساب';

  @override
  String get pickPersonTitle => 'على من؟';

  @override
  String get pickTraderTitle => 'من أي تاجر؟';

  @override
  String get pickPersonSearch => 'ابحث بالاسم أو الجوال';

  @override
  String get pickPersonNew => 'زبون جديد';

  @override
  String get pickPersonNewP => 'شخص جديد';

  @override
  String get personTookP => 'أخذ مني';

  @override
  String get personPaidP => 'سدّد لي';

  @override
  String get personBalanceTitleP => 'الرصيد بينكما';

  @override
  String get kindPersonP => 'شخص';

  @override
  String get cashPersonPaymentP => 'دفعة لشخص';

  @override
  String get pickTraderNew => 'تاجر جديد';

  @override
  String get pickPersonNone => 'لا أحد بهذا الاسم';

  @override
  String quickRate(String symbol, String rate) {
    return '${symbol}1 = $rate';
  }

  @override
  String get quickRateMissing => 'اكتب سعر اليوم';

  @override
  String quickRateTitle(String currency, String books) {
    return 'سعر $currency اليوم بـ $books';
  }

  @override
  String get quickRateHint => 'مثلاً 3.65';

  @override
  String get debtLimitTitle => 'حدّ الدين خلال الشهر';

  @override
  String get debtLimitNone => 'غير محدّد';

  @override
  String get debtLimitHint => 'تنبيه عند اقتراب الزبون من الحد';

  @override
  String get debtLimitSheetHint =>
      'أقصى ما تريد أن يأخذه الزبون الواحد دَيناً في الشهر. يُحسب من أول الشهر، ويبدأ من الصفر كل شهر.';

  @override
  String get debtLimitNote =>
      'تنبيه فقط: لا يمنع تسجيل أي دين. يظهر التحذير بالأصفر عند 80% وبالأحمر عند 100%.';

  @override
  String get debtLimitSave => 'حفظ';

  @override
  String balanceBefore(String date) {
    return 'رصيد سابق قبل $date';
  }

  @override
  String get balanceBeforeAll => 'رصيد سابق';

  @override
  String get subscriptionEndsToday =>
      'ينتهي اشتراكك اليوم. تواصل معنا للتجديد.';

  @override
  String subscriptionEndsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ينتهي اشتراكك بعد $days أيام.',
      two: 'ينتهي اشتراكك بعد يومين.',
      one: 'ينتهي اشتراكك غداً.',
    );
    return '$_temp0 تواصل معنا للتجديد.';
  }

  @override
  String subscriptionGrace(String date) {
    return 'انتهى اشتراكك: تستطيع التسجيل حتى نهاية يوم $date فقط.';
  }

  @override
  String get subscriptionStoppedBody =>
      'توقف التسجيل لأن اشتراكك انتهى. بياناتك محفوظة، جدّد الاشتراك لتكمل.';

  @override
  String get subscriptionRenewedBody =>
      'تم تجديد اشتراكك، تستطيع التسجيل من جديد.';

  @override
  String get subscriptionNoticeTitle => 'اشتراك زاده-دفتر';

  @override
  String subscriptionSoonBody(int days) {
    return 'ينتهي اشتراكك خلال $days أيام. جدّده حتى لا يتوقف التسجيل.';
  }

  @override
  String get subscriptionTodayBody =>
      'ينتهي اشتراكك اليوم. جدّده حتى لا يتوقف التسجيل.';

  @override
  String get debtLimitClear => 'إلغاء الحد';

  @override
  String get debtLimitInvalid => 'اكتب مبلغاً صحيحاً';

  @override
  String get debtLimitStrip => 'حد الشهر';

  @override
  String get debtLimitReachedNote => 'وصل الحد. تأكد قبل أن تزيد عليه.';

  @override
  String get debtLimitBadge => 'وصل الحد';

  @override
  String debtLimitWarn(String name, String after, String limit, int percent) {
    return 'هذا الدين سيجعل $name $after من $limit هذا الشهر ($percent%). تجاوز الحد، ويمكنك المتابعة.';
  }

  @override
  String get actionStatementPdf => 'كشف PDF';

  @override
  String get statementLastMonth => 'آخر شهر';

  @override
  String get statementThreeMonths => '3 شهور';

  @override
  String get statementAll => 'الكشف كله';

  @override
  String get statementFrom => 'من تاريخ';

  @override
  String get statementFromStart => 'من أول حركة';

  @override
  String get statementTo => 'إلى تاريخ';

  @override
  String get statementOnPhone =>
      'هذه المدة موجودة على الجوال، فيعمل بدون إنترنت.';

  @override
  String get statementNeedsInternet =>
      'فيها ما هو أقدم من 3 شهور، ويحتاج إنترنت.';

  @override
  String get statementPrepare => 'تجهيز التقرير PDF';

  @override
  String get statementAsText => 'أو أرسله رسالة نصية على واتساب';

  @override
  String get statementPreparing => 'جاري تجهيز التقرير…';

  @override
  String statementProgress(int done, int total) {
    return '$done من $total حركة';
  }

  @override
  String get statementReady => 'التقرير جاهز';

  @override
  String get statementSendWhatsapp => 'إرسال على واتساب';

  @override
  String get statementOpen => 'فتح / حفظ / طباعة';

  @override
  String get statementAnother => 'اختيار مدة أخرى';

  @override
  String statementIssued(String date) {
    return 'تاريخ الإصدار: $date';
  }

  @override
  String get statementPeriod => 'المدة';

  @override
  String statementPeriodRange(String from, String to) {
    return 'من $from إلى $to';
  }

  @override
  String statementPeriodAll(String to) {
    return 'كل الحساب حتى $to';
  }

  @override
  String get statementDate => 'التاريخ';

  @override
  String get statementDescription => 'البيان';

  @override
  String get statementDebt => 'دين';

  @override
  String get statementOpening => 'رصيد سابق (كل ما قبله)';

  @override
  String get statementPeriodTotal => 'مجموع المدة';

  @override
  String statementDue(String date) {
    return 'المطلوب من الزبون حتى $date';
  }

  @override
  String statementDueTrader(String date) {
    return 'المطلوب للتاجر حتى $date';
  }

  @override
  String get statementCredit => 'رصيد لصالح الزبون';

  @override
  String get statementCreditTrader => 'رصيد لنا عند التاجر';

  @override
  String get statementFooter => 'صدر من تطبيق زاده-دفتر';

  @override
  String get reminderSettingsTitle => 'تذكير تحصيل الديون';

  @override
  String get reminderSettingsTime => 'وقت التذكير';

  @override
  String reminderSettingsTimeHint(String time) {
    return 'الساعة $time، في اليوم الذي تحدده للزبون';
  }

  @override
  String get reminderSettingsList => 'مواعيد التحصيل';

  @override
  String get reminderSettingsListHint =>
      'لإضافة موعد: افتح صفحة الزبون ثم «تذكير بالتحصيل»';

  @override
  String get backupExcel => 'Excel';

  @override
  String get backupExcelHint =>
      'جدول تفتحه وتقرأه وتطبعه: الأشخاص وأرصدتهم، وكل الحركات';

  @override
  String get backupJson => 'JSON';

  @override
  String get backupJsonHint => 'الملف الكامل للنظام، للدعم أو للاسترجاع';

  @override
  String get backupExport => 'تصدير';

  @override
  String get backupPreparing => 'جاري تجهيز النسخة…';

  @override
  String backupProgress(int done, int total) {
    return '$done من $total قيد';
  }

  @override
  String get backupReady => 'النسخة جاهزة';

  @override
  String backupCounts(int people, int entries) {
    return '$people شخص · $entries قيد';
  }

  @override
  String backupPartial(String day) {
    return 'فيها كل الأشخاص وأرصدتهم، والحركات من $day.';
  }

  @override
  String get backupShare => 'حفظ أو إرسال';

  @override
  String get backupSaveOnPhone => 'حفظ على الجوال';

  @override
  String backupSaved(String path) {
    return 'حُفظت النسخة في التنزيلات: $path';
  }

  @override
  String get backupSavedPicked => 'حُفظت النسخة في المكان الذي اخترته';

  @override
  String get noticesTitle => 'الإشعارات';

  @override
  String get noticesReadAll => 'تعليم الكل كمقروء';

  @override
  String get noticesClearAll => 'مسح الكل';

  @override
  String get noticesToday => 'اليوم';

  @override
  String get noticesOlder => 'أقدم';

  @override
  String get noticesEmpty => 'لا إشعارات';

  @override
  String get noticesEmptyHint =>
      'مواعيد التحصيل وتنبيهات الاشتراك تظهر هنا، حتى بعد أن تمسحها من شريط الجوال.';

  @override
  String noticeCollect(String name) {
    return 'موعد تحصيل: $name';
  }

  @override
  String noticeCollectBody(String amount) {
    return 'عليه $amount · اضغط لفتح صفحته';
  }

  @override
  String noticeSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'ينتهي اشتراكك بعد $days أيام',
      two: 'ينتهي اشتراكك بعد يومين',
      one: 'ينتهي اشتراكك غداً',
    );
    return '$_temp0';
  }

  @override
  String get noticeRenewHint => 'جدّده حتى لا يتوقف التسجيل.';

  @override
  String get noticeStopped => 'توقف التسجيل';

  @override
  String get noticeRenewed => 'تم تجديد اشتراكك';

  @override
  String get noticeRejected => 'قيد لم يقبله السيرفر';

  @override
  String get noticeRejectedHint => 'اضغط لمعرفة السبب';

  @override
  String get noticeContact => 'تواصل معنا على واتساب';
}
