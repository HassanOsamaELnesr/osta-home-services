import 'models.dart';

/// Realistic demo catalogue for Greater Cairo. Used by demo mode and to seed
/// an empty Firestore project.
final List<Pro> seedPros = [
  // ── Plumbing ──
  const Pro(
    id: 'p-mahmoud-saber',
    name: 'Mahmoud Saber',
    nameAr: 'محمود صابر',
    category: ServiceCategory.plumbing,
    rating: 4.9,
    reviewCount: 312,
    jobsDone: 1240,
    hourlyRate: 180,
    yearsExperience: 17,
    distanceKm: 1.8,
    availableToday: true,
    verified: true,
    topPro: true,
    responseMinutes: 8,
    area: 'Nasr City',
    areaAr: 'مدينة نصر',
    bio: 'Leaks, water heaters and full bathroom refits. I bring my own parts '
        'list and show you the price before I open anything.',
    bioAr: 'تسريبات وسخانات وتجديد حمامات كاملة. بجيب قايمة القطع معايا '
        'وبقولك السعر قبل ما أفتح أي حاجة.',
    services: [
      ProService(
          id: 'leak',
          title: 'Fix a leak',
          titleAr: 'إصلاح تسريب',
          fromPrice: 250,
          durationMin: 60),
      ProService(
          id: 'heater',
          title: 'Water heater install',
          titleAr: 'تركيب سخان',
          fromPrice: 450,
          durationMin: 90),
      ProService(
          id: 'drain',
          title: 'Unblock a drain',
          titleAr: 'تسليك صرف',
          fromPrice: 200,
          durationMin: 45),
    ],
  ),
  const Pro(
    id: 'p-hany-fawzy',
    name: 'Hany Fawzy',
    nameAr: 'هاني فوزي',
    category: ServiceCategory.plumbing,
    rating: 4.7,
    reviewCount: 148,
    jobsDone: 530,
    hourlyRate: 150,
    yearsExperience: 9,
    distanceKm: 3.4,
    availableToday: false,
    verified: true,
    responseMinutes: 20,
    area: 'Heliopolis',
    areaAr: 'مصر الجديدة',
    bio: 'Kitchen and bathroom plumbing, filters and pumps. Clean work, '
        'clean floors when I leave.',
    bioAr: 'سباكة مطابخ وحمامات وفلاتر وطلمبات. شغل نضيف وبسيب المكان أنضف.',
    services: [
      ProService(
          id: 'filter',
          title: 'Water filter install',
          titleAr: 'تركيب فلتر مياه',
          fromPrice: 220,
          durationMin: 60),
      ProService(
          id: 'leak',
          title: 'Fix a leak',
          titleAr: 'إصلاح تسريب',
          fromPrice: 230,
          durationMin: 60),
      ProService(
          id: 'pump',
          title: 'Pump repair',
          titleAr: 'إصلاح موتور مياه',
          fromPrice: 380,
          durationMin: 90),
    ],
  ),
  const Pro(
    id: 'p-sayed-ragab',
    name: 'Sayed Ragab',
    nameAr: 'سيد رجب',
    category: ServiceCategory.plumbing,
    rating: 4.5,
    reviewCount: 61,
    jobsDone: 190,
    hourlyRate: 130,
    yearsExperience: 6,
    distanceKm: 5.9,
    availableToday: true,
    verified: false,
    responseMinutes: 35,
    area: 'Maadi',
    areaAr: 'المعادي',
    bio: 'Fast call-outs for emergencies in Maadi and Zahraa El Maadi.',
    bioAr: 'متاح للطوارئ في المعادي وزهراء المعادي.',
    services: [
      ProService(
          id: 'drain',
          title: 'Unblock a drain',
          titleAr: 'تسليك صرف',
          fromPrice: 180,
          durationMin: 45),
      ProService(
          id: 'leak',
          title: 'Fix a leak',
          titleAr: 'إصلاح تسريب',
          fromPrice: 200,
          durationMin: 60),
    ],
  ),
  // ── Electrical ──
  const Pro(
    id: 'p-ahmed-elsharkawy',
    name: 'Ahmed El-Sharkawy',
    nameAr: 'أحمد الشرقاوي',
    category: ServiceCategory.electrical,
    rating: 4.9,
    reviewCount: 266,
    jobsDone: 980,
    hourlyRate: 200,
    yearsExperience: 14,
    distanceKm: 2.2,
    availableToday: true,
    verified: true,
    topPro: true,
    responseMinutes: 10,
    area: 'New Cairo',
    areaAr: 'القاهرة الجديدة',
    bio: 'Licensed electrician. Breaker panels, rewiring, smart switches '
        'and chandeliers. Everything tested before I leave.',
    bioAr: 'كهربائي مرخّص. لوحات قواطع وتأسيس وسويتشات ذكية ونجف. '
        'بختبر كل حاجة قبل ما أمشي.',
    services: [
      ProService(
          id: 'outlet',
          title: 'Outlets & switches',
          titleAr: 'برايز ومفاتيح',
          fromPrice: 150,
          durationMin: 45),
      ProService(
          id: 'chandelier',
          title: 'Hang a chandelier',
          titleAr: 'تركيب نجفة',
          fromPrice: 300,
          durationMin: 60),
      ProService(
          id: 'panel',
          title: 'Breaker panel check',
          titleAr: 'فحص لوحة الكهرباء',
          fromPrice: 400,
          durationMin: 90),
    ],
  ),
  const Pro(
    id: 'p-mostafa-kamel',
    name: 'Mostafa Kamel',
    nameAr: 'مصطفى كامل',
    category: ServiceCategory.electrical,
    rating: 4.6,
    reviewCount: 97,
    jobsDone: 410,
    hourlyRate: 160,
    yearsExperience: 8,
    distanceKm: 4.1,
    availableToday: true,
    verified: true,
    responseMinutes: 25,
    area: 'Sheikh Zayed',
    areaAr: 'الشيخ زايد',
    bio: 'Lighting design and installation for apartments and villas.',
    bioAr: 'تصميم وتركيب إضاءة للشقق والفيلات.',
    services: [
      ProService(
          id: 'spot',
          title: 'Spotlights install',
          titleAr: 'تركيب سبوتات',
          fromPrice: 220,
          durationMin: 60),
      ProService(
          id: 'outlet',
          title: 'Outlets & switches',
          titleAr: 'برايز ومفاتيح',
          fromPrice: 140,
          durationMin: 45),
    ],
  ),
  // ── Cleaning ──
  const Pro(
    id: 'p-nour-crew',
    name: 'Nour Cleaning Crew',
    nameAr: 'فريق نور للتنظيف',
    category: ServiceCategory.cleaning,
    rating: 4.8,
    reviewCount: 421,
    jobsDone: 1820,
    hourlyRate: 120,
    yearsExperience: 7,
    distanceKm: 2.7,
    availableToday: true,
    verified: true,
    topPro: true,
    responseMinutes: 12,
    area: 'Nasr City',
    areaAr: 'مدينة نصر',
    bio: 'A team of four led by Nour. Deep cleans, move-in cleans and '
        'post-renovation. We bring every product and tool.',
    bioAr: 'فريق من أربعة بقيادة نور. تنظيف عميق وتنظيف قبل السكن وبعد '
        'التشطيب. بنجيب كل الأدوات والمنظفات.',
    services: [
      ProService(
          id: 'deep',
          title: 'Deep clean (2-bed)',
          titleAr: 'تنظيف عميق (غرفتين)',
          fromPrice: 900,
          durationMin: 300),
      ProService(
          id: 'regular',
          title: 'Regular clean',
          titleAr: 'تنظيف دوري',
          fromPrice: 450,
          durationMin: 180),
      ProService(
          id: 'post',
          title: 'Post-renovation',
          titleAr: 'تنظيف بعد التشطيب',
          fromPrice: 1500,
          durationMin: 420),
    ],
  ),
  const Pro(
    id: 'p-salma-ibrahim',
    name: 'Salma Ibrahim',
    nameAr: 'سلمى إبراهيم',
    category: ServiceCategory.cleaning,
    rating: 4.7,
    reviewCount: 133,
    jobsDone: 600,
    hourlyRate: 100,
    yearsExperience: 5,
    distanceKm: 6.3,
    availableToday: false,
    verified: true,
    responseMinutes: 30,
    area: '6th of October',
    areaAr: '٦ أكتوبر',
    bio: 'Careful, quiet and on time. Sofa and carpet steam cleaning too.',
    bioAr: 'دقيقة وهادية وفي المعاد. وكمان تنظيف كنب وسجاد بالبخار.',
    services: [
      ProService(
          id: 'regular',
          title: 'Regular clean',
          titleAr: 'تنظيف دوري',
          fromPrice: 400,
          durationMin: 180),
      ProService(
          id: 'sofa',
          title: 'Sofa steam clean',
          titleAr: 'تنظيف كنب بالبخار',
          fromPrice: 350,
          durationMin: 90),
    ],
  ),
  // ── AC ──
  const Pro(
    id: 'p-karim-adel',
    name: 'Karim Adel',
    nameAr: 'كريم عادل',
    category: ServiceCategory.ac,
    rating: 4.8,
    reviewCount: 204,
    jobsDone: 760,
    hourlyRate: 220,
    yearsExperience: 11,
    distanceKm: 3.0,
    availableToday: true,
    verified: true,
    topPro: true,
    responseMinutes: 15,
    area: 'Heliopolis',
    areaAr: 'مصر الجديدة',
    bio: 'Split and central AC: service, gas top-up, install and relocation. '
        'Certified for Carrier, Sharp and LG.',
    bioAr: 'تكييفات سبليت ومركزي: صيانة وشحن فريون وتركيب ونقل. '
        'معتمد من كاريير وشارب وإل جي.',
    services: [
      ProService(
          id: 'service',
          title: 'AC service & clean',
          titleAr: 'صيانة وتنظيف تكييف',
          fromPrice: 300,
          durationMin: 60),
      ProService(
          id: 'gas',
          title: 'Gas top-up',
          titleAr: 'شحن فريون',
          fromPrice: 550,
          durationMin: 60),
      ProService(
          id: 'install',
          title: 'Install a split unit',
          titleAr: 'تركيب تكييف سبليت',
          fromPrice: 900,
          durationMin: 180),
    ],
  ),
  const Pro(
    id: 'p-tarek-hosny',
    name: 'Tarek Hosny',
    nameAr: 'طارق حسني',
    category: ServiceCategory.ac,
    rating: 4.4,
    reviewCount: 58,
    jobsDone: 205,
    hourlyRate: 180,
    yearsExperience: 6,
    distanceKm: 7.5,
    availableToday: true,
    verified: false,
    responseMinutes: 40,
    area: 'Mokattam',
    areaAr: 'المقطم',
    bio: 'Quick diagnostics and honest advice: repair or replace.',
    bioAr: 'تشخيص سريع ونصيحة بأمانة: تصليح ولا تغيير.',
    services: [
      ProService(
          id: 'service',
          title: 'AC service & clean',
          titleAr: 'صيانة وتنظيف تكييف',
          fromPrice: 260,
          durationMin: 60),
    ],
  ),
  // ── Carpentry ──
  const Pro(
    id: 'p-osta-ibrahim',
    name: 'Ibrahim Abdelaziz',
    nameAr: 'إبراهيم عبد العزيز',
    category: ServiceCategory.carpentry,
    rating: 5.0,
    reviewCount: 89,
    jobsDone: 450,
    hourlyRate: 210,
    yearsExperience: 26,
    distanceKm: 4.8,
    availableToday: false,
    verified: true,
    topPro: true,
    responseMinutes: 45,
    area: 'Shubra',
    areaAr: 'شبرا',
    bio: 'Third-generation carpenter. Doors, wardrobes, kitchen fronts and '
        'antique repair. Measure twice, cut once.',
    bioAr: 'نجار أباً عن جد. أبواب ودواليب وواجهات مطابخ وترميم أنتيكات. '
        'نقيس مرتين ونقص مرة.',
    services: [
      ProService(
          id: 'door',
          title: 'Fix or hang a door',
          titleAr: 'تصليح أو تركيب باب',
          fromPrice: 300,
          durationMin: 90),
      ProService(
          id: 'flatpack',
          title: 'Furniture assembly',
          titleAr: 'تركيب أثاث',
          fromPrice: 250,
          durationMin: 120),
      ProService(
          id: 'kitchen',
          title: 'Kitchen cabinet repair',
          titleAr: 'إصلاح دواليب مطبخ',
          fromPrice: 400,
          durationMin: 120),
    ],
  ),
  const Pro(
    id: 'p-youssef-nabil',
    name: 'Youssef Nabil',
    nameAr: 'يوسف نبيل',
    category: ServiceCategory.carpentry,
    rating: 4.6,
    reviewCount: 72,
    jobsDone: 260,
    hourlyRate: 160,
    yearsExperience: 7,
    distanceKm: 2.9,
    availableToday: true,
    verified: true,
    responseMinutes: 20,
    area: 'New Cairo',
    areaAr: 'القاهرة الجديدة',
    bio:
        'IKEA and flat-pack specialist. Curtain rails and shelves the same day.',
    bioAr: 'متخصص تركيب أثاث إيكيا. ستائر ورفوف في نفس اليوم.',
    services: [
      ProService(
          id: 'flatpack',
          title: 'Furniture assembly',
          titleAr: 'تركيب أثاث',
          fromPrice: 220,
          durationMin: 120),
      ProService(
          id: 'shelves',
          title: 'Shelves & curtain rails',
          titleAr: 'رفوف وستائر',
          fromPrice: 180,
          durationMin: 60),
    ],
  ),
  // ── Painting ──
  const Pro(
    id: 'p-walid-shawky',
    name: 'Walid Shawky',
    nameAr: 'وليد شوقي',
    category: ServiceCategory.painting,
    rating: 4.8,
    reviewCount: 117,
    jobsDone: 340,
    hourlyRate: 170,
    yearsExperience: 15,
    distanceKm: 5.2,
    availableToday: true,
    verified: true,
    topPro: true,
    responseMinutes: 18,
    area: 'Dokki',
    areaAr: 'الدقي',
    bio: 'Interior painting, wall putty and decorative finishes. Furniture '
        'covered, edges taped, no drips.',
    bioAr: 'دهانات داخلية ومعجون وتشطيبات ديكور. بنغطي العفش ونلزق الحروف، '
        'من غير نقطة على الأرض.',
    services: [
      ProService(
          id: 'room',
          title: 'Paint a room',
          titleAr: 'دهان أوضة',
          fromPrice: 1200,
          durationMin: 480),
      ProService(
          id: 'touch',
          title: 'Touch-ups & cracks',
          titleAr: 'معالجة شروخ وتلميع',
          fromPrice: 350,
          durationMin: 120),
    ],
  ),
  const Pro(
    id: 'p-amr-gaber',
    name: 'Amr Gaber',
    nameAr: 'عمرو جابر',
    category: ServiceCategory.painting,
    rating: 4.5,
    reviewCount: 46,
    jobsDone: 150,
    hourlyRate: 140,
    yearsExperience: 5,
    distanceKm: 8.1,
    availableToday: false,
    verified: false,
    responseMinutes: 50,
    area: 'Haram',
    areaAr: 'الهرم',
    bio: 'Affordable repaints for rentals, fast turnaround.',
    bioAr: 'دهانات بسعر معقول للشقق الإيجار وتسليم سريع.',
    services: [
      ProService(
          id: 'room',
          title: 'Paint a room',
          titleAr: 'دهان أوضة',
          fromPrice: 950,
          durationMin: 480),
    ],
  ),
];

const _reviewAuthors = [
  'Mariam A.',
  'Omar K.',
  'Dina S.',
  'Khaled M.',
  'Heba R.',
  'Ramy T.',
  'Yasmin F.',
  'Sherif N.',
];

const _reviewTexts = [
  'Arrived in the window he promised and the price matched the estimate exactly.',
  'Very tidy work, explained everything before starting. Booking again.',
  'وصل في المعاد وشغله نضيف جداً، وشرح كل حاجة قبل ما يبدأ.',
  'Found the real problem in ten minutes after two other guys failed.',
  'محترم جداً والسعر زي ما اتفقنا بالظبط. أنصح بيه.',
  'Polite, fast, and cleaned up after himself. Five stars.',
];

const _reviewTags = [
  ['On time', 'Fair price'],
  ['Clean work'],
  ['Polite', 'On time'],
  ['Expert'],
  ['Fair price', 'Clean work'],
  ['Polite'],
];

/// Deterministic set of reviews for each pro.
List<Review> seedReviewsFor(Pro pro, DateTime now) {
  final seed = pro.id.codeUnits.fold<int>(0, (a, b) => a + b);
  return List.generate(4, (i) {
    final k = (seed + i * 3) % _reviewTexts.length;
    final rating = pro.rating >= 4.8 ? 5 : (i == 2 ? 4 : 5);
    return Review(
      id: '${pro.id}-r$i',
      proId: pro.id,
      author: _reviewAuthors[(seed + i) % _reviewAuthors.length],
      rating: rating,
      comment: _reviewTexts[k],
      date: now.subtract(Duration(days: 3 + i * 9 + seed % 5)),
      tags: _reviewTags[k],
    );
  });
}

/// A believable booking history for the demo account.
List<Booking> seedBookingsFor(String userId, DateTime now) {
  final today = DateTime(now.year, now.month, now.day);
  Pro p(String id) => seedPros.firstWhere((x) => x.id == id);
  Booking make(
    String id,
    Pro pro,
    int serviceIndex,
    DateTime day,
    String slot,
    BookingStatus status, {
    int? rating,
  }) {
    final s = pro.services[serviceIndex];
    return Booking(
      id: id,
      userId: userId,
      proId: pro.id,
      proName: pro.name,
      proNameAr: pro.nameAr,
      category: pro.category,
      serviceTitle: s.title,
      serviceTitleAr: s.titleAr,
      estimate: s.fromPrice + 65,
      day: day,
      slot: slot,
      address: 'Building 14, Abbas El Akkad St., Nasr City',
      notes: '',
      status: status,
      createdAt: day.subtract(const Duration(days: 2)),
      rating: rating,
    );
  }

  return [
    make('b-1001', p('p-karim-adel'), 0, today.add(const Duration(days: 1)),
        '11:00', BookingStatus.confirmed),
    make('b-0994', p('p-nour-crew'), 1, today.subtract(const Duration(days: 4)),
        '09:00', BookingStatus.completed),
    make(
        'b-0950',
        p('p-mahmoud-saber'),
        0,
        today.subtract(const Duration(days: 19)),
        '15:00',
        BookingStatus.completed,
        rating: 5),
    make(
        'b-0921',
        p('p-walid-shawky'),
        1,
        today.subtract(const Duration(days: 33)),
        '13:00',
        BookingStatus.cancelled),
  ];
}

const List<SavedAddress> seedAddresses = [
  SavedAddress(
      id: 'home',
      label: 'Home',
      line: 'Building 14, Abbas El Akkad St., Nasr City'),
  SavedAddress(
      id: 'parents', label: "Parents'", line: '22 El Merghany St., Heliopolis'),
];
