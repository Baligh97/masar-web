import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

/// ألوان هوية مَسار
class MC {
  static const navy = Color(0xFF0A2E4D);
  static const teal = Color(0xFF19C3B4);
  static const deep = Color(0xFF0E5E74);
  static const coral = Color(0xFFFF7A59);
  static const sand = Color(0xFFF6EFE4);
  static const bg = Color(0xFFF5F8FA);
  static const ink = Color(0xFF1B2733);
  static const muted = Color(0xFF6B7C8C);
}

enum Cat { landmark, museum, sports, sea, family, food, cafe, hotel, shopping, service }

class CatInfo {
  final String ar, en;
  final IconData icon;
  final Color color;
  const CatInfo(this.ar, this.en, this.icon, this.color);
}

const catInfo = <Cat, CatInfo>{
  Cat.landmark: CatInfo('معالم', 'Landmarks', Icons.location_city_rounded, Color(0xFF0E5E74)),
  Cat.museum: CatInfo('متاحف وفنون', 'Museums & Art', Icons.museum_rounded, Color(0xFF7B5CD6)),
  Cat.sports: CatInfo('رياضة', 'Sports', Icons.directions_run_rounded, Color(0xFF2E9D57)),
  Cat.sea: CatInfo('أنشطة بحرية', 'Sea Activities', Icons.sailing_rounded, Color(0xFF1E88E5)),
  Cat.family: CatInfo('عائلي', 'Family', Icons.family_restroom_rounded, Color(0xFFF2A93B)),
  Cat.food: CatInfo('مطاعم', 'Restaurants', Icons.restaurant_rounded, Color(0xFFFF7A59)),
  Cat.cafe: CatInfo('مقاهي', 'Cafés', Icons.local_cafe_rounded, Color(0xFFA0673F)),
  Cat.hotel: CatInfo('فنادق', 'Hotels', Icons.hotel_rounded, Color(0xFF0A2E4D)),
  Cat.shopping: CatInfo('تسوق', 'Shopping', Icons.shopping_bag_rounded, Color(0xFFD6457A)),
  Cat.service: CatInfo('خدمات', 'Services', Icons.local_parking_rounded, Color(0xFF607D8B)),
};

/// اهتمامات المستخدم (أبعاد متجه التفضيلات في محرك التوصيات)
class Interest {
  final String key, ar, en;
  final IconData icon;
  const Interest(this.key, this.ar, this.en, this.icon);
}

const interestsList = <Interest>[
  Interest('culture', 'ثقافة وتراث', 'Culture & Heritage', Icons.account_balance_rounded),
  Interest('food', 'مطاعم ومقاهي', 'Food & Coffee', Icons.restaurant_menu_rounded),
  Interest('family', 'أنشطة عائلية', 'Family Fun', Icons.child_care_rounded),
  Interest('sports', 'رياضة ولياقة', 'Sports & Fitness', Icons.sports_volleyball_rounded),
  Interest('sea', 'البحر والقوارب', 'Sea & Boats', Icons.waves_rounded),
  Interest('art', 'فنون ومجسمات', 'Art & Sculptures', Icons.palette_rounded),
  Interest('shopping', 'تسوق', 'Shopping', Icons.local_mall_rounded),
  Interest('relax', 'استرخاء وطبيعة', 'Relax & Nature', Icons.spa_rounded),
  Interest('entertainment', 'ترفيه وفعاليات', 'Entertainment', Icons.celebration_rounded),
  Interest('photo', 'تصوير', 'Photography', Icons.photo_camera_rounded),
];

Interest? interestByKey(String k) {
  for (final i in interestsList) {
    if (i.key == k) return i;
  }
  return null;
}

enum BookKind { none, ticket, table, room }

class Place {
  final String id, nameAr, nameEn, descAr, descEn, hoursAr, hoursEn;
  final Cat cat;
  final LatLng pos;
  final double rating;
  final int reviews;
  final int price; // 0 مجاني ، 1-3 مستوى السعر
  final List<String> tags;
  final BookKind book;
  final double fee; // سعر التذكرة / الغرفة بالريال
  final String? offerAr, offerEn;
  const Place({
    required this.id,
    required this.nameAr,
    required this.nameEn,
    required this.cat,
    required this.pos,
    required this.rating,
    required this.reviews,
    required this.tags,
    required this.descAr,
    required this.descEn,
    this.hoursAr = 'مفتوح على مدار الساعة',
    this.hoursEn = 'Open 24/7',
    this.price = 0,
    this.book = BookKind.none,
    this.fee = 0,
    this.offerAr,
    this.offerEn,
  });
  String name(bool ar) => ar ? nameAr : nameEn;
  String desc(bool ar) => ar ? descAr : descEn;
  String hours(bool ar) => ar ? hoursAr : hoursEn;
  CatInfo get info => catInfo[cat]!;
}

class EventItem {
  final String id, titleAr, titleEn, descAr, descEn, placeId, time;
  final int dayOffset;
  final double price;
  final List<String> tags;
  final Cat cat;
  const EventItem({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.descAr,
    required this.descEn,
    required this.placeId,
    required this.dayOffset,
    required this.time,
    required this.price,
    required this.tags,
    required this.cat,
  });
  String title(bool ar) => ar ? titleAr : titleEn;
  String desc(bool ar) => ar ? descAr : descEn;
  DateTime get date {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day).add(Duration(days: dayOffset));
  }
}

class Gate {
  final String id, ar, en;
  final LatLng pos;
  const Gate(this.id, this.ar, this.en, this.pos);
  String name(bool ar_) => ar_ ? ar : en;
}

class Ticket {
  final String id, title, place, dateLabel, time, kind, placeId;
  final int adults, children;
  final double total;
  final DateTime created;
  Ticket({
    required this.id,
    required this.title,
    required this.place,
    required this.dateLabel,
    required this.time,
    required this.kind,
    required this.placeId,
    required this.adults,
    required this.children,
    required this.total,
    required this.created,
  });
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'place': place,
        'dateLabel': dateLabel,
        'time': time,
        'kind': kind,
        'placeId': placeId,
        'adults': adults,
        'children': children,
        'total': total,
        'created': created.toIso8601String(),
      };
  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'],
        title: j['title'],
        place: j['place'],
        dateLabel: j['dateLabel'],
        time: j['time'],
        kind: j['kind'],
        placeId: j['placeId'],
        adults: j['adults'],
        children: j['children'],
        total: (j['total'] as num).toDouble(),
        created: DateTime.parse(j['created']),
      );
}

const _daysAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
const _daysEn = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _monAr = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];
const _monEn = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String dayName(DateTime d, bool ar) => ar ? _daysAr[d.weekday - 1] : _daysEn[d.weekday - 1];
String monthName(DateTime d, bool ar) => ar ? _monAr[d.month - 1] : _monEn[d.month - 1];
String fmtDate(DateTime d, bool ar) => '${dayName(d, ar)} ${d.day} ${monthName(d, ar)}';
String fmtMoney(double v, bool ar) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);
  return ar ? '$s ر.س' : 'SAR $s';
}

String fmtDist(double m, bool ar) {
  if (m < 1000) return ar ? '${m.round()} م' : '${m.round()} m';
  return ar ? '${(m / 1000).toStringAsFixed(1)} كم' : '${(m / 1000).toStringAsFixed(1)} km';
}
