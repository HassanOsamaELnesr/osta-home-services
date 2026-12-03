import 'package:flutter/widgets.dart';

import '../data/models.dart';

/// Hand-written bilingual copy. Arabic is written for Egyptian readers:
/// clear Modern Standard Arabic with a light Egyptian touch where it reads
/// more naturally (e.g. «أسطى»).
class L10n {
  const L10n(this.ar);

  final bool ar;

  static L10n of(BuildContext context) =>
      L10n(Localizations.localeOf(context).languageCode == 'ar');

  String _t(String en, String arabic) => ar ? arabic : en;

  // ── Brand ──
  String get appName => _t('Osta', 'أسطى');
  String get tagline => _t('Skilled hands, on time.', 'إيد شاطرة، في معادها.');

  // ── Onboarding ──
  String get onb1Title => _t('Vetted pros, not phone numbers on a sticker',
      'صنايعية موثوقين، مش أرقام على ستيكر');
  String get onb1Body => _t(
      'Every osta is ID-checked and rated by your neighbours after every job.',
      'كل أسطى متأكدين من هويته، وجيرانك بيقيّموه بعد كل شغلانة.');
  String get onb2Title => _t(
      'See the price before they ring the bell', 'اعرف السعر قبل ما يرن الجرس');
  String get onb2Body => _t(
      'Fixed starting prices per job and a clear estimate before you confirm.',
      'أسعار بداية ثابتة لكل خدمة، وتقدير واضح قبل ما تأكد.');
  String get onb3Title =>
      _t('Follow the visit, live', 'تابع الزيارة لحظة بلحظة');
  String get onb3Body => _t(
      'Confirmed, on the way, working, done. You always know where things stand.',
      'اتأكد، في الطريق، بيشتغل، خلص. دايماً عارف الدنيا ماشية إزاي.');
  String get next => _t('Next', 'التالي');
  String get skip => _t('Skip', 'تخطي');
  String get getStarted => _t('Get started', 'يلا نبدأ');

  // ── Auth ──
  String get welcomeBack => _t('Welcome back', 'أهلاً بيك تاني');
  String get signInSubtitle => _t('Sign in to book and track your visits.',
      'سجّل دخولك عشان تحجز وتتابع زياراتك.');
  String get createAccount => _t('Create your account', 'اعمل حسابك');
  String get signUpSubtitle => _t(
      'It takes 30 seconds. No card needed.', 'هياخد ٣٠ ثانية. من غير كارت.');
  String get fullName => _t('Full name', 'الاسم بالكامل');
  String get email => _t('Email', 'البريد الإلكتروني');
  String get password => _t('Password', 'كلمة السر');
  String get signIn => _t('Sign in', 'تسجيل الدخول');
  String get signUp => _t('Create account', 'إنشاء حساب');
  String get noAccount => _t("New to Osta?", 'جديد على أسطى؟');
  String get haveAccount => _t('Already have an account?', 'عندك حساب؟');
  String get useDemo => _t('Use demo account', 'استخدم حساب التجربة');
  String get demoHint =>
      _t('Demo: demo@demo.com · demo1234', 'تجربة: demo@demo.com · demo1234');
  String get showPassword => _t('Show password', 'إظهار كلمة السر');
  String get hidePassword => _t('Hide password', 'إخفاء كلمة السر');
  String get errRequired => _t('Required', 'مطلوب');
  String get errEmail => _t('Enter a valid email', 'اكتب إيميل صحيح');
  String get errPasswordShort =>
      _t('At least 8 characters', '٨ حروف على الأقل');

  String authError(String code) => switch (code) {
        'invalid-credentials' => _t("That email and password don't match.",
            'الإيميل وكلمة السر مش متطابقين.'),
        'email-in-use' => _t('An account with this email already exists.',
            'فيه حساب بالإيميل ده بالفعل.'),
        'weak-password' =>
          _t('Use at least 8 characters.', 'استخدم ٨ حروف على الأقل.'),
        'invalid-email' => _t('That email looks off.', 'الإيميل ده شكله غلط.'),
        'network' => _t('No connection. Try again.', 'مفيش إنترنت. جرّب تاني.'),
        _ => _t('Something went wrong. Try again.', 'حصلت مشكلة. جرّب تاني.'),
      };

  // ── Navigation ──
  String get tabHome => _t('Home', 'الرئيسية');
  String get tabBookings => _t('Bookings', 'حجوزاتي');
  String get tabProfile => _t('Profile', 'حسابي');
  String get back => _t('Back', 'رجوع');

  // ── Home ──
  String greeting(String name, int hour) {
    final part = hour < 12
        ? _t('Good morning', 'صباح الخير')
        : hour < 18
            ? _t('Good afternoon', 'مساء الخير')
            : _t('Good evening', 'مساء النور');
    return ar ? '$part يا $name' : '$part, $name';
  }

  String get homeQuestion =>
      _t('What needs fixing today?', 'إيه اللي محتاج يتصلّح النهارده؟');
  String get searchHint => _t(
      'Search “leak”, “AC”, “deep clean”…', 'ابحث: «تسريب»، «تكييف»، «تنظيف»…');
  String get services => _t('Services', 'الخدمات');
  String get topPros => _t('Top pros near you', 'أحسن صنايعية قريبين منك');
  String get seeAll => _t('See all', 'عرض الكل');
  String get upcomingVisit => _t('Upcoming visit', 'زيارتك الجاية');
  String get trackVisit => _t('Track', 'تابع');
  String get guarantee => _t(
      'Every job is covered by the Osta 30-day guarantee.',
      'كل شغلانة عليها ضمان أسطى لمدة ٣٠ يوم.');

  String category(ServiceCategory c) => switch (c) {
        ServiceCategory.plumbing => _t('Plumbing', 'سباكة'),
        ServiceCategory.electrical => _t('Electrical', 'كهرباء'),
        ServiceCategory.cleaning => _t('Cleaning', 'تنظيف'),
        ServiceCategory.ac => _t('AC & cooling', 'تكييفات'),
        ServiceCategory.carpentry => _t('Carpentry', 'نجارة'),
        ServiceCategory.painting => _t('Painting', 'دهانات'),
      };

  String categoryBlurb(ServiceCategory c) => switch (c) {
        ServiceCategory.plumbing => _t(
            'Leaks, heaters, drains and bathroom fixes.',
            'تسريبات وسخانات وصرف وتصليحات الحمام.'),
        ServiceCategory.electrical => _t(
            'Outlets, lighting, panels and rewiring.',
            'برايز وإضاءة ولوحات وتأسيس.'),
        ServiceCategory.cleaning => _t(
            'Regular, deep and post-renovation cleans.',
            'تنظيف دوري وعميق وبعد التشطيب.'),
        ServiceCategory.ac =>
          _t('Service, gas top-up and installs.', 'صيانة وشحن فريون وتركيب.'),
        ServiceCategory.carpentry => _t(
            'Doors, furniture assembly and cabinets.',
            'أبواب وتركيب أثاث ودواليب.'),
        ServiceCategory.painting =>
          _t('Rooms, touch-ups and wall repairs.', 'دهان أوض ومعالجة شروخ.'),
      };

  // ── Pros list ──
  String get filterAll => _t('All', 'الكل');
  String get filterToday => _t('Available today', 'متاح النهارده');
  String get filterTopRated => _t('4.8+', '٤٫٨+');
  String get filterVerified => _t('Verified', 'موثّق');
  String prosCount(int n) => ar
      ? (n == 1
          ? 'صنايعي واحد'
          : n == 2
              ? 'صنايعيين'
              : '$n صنايعية')
      : (n == 1 ? '1 pro' : '$n pros');
  String get noProsTitle =>
      _t('No pros match these filters', 'مفيش صنايعية بالفلاتر دي');
  String get noProsBody => _t('Try clearing a filter or picking another day.',
      'جرّب تشيل فلتر أو تختار يوم تاني.');
  String get clearFilters => _t('Clear filters', 'امسح الفلاتر');
  String get noResults => _t('No results', 'مفيش نتايج');
  String noResultsFor(String q) =>
      _t('Nothing matches “$q” yet.', 'مفيش حاجة مطابقة لـ«$q» لسه.');

  // ── Pro card / profile ──
  String reviews(int n) => ar ? '$n تقييم' : '$n reviews';
  String jobs(int n) => ar ? '$n شغلانة' : '$n jobs';
  String km(double d) =>
      ar ? '${d.toStringAsFixed(1)} كم' : '${d.toStringAsFixed(1)} km';
  String years(int n) => ar ? '$n سنة خبرة' : '$n yrs experience';
  String get yearsShort => _t('Years', 'سنين خبرة');
  String get jobsShort => _t('Jobs done', 'شغلانة');
  String get replyShort => _t('Replies in', 'بيرد خلال');
  String minutes(int n) => ar ? '$n د' : '$n min';
  String get availableToday => _t('Today', 'النهارده');
  String get verified => _t('Verified', 'موثّق');
  String get topPro => _t('Top pro', 'أسطى مميز');
  String get about => _t('About', 'نبذة');
  String get servicesAndPrices =>
      _t('Services & starting prices', 'الخدمات وأسعار البداية');
  String get whatNeighboursSay => _t('What neighbours say', 'رأي الجيران');
  String fromPrice(int p) => ar ? 'من ${money(p)}' : 'from ${money(p)}';
  String get book => _t('Book', 'احجز');
  String bookName(String n) => _t('Book $n', 'احجز مع $n');
  String ratedOutOf(double r) => _t('Rated ${r.toStringAsFixed(1)} out of 5',
      'التقييم ${r.toStringAsFixed(1)} من ٥');
  String durationLabel(int min) {
    if (min < 60) return ar ? '$min دقيقة' : '$min min';
    final h = min / 60;
    final s =
        h == h.roundToDouble() ? h.toInt().toString() : h.toStringAsFixed(1);
    return ar ? '$s ساعة' : '$s h';
  }

  // ── Booking ──
  String get bookVisit => _t('Book a visit', 'احجز زيارة');
  String get stepService => _t('What do you need?', 'محتاج إيه؟');
  String get stepWhen => _t('When should they come?', 'ييجي إمتى؟');
  String get stepWhere => _t('Where?', 'فين؟');
  String get notesLabel =>
      _t('Anything they should know?', 'حاجة لازم يعرفها؟');
  String get notesHint => _t(
      'e.g. leak under the kitchen sink, 3rd floor, no lift',
      'مثلاً: تسريب تحت حوض المطبخ، الدور التالت، مفيش أسانسير');
  String get arrivalWindow => _t('Arrival window', 'ميعاد الوصول');
  String slotRange(String slot) {
    final h = int.parse(slot.split(':').first);
    return '${_clock(h)} – ${_clock(h + 2)}';
  }

  String _clock(int h) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final am = h < 12;
    return ar ? '$h12 ${am ? 'ص' : 'م'}' : '$h12 ${am ? 'AM' : 'PM'}';
  }

  String get estimate => _t('Estimate', 'التقدير');
  String get serviceLine =>
      _t('Service (starting price)', 'الخدمة (سعر البداية)');
  String get visitFee => _t('Visit fee', 'رسوم الزيارة');
  String get serviceFee => _t('Booking fee', 'رسوم الحجز');
  String get total => _t('Total estimate', 'إجمالي التقدير');
  String get payAfter => _t(
      'Pay the osta in cash or card after the job. Final price is confirmed on site before work starts.',
      'تدفع للأسطى كاش أو كارت بعد الشغل. السعر النهائي بيتأكد في المكان قبل ما يبدأ.');
  String get confirmBooking => _t('Confirm booking', 'أكّد الحجز');
  String get pickSlot => _t('Pick an arrival window', 'اختار ميعاد الوصول');
  String get slotTaken => _t('Taken', 'محجوز');
  String get slotTakenError => _t(
      'Someone just took that slot. Pick another one.',
      'حد لسه حاجز الميعاد ده. اختار ميعاد تاني.');
  String get addAddress => _t('Add address', 'أضف عنوان');
  String get addressLabel => _t('Label (e.g. Home)', 'الاسم (مثلاً: البيت)');
  String get addressLine =>
      _t('Street, building, floor', 'الشارع، العمارة، الدور');
  String get save => _t('Save', 'حفظ');
  String get noAddresses => _t(
      'Add where the osta should come.', 'أضف العنوان اللي الأسطى هييجي عليه.');
  String addressName(SavedAddress a) => switch (a.id) {
        'home' => _t('Home', 'البيت'),
        'parents' => _t("Parents'", 'بيت العيلة'),
        _ => a.label,
      };

  // ── Success ──
  String get bookedTitle => _t('You’re booked', 'تم الحجز');
  String bookedBody(String pro, String when) => _t(
      '$pro will confirm shortly. We’ll notify you when they’re on the way.\n$when',
      '$pro هيأكد حالاً. هنبلغك أول ما يتحرك.\n$when');
  String get viewBooking => _t('Track this visit', 'تابع الزيارة');
  String get backHome => _t('Back to home', 'ارجع للرئيسية');

  // ── Bookings ──
  String get upcoming => _t('Upcoming', 'الجاية');
  String get past => _t('Past', 'السابقة');
  String get noUpcomingTitle => _t('Nothing booked yet', 'مفيش حجوزات لسه');
  String get noUpcomingBody => _t(
      'When something breaks, an osta is two taps away.',
      'لما حاجة تبوظ، الأسطى على بعد ضغطتين.');
  String get findPro => _t('Find a pro', 'دوّر على أسطى');
  String get noPastTitle => _t('No past visits', 'مفيش زيارات سابقة');
  String get noPastBody => _t('Finished and cancelled visits show up here.',
      'الزيارات اللي خلصت أو اتلغت هتظهر هنا.');

  String status(BookingStatus s) => switch (s) {
        BookingStatus.requested => _t('Requested', 'تم الطلب'),
        BookingStatus.confirmed => _t('Confirmed', 'اتأكد'),
        BookingStatus.onTheWay => _t('On the way', 'في الطريق'),
        BookingStatus.inProgress => _t('Working', 'بيشتغل'),
        BookingStatus.completed => _t('Done', 'خلص'),
        BookingStatus.cancelled => _t('Cancelled', 'اتلغى'),
      };

  String statusDetail(BookingStatus s) => switch (s) {
        BookingStatus.requested =>
          _t('Waiting for the osta to accept.', 'مستنيين الأسطى يقبل.'),
        BookingStatus.confirmed =>
          _t('Accepted. See you in your window.', 'اتقبل. نشوفك في الميعاد.'),
        BookingStatus.onTheWay =>
          _t('Heading to you now.', 'في الطريق ليك دلوقتي.'),
        BookingStatus.inProgress => _t('Work has started.', 'الشغل بدأ.'),
        BookingStatus.completed => _t('Job finished.', 'الشغلانة خلصت.'),
        BookingStatus.cancelled =>
          _t('This visit was cancelled.', 'الزيارة دي اتلغت.'),
      };

  String get bookingDetails => _t('Visit details', 'تفاصيل الزيارة');
  String get service => _t('Service', 'الخدمة');
  String get when => _t('When', 'إمتى');
  String get where => _t('Where', 'فين');
  String get notes => _t('Notes', 'ملاحظات');
  String get cancelBooking => _t('Cancel visit', 'إلغاء الزيارة');
  String get cancelConfirmTitle => _t('Cancel this visit?', 'تلغي الزيارة؟');
  String get cancelConfirmBody => _t(
      'Free cancellation until the osta is on the way.',
      'الإلغاء مجاني لحد ما الأسطى يتحرك.');
  String get keepIt => _t('Keep it', 'خليها');
  String get yesCancel => _t('Yes, cancel', 'أيوه، الغي');
  String get cancelled => _t('Visit cancelled', 'الزيارة اتلغت');
  String get rateVisit => _t('Rate this visit', 'قيّم الزيارة');
  String rateHow(String pro) => _t('How did $pro do?', '$pro كان عامل إيه؟');
  String get rateTagsTitle => _t('What stood out?', 'إيه اللي عجبك؟');
  String get commentHint =>
      _t('Tell your neighbours (optional)', 'احكي لجيرانك (اختياري)');
  String get submitRating => _t('Submit rating', 'ابعت التقييم');
  String get thanksRating => _t('Thanks! Your review helps neighbours choose.',
      'شكراً! تقييمك بيساعد جيرانك يختاروا.');
  String youRated(int r) => _t('You rated $r/5', 'قيّمت $r/٥');
  String get bookAgain => _t('Book again', 'احجز تاني');
  String tagLabel(String tag) => switch (tag) {
        'On time' => _t('On time', 'في المعاد'),
        'Fair price' => _t('Fair price', 'سعر عادل'),
        'Clean work' => _t('Clean work', 'شغل نضيف'),
        'Polite' => _t('Polite', 'محترم'),
        'Expert' => _t('Expert', 'فاهم شغله'),
        _ => tag,
      };
  List<String> get rateTags =>
      const ['On time', 'Fair price', 'Clean work', 'Polite', 'Expert'];

  // ── Profile ──
  String get addresses => _t('Saved addresses', 'العناوين المحفوظة');
  String get language => _t('Language', 'اللغة');
  String get appearance => _t('Appearance', 'المظهر');
  String get themeSystem => _t('System', 'تلقائي');
  String get themeLight => _t('Light', 'فاتح');
  String get themeDark => _t('Dark', 'داكن');
  String get notifications => _t('Visit updates', 'تحديثات الزيارات');
  String get notificationsBody => _t(
      'Push alerts when your osta confirms or is on the way.',
      'إشعار لما الأسطى يأكد أو يتحرك.');
  String get plusTitle => _t('Osta Plus', 'أسطى بلس');
  String get plusBody => _t(
      'No booking fees, priority slots and a 30-day warranty. 79 EGP/month.',
      'من غير رسوم حجز، مواعيد أولوية وضمان ٣٠ يوم. ٧٩ ج.م في الشهر.');
  String get plusCta => _t('Try free for 14 days', 'جرّبه ببلاش ١٤ يوم');
  String get plusSoon => _t(
      'Osta Plus checkout opens with the payments release.',
      'الاشتراك في أسطى بلس هيفتح مع إطلاق الدفع.');
  String get aboutOsta => _t('About Osta', 'عن أسطى');
  String get signOut => _t('Sign out', 'تسجيل الخروج');
  String get demoMode => _t('Demo mode', 'وضع التجربة');
  String get demoModeBody => _t('Data is stored on this device only.',
      'البيانات محفوظة على الجهاز ده بس.');
  String get version => _t('Version', 'الإصدار');
  String get madeBy => _t('Designed and built by', 'تصميم وتطوير');
  String get licenses => _t('Open-source licences', 'تراخيص المصادر المفتوحة');
  String get aboutBody => _t(
      'Osta connects households with vetted local tradespeople: upfront prices, confirmed arrival windows and a live visit tracker.',
      'أسطى بيوصّل البيوت بصنايعية موثوقين قريبين منهم: أسعار واضحة، مواعيد مؤكدة ومتابعة الزيارة لحظة بلحظة.');

  // ── Generic ──
  String get retry => _t('Try again', 'جرّب تاني');
  String get errorTitle => _t('We couldn’t load this', 'معرفناش نحمّل الصفحة');
  String get errorBody => _t(
      'Check your connection and try again.', 'اتأكد من الإنترنت وجرّب تاني.');
  String get today => _t('Today', 'النهارده');
  String get tomorrow => _t('Tomorrow', 'بكره');

  String money(int egp) => ar ? '$egp ج.م' : 'EGP $egp';

  static const _wdEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _wdAr = [
    'الإثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد'
  ];
  static const _wdArShort = [
    'اثنين',
    'ثلاثاء',
    'أربعاء',
    'خميس',
    'جمعة',
    'سبت',
    'أحد'
  ];
  static const _moEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec'
  ];
  static const _moAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر'
  ];

  String weekdayShort(DateTime d) =>
      ar ? _wdArShort[d.weekday - 1] : _wdEn[d.weekday - 1];
  String weekday(DateTime d) =>
      ar ? _wdAr[d.weekday - 1] : _wdEn[d.weekday - 1];
  String month(DateTime d) => ar ? _moAr[d.month - 1] : _moEn[d.month - 1];

  /// "Today", "Tomorrow" or "Thu 5 Dec".
  String relativeDay(DateTime day, DateTime now) {
    final d = DateTime(day.year, day.month, day.day);
    final n = DateTime(now.year, now.month, now.day);
    final diff = d.difference(n).inDays;
    if (diff == 0) return today;
    if (diff == 1) return tomorrow;
    return ar
        ? '${weekday(d)} ${d.day} ${month(d)}'
        : '${weekday(d)} ${d.day} ${month(d)}';
  }

  String whenLine(Booking b, DateTime now) =>
      '${relativeDay(b.day, now)} · ${slotRange(b.slot)}';
}
