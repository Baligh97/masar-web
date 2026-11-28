import 'package:latlong2/latlong.dart';
import 'models.dart';

/// بيانات النموذج الأولي لواجهة جدة البحرية (المواقع مأخوذة تقريبياً من خرائط OpenStreetMap،
/// وأسماء المنشآت التجارية افتراضية لأغراض العرض).
const center = LatLng(21.6060, 39.1078);

const gates = <Gate>[
  Gate('g1', 'البوابة الجنوبية', 'South Gate', LatLng(21.5868, 39.1086)),
  Gate('g2', 'البوابة الوسطى (روشن)', 'Central Gate (ROSHN)', LatLng(21.5996, 39.1088)),
  Gate('g3', 'البوابة الشمالية', 'North Gate', LatLng(21.6180, 39.1086)),
];

/// مسار ممشى الكورنيش المستخدم في حساب مسارات المشي
const promenade = <LatLng>[
  LatLng(21.5858, 39.1080),
  LatLng(21.5872, 39.1068),
  LatLng(21.5895, 39.1063),
  LatLng(21.5919, 39.1066),
  LatLng(21.5940, 39.1063),
  LatLng(21.5957, 39.1061),
  LatLng(21.5975, 39.1062),
  LatLng(21.5990, 39.1072),
  LatLng(21.6015, 39.1071),
  LatLng(21.6043, 39.1074),
  LatLng(21.6071, 39.1072),
  LatLng(21.6100, 39.1077),
  LatLng(21.6137, 39.1073),
  LatLng(21.6155, 39.1077),
  LatLng(21.6185, 39.1076),
  LatLng(21.6210, 39.1075),
  LatLng(21.6232, 39.1078),
  LatLng(21.6248, 39.1066),
  LatLng(21.6260, 39.1052),
];

const places = <Place>[
  Place(
    id: 'p_roshn', nameAr: 'واجهة روشن البحرية', nameEn: 'ROSHN Waterfront', cat: Cat.landmark,
    pos: LatLng(21.59885, 39.10763), rating: 4.8, reviews: 12460, tags: ['relax', 'photo', 'family', 'sea'],
    descAr: 'قلب الواجهة البحرية الجديدة بجدة؛ ممشى بحري واسع، مسطحات خضراء، نوافير تفاعلية وإطلالات خلابة على البحر الأحمر وقت الغروب.',
    descEn: 'The heart of the new Jeddah waterfront: a wide seaside promenade, lawns, interactive fountains and stunning Red Sea sunset views.',
  ),
  Place(
    id: 'p_museum', nameAr: 'متحف جدة المفتوح', nameEn: 'Jeddah Open-Air Museum', cat: Cat.museum,
    pos: LatLng(21.61025, 39.11081), rating: 4.6, reviews: 3120, tags: ['culture', 'art', 'photo', 'relax'],
    book: BookKind.ticket, fee: 30, hoursAr: 'يومياً 9:00 ص – 11:00 م', hoursEn: 'Daily 9:00 AM – 11:00 PM',
    descAr: 'متحف في الهواء الطلق يضم أعمالاً نحتية لفنانين عالميين وسعوديين. التذكرة تشمل جولة إرشادية صوتية ذكية بلغتك.',
    descEn: 'An open-air museum with sculptures by Saudi and international artists. Ticket includes a smart audio-guided tour in your language.',
  ),
  Place(
    id: 'p_carpet', nameAr: 'مجسم البساط الطائر', nameEn: 'Flying Carpet Sculpture', cat: Cat.museum,
    pos: LatLng(21.62318, 39.10968), rating: 4.5, reviews: 2210, tags: ['art', 'photo', 'culture'],
    descAr: 'من أشهر مجسمات جدة الفنية، ونقطة تصوير مثالية عند الغروب.',
    descEn: 'One of Jeddah’s most famous sculptures and a perfect sunset photo spot.',
  ),
  Place(
    id: 'p_mural', nameAr: 'جدارية الملك عبدالله', nameEn: 'King Abdullah Mural', cat: Cat.landmark,
    pos: LatLng(21.58623, 39.10898), rating: 4.4, reviews: 980, tags: ['art', 'culture', 'photo'],
    descAr: 'جدارية فنية عند المدخل الجنوبي للواجهة تحكي قصة تطور مدينة جدة.',
    descEn: 'An art mural at the southern entrance telling the story of Jeddah’s development.',
  ),
  Place(
    id: 'p_island_mosque', nameAr: 'مسجد الجزيرة', nameEn: 'Island Mosque', cat: Cat.landmark,
    pos: LatLng(21.5971, 39.10542), rating: 4.9, reviews: 4300, tags: ['culture', 'photo', 'relax'],
    descAr: 'مسجد مميز مطل على البحر مباشرة، بتصميم معماري أنيق ومشهد ساحر ليلاً.',
    descEn: 'A distinctive mosque right on the sea, with elegant architecture and a magical night view.',
  ),
  Place(
    id: 'p_circuit', nameAr: 'حلبة كورنيش جدة', nameEn: 'Jeddah Corniche Circuit', cat: Cat.sports,
    pos: LatLng(21.6262, 39.1048), rating: 4.9, reviews: 8750, tags: ['sports', 'entertainment', 'photo'],
    book: BookKind.ticket, fee: 150, hoursAr: 'جولات يومية 4:00 م – 10:00 م', hoursEn: 'Daily tours 4:00 – 10:00 PM',
    descAr: 'أسرع حلبة شوارع في العالم. احجز جولة خلف الكواليس وتجربة المحاكي الاحترافي.',
    descEn: 'The world’s fastest street circuit. Book a behind-the-scenes tour and pro simulator experience.',
  ),
  Place(
    id: 'p_track', nameAr: 'مسار الجري والدراجات', nameEn: 'Running & Cycling Track', cat: Cat.sports,
    pos: LatLng(21.6071, 39.10690), rating: 4.7, reviews: 2650, tags: ['sports', 'relax', 'sea'],
    book: BookKind.ticket, fee: 25, hoursAr: 'تأجير الدراجات 6:00 ص – 12:00 م', hoursEn: 'Bike rental 6:00 AM – 12:00 AM',
    descAr: 'مسار مخصص للجري والدراجات بطول 7 كم بمحاذاة البحر. التذكرة: تأجير دراجة لمدة ساعة.',
    descEn: 'A 7 km dedicated running & cycling track along the sea. Ticket: one-hour bike rental.',
  ),
  Place(
    id: 'p_courts', nameAr: 'الملاعب الرياضية الشاطئية', nameEn: 'Beach Sports Courts', cat: Cat.sports,
    pos: LatLng(21.5935, 39.10900), rating: 4.5, reviews: 1430, tags: ['sports', 'family', 'entertainment'],
    book: BookKind.ticket, fee: 40, hoursAr: '4:00 م – 1:00 ص', hoursEn: '4:00 PM – 1:00 AM',
    descAr: 'ملاعب كرة طائرة شاطئية وبادل وكرة سلة. احجز ملعبك بالساعة.',
    descEn: 'Beach volleyball, padel and basketball courts. Book your court by the hour.',
  ),
  Place(
    id: 'p_kids', nameAr: 'منتزه ألعاب الأطفال', nameEn: 'Kids Playground Park', cat: Cat.family,
    pos: LatLng(21.5949, 39.10944), rating: 4.6, reviews: 3890, tags: ['family', 'entertainment', 'relax'],
    descAr: 'منطقة ألعاب آمنة ومظللة للأطفال مع جلسات عائلية وأكشاك وجبات خفيفة.',
    descEn: 'A safe, shaded play area for kids with family seating and snack kiosks.',
  ),
  Place(
    id: 'p_marina', nameAr: 'مرسى الواجهة – الجولات البحرية', nameEn: 'Waterfront Marina Boat Tours', cat: Cat.sea,
    pos: LatLng(21.62528, 39.10436), rating: 4.8, reviews: 2980, tags: ['sea', 'photo', 'family', 'entertainment'],
    book: BookKind.ticket, fee: 120, hoursAr: 'رحلات كل ساعتين 10:00 ص – 10:00 م', hoursEn: 'Every 2 hours 10 AM – 10 PM',
    descAr: 'جولات بالقارب على ساحل جدة، وأجملها رحلة الغروب. الأطفال بنصف السعر.',
    descEn: 'Boat tours along the Jeddah coast — the sunset cruise is the highlight. Kids half price.',
    offerAr: 'خصم 15% لمستخدمي مَسار', offerEn: '15% off for MASAR users',
  ),
  Place(
    id: 'p_kayak', nameAr: 'مركز الكاياك والتجديف', nameEn: 'Kayak & Paddle Center', cat: Cat.sea,
    pos: LatLng(21.6020, 39.10620), rating: 4.6, reviews: 1120, tags: ['sea', 'sports'],
    book: BookKind.ticket, fee: 80, hoursAr: '7:00 ص – 6:00 م', hoursEn: '7:00 AM – 6:00 PM',
    descAr: 'تجديف وكاياك ولوح الوقوف SUP مع مدربين معتمدين ومعدات سلامة كاملة.',
    descEn: 'Kayak and stand-up paddle with certified coaches and full safety gear.',
  ),
  Place(
    id: 'p_diving', nameAr: 'نادي الغوص – الشعاب المرجانية', nameEn: 'Red Sea Diving Club', cat: Cat.sea,
    pos: LatLng(21.5905, 39.10580), rating: 4.8, reviews: 760, tags: ['sea', 'sports', 'photo'],
    book: BookKind.ticket, fee: 350, hoursAr: '7:00 ص – 4:00 م', hoursEn: '7:00 AM – 4:00 PM',
    descAr: 'اكتشف الشعاب المرجانية في البحر الأحمر مع تجربة غوص للمبتدئين أو رحلات للمحترفين.',
    descEn: 'Discover Red Sea coral reefs with beginner dives or pro trips.',
  ),
  Place(
    id: 'p_mall', nameAr: 'رد سي مول', nameEn: 'Red Sea Mall', cat: Cat.shopping,
    pos: LatLng(21.62772, 39.11100), rating: 4.5, reviews: 15600, price: 2, tags: ['shopping', 'food', 'family'],
    hoursAr: '10:00 ص – 12:00 م', hoursEn: '10:00 AM – 12:00 AM',
    descAr: 'وجهة تسوق كبرى بالقرب من الطرف الشمالي للواجهة، تضم مئات المتاجر والمطاعم.',
    descEn: 'A major shopping destination near the north end of the waterfront.',
  ),
  Place(
    id: 'p_market', nameAr: 'سوق الحِرف والتراث', nameEn: 'Heritage Crafts Market', cat: Cat.shopping,
    pos: LatLng(21.6045, 39.10800), rating: 4.4, reviews: 640, price: 1, tags: ['culture', 'shopping', 'art'],
    hoursAr: '4:00 م – 12:00 م', hoursEn: '4:00 PM – 12:00 AM',
    descAr: 'أكشاك للحرف الحجازية والمنتجات المحلية من رواد الأعمال والأسر المنتجة.',
    descEn: 'Stalls for Hijazi crafts and local products by entrepreneurs and home businesses.',
  ),
  Place(
    id: 'f_sadaf', nameAr: 'مطعم صدفة البحر', nameEn: 'Sadaf Seafood', cat: Cat.food,
    pos: LatLng(21.59192, 39.10677), rating: 4.7, reviews: 2140, price: 3, tags: ['food', 'sea'],
    book: BookKind.table, hoursAr: '1:00 م – 1:00 ص', hoursEn: '1:00 PM – 1:00 AM',
    descAr: 'مأكولات بحرية طازجة من البحر الأحمر بإطلالة مباشرة على الماء.',
    descEn: 'Fresh Red Sea seafood with a direct water view.',
    offerAr: 'مشروب مجاني عند الحجز عبر مَسار', offerEn: 'Free drink when booking via MASAR',
  ),
  Place(
    id: 'f_hijazi', nameAr: 'مطعم بيت حجازي', nameEn: 'Bait Hijazi Restaurant', cat: Cat.food,
    pos: LatLng(21.6137, 39.10721), rating: 4.8, reviews: 3310, price: 2, tags: ['food', 'culture', 'family'],
    book: BookKind.table, hoursAr: '12:00 م – 12:00 ص', hoursEn: '12:00 PM – 12:00 AM',
    descAr: 'أطباق حجازية أصيلة: سليق، مطبق، فول وتميس في أجواء جداوية تراثية.',
    descEn: 'Authentic Hijazi dishes in a traditional Jeddah atmosphere.',
  ),
  Place(
    id: 'f_grill', nameAr: 'مشويات الكورنيش', nameEn: 'Corniche Grill House', cat: Cat.food,
    pos: LatLng(21.62304, 39.10811), rating: 4.5, reviews: 1870, price: 2, tags: ['food', 'family', 'entertainment'],
    book: BookKind.table, hoursAr: '5:00 م – 2:00 ص', hoursEn: '5:00 PM – 2:00 AM',
    descAr: 'مشويات على الفحم وجلسات خارجية عائلية بالقرب من البساط الطائر.',
    descEn: 'Charcoal grills and outdoor family seating near the Flying Carpet.',
  ),
  Place(
    id: 'c_marsa', nameAr: 'مقهى المرسى', nameEn: 'Al Marsa Café', cat: Cat.cafe,
    pos: LatLng(21.60716, 39.10735), rating: 4.6, reviews: 1560, price: 1, tags: ['food', 'relax', 'photo'],
    book: BookKind.table, hoursAr: '6:00 ص – 2:00 ص', hoursEn: '6:00 AM – 2:00 AM',
    descAr: 'قهوة مختصة وحلويات محلية بجلسات خارجية على الممشى.',
    descEn: 'Specialty coffee and local sweets with outdoor seating on the promenade.',
  ),
  Place(
    id: 'c_sunset', nameAr: 'مقهى الغروب', nameEn: 'Sunset Specialty Coffee', cat: Cat.cafe,
    pos: LatLng(21.61520, 39.10815), rating: 4.7, reviews: 2030, price: 1, tags: ['food', 'relax', 'photo'],
    book: BookKind.table, hoursAr: '7:00 ص – 1:00 ص', hoursEn: '7:00 AM – 1:00 AM',
    descAr: 'أفضل مكان لمشاهدة الغروب مع كوب قهوة سعودية.',
    descEn: 'The best spot to watch the sunset with a cup of Saudi coffee.',
  ),
  Place(
    id: 'c_gelato', nameAr: 'جيلاتو الواجهة', nameEn: 'Waterfront Gelato', cat: Cat.cafe,
    pos: LatLng(21.59549, 39.10584), rating: 4.5, reviews: 990, price: 1, tags: ['food', 'family'],
    hoursAr: '2:00 م – 1:00 ص', hoursEn: '2:00 PM – 1:00 AM',
    descAr: 'آيس كريم إيطالي بنكهات محلية مثل التمر والهيل.',
    descEn: 'Italian gelato with local flavours like dates and cardamom.',
  ),
  Place(
    id: 'h_pearl', nameAr: 'فندق لؤلؤة الواجهة', nameEn: 'Waterfront Pearl Hotel', cat: Cat.hotel,
    pos: LatLng(21.60358, 39.10884), rating: 4.7, reviews: 2470, price: 3, tags: ['relax', 'sea'],
    book: BookKind.room, fee: 950, hoursAr: 'الاستقبال 24 ساعة', hoursEn: 'Reception 24h',
    descAr: 'فندق 5 نجوم بغرف مطلة على البحر ومسبح لا متناهي وسبا.',
    descEn: '5-star hotel with sea-view rooms, infinity pool and spa.',
  ),
  Place(
    id: 'h_resort', nameAr: 'منتجع كورنيش جدة', nameEn: 'Jeddah Corniche Resort', cat: Cat.hotel,
    pos: LatLng(21.58751, 39.10577), rating: 4.6, reviews: 1980, price: 3, tags: ['relax', 'sea', 'family'],
    book: BookKind.room, fee: 780, hoursAr: 'الاستقبال 24 ساعة', hoursEn: 'Reception 24h',
    descAr: 'منتجع عائلي بشاطئ خاص وأنشطة للأطفال.',
    descEn: 'Family resort with a private beach and kids activities.',
  ),
  Place(
    id: 'h_city', nameAr: 'فندق سيتي سايد', nameEn: 'Cityside Inn', cat: Cat.hotel,
    pos: LatLng(21.62791, 39.10978), rating: 4.3, reviews: 1240, price: 2, tags: ['shopping', 'relax'],
    book: BookKind.room, fee: 420, hoursAr: 'الاستقبال 24 ساعة', hoursEn: 'Reception 24h',
    descAr: 'خيار اقتصادي مريح بجوار رد سي مول والحلبة.',
    descEn: 'A comfortable budget option next to Red Sea Mall and the circuit.',
  ),
  Place(
    id: 's_info', nameAr: 'مركز خدمة الزوار', nameEn: 'Visitor Info Center', cat: Cat.service,
    pos: LatLng(21.5995, 39.10800), rating: 4.6, reviews: 310, tags: ['service'],
    descAr: 'معلومات، خرائط، مفقودات، وتأجير عربات الأطفال والكراسي المتحركة.',
    descEn: 'Information, maps, lost & found, stroller and wheelchair rental.',
  ),
  Place(
    id: 's_parking1', nameAr: 'مواقف السيارات P1', nameEn: 'Parking P1', cat: Cat.service,
    pos: LatLng(21.5990, 39.10950), rating: 4.2, reviews: 520, tags: ['service'],
    descAr: 'مواقف قريبة من البوابة الوسطى – 650 موقفاً.', descEn: 'Near the central gate – 650 spaces.',
  ),
  Place(
    id: 's_parking3', nameAr: 'مواقف السيارات P3', nameEn: 'Parking P3', cat: Cat.service,
    pos: LatLng(21.6150, 39.10950), rating: 4.1, reviews: 430, tags: ['service'],
    descAr: 'مواقف قريبة من البوابة الشمالية – 480 موقفاً.', descEn: 'Near the north gate – 480 spaces.',
  ),
  Place(
    id: 's_wc', nameAr: 'دورات المياه', nameEn: 'Restrooms', cat: Cat.service,
    pos: LatLng(21.6015, 39.10785), rating: 4.0, reviews: 210, tags: ['service'],
    descAr: 'دورات مياه نظيفة للرجال والنساء مع غرفة لتغيير ملابس الأطفال.',
    descEn: 'Clean restrooms with a baby-changing room.',
  ),
  Place(
    id: 's_aid', nameAr: 'الإسعافات الأولية', nameEn: 'First Aid', cat: Cat.service,
    pos: LatLng(21.6100, 39.10850), rating: 4.8, reviews: 95, tags: ['service'],
    descAr: 'نقطة إسعاف أولي بطاقم طبي على مدار الساعة.', descEn: '24/7 first-aid point with medical staff.',
  ),
  Place(
    id: 's_mosque', nameAr: 'مسجد عبدالقادر فقيه', nameEn: 'Abdulqadir Faqih Mosque', cat: Cat.service,
    pos: LatLng(21.58721, 39.10786), rating: 4.8, reviews: 1500, tags: ['service', 'culture'],
    descAr: 'مسجد قريب من البوابة الجنوبية مع مصلى للنساء.', descEn: 'Mosque near the south gate with a women’s prayer area.',
  ),
];

const events = <EventItem>[
  EventItem(id: 'e1', titleAr: 'عرض الألعاب النارية الليلي', titleEn: 'Fireworks Night Show', placeId: 'p_roshn', dayOffset: 0, time: '9:00 PM', price: 0, tags: ['entertainment', 'family', 'photo'], cat: Cat.family,
      descAr: 'عرض ألعاب نارية مبهر فوق البحر مصحوب بالموسيقى.', descEn: 'A dazzling fireworks show over the sea with music.'),
  EventItem(id: 'e2', titleAr: 'جولة قارب الغروب', titleEn: 'Sunset Boat Cruise', placeId: 'p_marina', dayOffset: 0, time: '5:30 PM', price: 120, tags: ['sea', 'photo', 'relax'], cat: Cat.sea,
      descAr: 'رحلة لمدة 90 دقيقة على ساحل جدة وقت الغروب.', descEn: 'A 90-minute cruise along the coast at sunset.'),
  EventItem(id: 'e3', titleAr: 'سوق الحِرف الحجازية', titleEn: 'Hijazi Crafts Fair', placeId: 'p_market', dayOffset: 1, time: '4:00 PM', price: 0, tags: ['culture', 'shopping', 'art'], cat: Cat.shopping,
      descAr: 'معرض للحرف اليدوية والمنتجات المحلية للأسر المنتجة.', descEn: 'Handicrafts and local products by home businesses.'),
  EventItem(id: 'e4', titleAr: 'تجربة الغوص للمبتدئين', titleEn: 'Discover Scuba Diving', placeId: 'p_diving', dayOffset: 1, time: '8:00 AM', price: 350, tags: ['sea', 'sports'], cat: Cat.sea,
      descAr: 'غوصتك الأولى مع مدرب معتمد، تشمل المعدات والتصوير.', descEn: 'Your first dive with a certified coach, gear and photos included.'),
  EventItem(id: 'e5', titleAr: 'ماراثون الواجهة البحرية 5 كم', titleEn: 'Waterfront Fun Run 5K', placeId: 'p_track', dayOffset: 2, time: '6:00 AM', price: 50, tags: ['sports'], cat: Cat.sports,
      descAr: 'سباق ممتع لجميع الأعمار مع ميداليات للمشاركين.', descEn: 'A fun race for all ages with finisher medals.'),
  EventItem(id: 'e6', titleAr: 'جولة فنية بصحبة مرشد', titleEn: 'Guided Art Walk', placeId: 'p_museum', dayOffset: 2, time: '5:00 PM', price: 30, tags: ['art', 'culture'], cat: Cat.museum,
      descAr: 'تعرّف على قصص المجسمات الفنية في متحف جدة المفتوح.', descEn: 'Discover the stories behind the open-air sculptures.'),
  EventItem(id: 'e7', titleAr: 'حفل موسيقي على المسرح المفتوح', titleEn: 'Open-Air Concert', placeId: 'p_roshn', dayOffset: 3, time: '8:30 PM', price: 95, tags: ['entertainment', 'culture'], cat: Cat.landmark,
      descAr: 'أمسية موسيقية لفرق سعودية على مسرح الواجهة.', descEn: 'A musical evening with Saudi bands on the waterfront stage.'),
  EventItem(id: 'e8', titleAr: 'ليلة الطعام الحجازي', titleEn: 'Hijazi Food Night', placeId: 'f_hijazi', dayOffset: 3, time: '7:00 PM', price: 0, tags: ['food', 'culture'], cat: Cat.food,
      descAr: 'تذوّق أطباق جدة الشعبية مع عروض حية.', descEn: 'Taste Jeddah’s popular dishes with live shows.'),
  EventItem(id: 'e9', titleAr: 'عرض الطائرات المسيّرة', titleEn: 'Drone Light Show', placeId: 'p_carpet', dayOffset: 4, time: '9:30 PM', price: 0, tags: ['entertainment', 'photo', 'family'], cat: Cat.family,
      descAr: '500 طائرة مسيّرة ترسم لوحات من تراث جدة في السماء.', descEn: '500 drones painting Jeddah heritage in the sky.'),
  EventItem(id: 'e10', titleAr: 'بطولة كرة الطائرة الشاطئية', titleEn: 'Beach Volleyball Cup', placeId: 'p_courts', dayOffset: 5, time: '5:00 PM', price: 25, tags: ['sports', 'entertainment'], cat: Cat.sports,
      descAr: 'مباريات حماسية بين فرق الهواة ومنطقة مشجعين.', descEn: 'Exciting amateur matches with a fan zone.'),
  EventItem(id: 'e11', titleAr: 'سينما تحت النجوم', titleEn: 'Cinema Under the Stars', placeId: 'p_roshn', dayOffset: 6, time: '8:00 PM', price: 60, tags: ['family', 'entertainment'], cat: Cat.family,
      descAr: 'عرض فيلم عائلي على شاشة عملاقة أمام البحر.', descEn: 'A family movie on a giant screen by the sea.'),
  EventItem(id: 'e12', titleAr: 'تجربة القيادة في الحلبة', titleEn: 'Circuit Track Experience', placeId: 'p_circuit', dayOffset: 7, time: '4:00 PM', price: 150, tags: ['sports', 'entertainment'], cat: Cat.sports,
      descAr: 'جولة في حلبة كورنيش جدة مع محاكي سباقات احترافي.', descEn: 'Tour the Jeddah Corniche Circuit plus a pro racing simulator.'),
];

Place placeById(String id) => places.firstWhere((p) => p.id == id);
Gate gateById(String id) => gates.firstWhere((g) => g.id == id, orElse: () => gates[1]);
