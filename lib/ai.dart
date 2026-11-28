import 'dart:math';
import 'package:latlong2/latlong.dart';
import 'data.dart';
import 'models.dart';
import 'state.dart';

/// ===================== محرك التوصيات الذكي =====================
/// نموذج هجين يعمل على الجهاز (On-device):
///  1) تصفية قائمة على المحتوى (Content-Based Filtering) عبر تشابه جيب التمام
///     بين متجه تفضيلات المستخدم ومتجه سمات المكان.
///  2) عامل السياق: وقت اليوم + نوع المرافقين + المسافة من موقع الزائر.
///  3) عامل الشعبية (التقييم وعدد المراجعات) مع مكافأة الاكتشاف للأماكن غير المزورة.
///  ويتعلم النموذج ضمنياً من سلوك المستخدم (مشاهدة، مفضلة، حجز).

class Rec {
  final Place place;
  final double score;
  final int match; // نسبة التطابق المعروضة
  final String reasonAr, reasonEn;
  Rec(this.place, this.score, this.match, this.reasonAr, this.reasonEn);
  String reason(bool ar) => ar ? reasonAr : reasonEn;
}

class Recommender {
  static const _dist = Distance();

  static Map<String, double> contextTags(DateTime now, String companions) {
    final h = now.hour;
    final m = <String, double>{};
    void add(String k, double v) => m[k] = (m[k] ?? 0) + v;
    if (h >= 5 && h < 11) {
      add('sports', 1);
      add('relax', .6);
      add('culture', .4);
    } else if (h >= 11 && h < 16) {
      add('culture', .7);
      add('shopping', .8);
      add('food', .6);
    } else if (h >= 16 && h < 19) {
      add('sea', 1);
      add('photo', 1);
      add('relax', .5);
    } else {
      add('food', 1);
      add('entertainment', 1);
      add('photo', .3);
    }
    switch (companions) {
      case 'family':
        add('family', 1);
        break;
      case 'friends':
        add('entertainment', .7);
        add('sports', .5);
        break;
      case 'couple':
        add('relax', .7);
        add('food', .5);
        break;
      default:
        add('culture', .3);
        add('sports', .3);
    }
    return m;
  }

  static double cosine(Map<String, double> u, List<String> tags) {
    final t = tags.where((e) => interestByKey(e) != null).toList();
    if (t.isEmpty) return 0;
    double dot = 0, nu = 0;
    for (final v in u.values) {
      nu += v * v;
    }
    for (final k in t) {
      dot += u[k] ?? 0;
    }
    if (nu == 0) return 0;
    return dot / (sqrt(nu) * sqrt(t.length));
  }

  static List<Rec> recommend(AppState s, {int n = 8, DateTime? now, LatLng? from, Cat? only}) {
    now ??= DateTime.now();
    from ??= gateById(s.gateId).pos;
    final u = s.interests.isEmpty ? {for (final i in interestsList) i.key: .5} : s.interests;
    final ctx = contextTags(now, s.companions);
    final out = <Rec>[];
    for (final p in places) {
      if (p.cat == Cat.service) continue;
      if (only != null && p.cat != only) continue;
      final content = cosine(u, p.tags); // 0..1
      final ctxScore = cosine(ctx, p.tags).clamp(0.0, 1.0);
      final pop = ((p.rating - 4.0) / 1.0).clamp(0.0, 1.0) * .7 + (log(p.reviews + 1) / log(16000)).clamp(0.0, 1.0) * .3;
      final d = _dist.as(LengthUnit.Meter, from, p.pos);
      final near = (1 - d / 5000).clamp(0.0, 1.0);
      final novelty = (s.views[p.id] ?? 0) == 0 ? 1.0 : .4;
      final score = .50 * content + .20 * ctxScore + .15 * pop + .10 * near + .05 * novelty;
      // تفسير التوصية (ذكاء اصطناعي قابل للتفسير XAI)
      String rA, rE;
      String? topTag;
      double best = -1;
      for (final t in p.tags) {
        final w = u[t] ?? 0;
        if (interestByKey(t) != null && w > best) {
          best = w;
          topTag = t;
        }
      }
      final h = now.hour;
      if (ctxScore > .55 && h >= 16 && h < 19 && p.tags.contains('sea')) {
        rA = 'مثالي لوقت الغروب الآن';
        rE = 'Perfect for sunset time';
      } else if (topTag != null && best >= .5) {
        final it = interestByKey(topTag)!;
        rA = 'لأنك تحب ${it.ar}';
        rE = 'Because you like ${it.en}';
      } else if (ctxScore > .5) {
        rA = s.companions == 'family' ? 'مناسب للعائلة في هذا الوقت' : 'يناسب وقتك الآن';
        rE = s.companions == 'family' ? 'Great for families right now' : 'Fits your time right now';
      } else if (near > .7) {
        rA = 'قريب منك (${fmtDist(d, true)})';
        rE = 'Close to you (${fmtDist(d, false)})';
      } else {
        rA = 'الأعلى تقييماً من الزوار';
        rE = 'Top rated by visitors';
      }
      out.add(Rec(p, score, 0, rA, rE));
    }
    out.sort((a, b) => b.score.compareTo(a.score));
    if (out.isEmpty) return out;
    final mx = out.first.score, mn = out.last.score;
    return out.take(n).map((r) {
      final m = mx == mn ? 95 : (72 + 26 * (r.score - mn) / (mx - mn)).round();
      return Rec(r.place, r.score, m, r.reasonAr, r.reasonEn);
    }).toList();
  }

  /// أماكن مشابهة (تشابه جاكارد بين السمات)
  static List<Place> similar(Place p, {int n = 4}) {
    final a = p.tags.toSet();
    final list = places.where((q) => q.id != p.id && q.cat != Cat.service).map((q) {
      final b = q.tags.toSet();
      final j = a.intersection(b).length / a.union(b).length;
      return MapEntry(q, j + (q.cat == p.cat ? .15 : 0) + q.rating / 50);
    }).toList()
      ..sort((x, y) => y.value.compareTo(x.value));
    return list.take(n).map((e) => e.key).toList();
  }

  static List<EventItem> eventsFor(AppState s, {int n = 5}) {
    final u = s.interests.isEmpty ? {for (final i in interestsList) i.key: .5} : s.interests;
    final l = [...events]..sort((a, b) {
        final sa = cosine(u, a.tags) - a.dayOffset * .04;
        final sb = cosine(u, b.tags) - b.dayOffset * .04;
        return sb.compareTo(sa);
      });
    return l.take(n).toList();
  }
}

/// ===================== المساعد الذكي (فهم اللغة الطبيعية) =====================
class AssistantReply {
  final String text;
  final List<Place> places;
  final List<EventItem> events;
  AssistantReply(this.text, {this.places = const [], this.events = const []});
}

class Assistant {
  static String norm(String s) {
    s = s.toLowerCase();
    s = s.replaceAll(RegExp('[ً-ْـ]'), '');
    s = s.replaceAll(RegExp('[أإآ]'), 'ا').replaceAll('ة', 'ه').replaceAll('ى', 'ي').replaceAll('ؤ', 'و').replaceAll('ئ', 'ي');
    return s;
  }

  static bool _any(String q, List<String> words) => words.any((w) => q.contains(norm(w)));

  static AssistantReply reply(AppState s, String input) {
    final q = norm(input);
    final ar = s.ar;
    final gate = gateById(s.gateId);
    const dist = Distance();
    List<Place> nearestOf(bool Function(Place) f, [int n = 3]) {
      final l = places.where(f).toList()
        ..sort((a, b) => dist.as(LengthUnit.Meter, gate.pos, a.pos).compareTo(dist.as(LengthUnit.Meter, gate.pos, b.pos)));
      return l.take(n).toList();
    }

    // 1) البحث عن مكان بالاسم → توجيه
    Place? named;
    for (final p in places) {
      final words = norm(p.nameAr).split(' ').where((w) => w.length > 3 && !['مطعم', 'مقهي', 'فندق', 'الواجهه', 'جده'].contains(w));
      final en = p.nameEn.toLowerCase().split(' ').where((w) => w.length > 3 && !['jeddah', 'waterfront', 'restaurant', 'hotel', 'cafe', 'café'].contains(w));
      if (words.any((w) => q.contains(w)) || en.any((w) => RegExp(r'\b' + RegExp.escape(w) + r'\b').hasMatch(q))) {
        named = p;
        break;
      }
    }
    final wantsRoute = _any(q, ['كيف اروح', 'كيف أصل', 'وين', 'اين', 'طريق', 'وصلني', 'ودني', 'خذني', 'how', 'where', 'route', 'go to', 'take me', 'directions']);
    if (named != null) {
      final d = dist.as(LengthUnit.Meter, gate.pos, named.pos);
      final mins = max(1, (d / 75).round());
      return AssistantReply(
        ar
            ? '${wantsRoute ? 'أبشر! ' : ''}${named.nameAr} يبعد عنك ${fmtDist(d, true)} تقريباً (حوالي $mins دقيقة مشياً من ${gate.ar}). ${named.hoursAr}. اضغط "خذني إلى هناك" وسأرشدك خطوة بخطوة.'
            : '${named.nameEn} is about ${fmtDist(d, false)} away (~$mins min walk from ${gate.en}). ${named.hoursEn}. Tap "Take me there" for step-by-step guidance.',
        places: [named],
      );
    }
    if (_any(q, ['السلام', 'مرحبا', 'هلا', 'اهلا', 'صباح', 'مساء', 'hello', 'hi ', 'hey'])) {
      return AssistantReply(ar
          ? 'وعليكم السلام وأهلاً بك في واجهة جدة البحرية! 🌊 أنا مساعد مَسار الذكي. اسألني عن مطعم، فعالية، طريق، دورات مياه، أو قل "اقترح لي".'
          : 'Hello and welcome to Jeddah Waterfront! 🌊 I’m MASAR’s smart assistant. Ask me about food, events, directions, restrooms, or say "suggest something".');
    }
    if (_any(q, ['دوره مياه', 'دورات', 'حمام', 'toilet', 'restroom', 'wc', 'bathroom'])) {
      return AssistantReply(ar ? 'أقرب دورات مياه لك:' : 'Nearest restrooms:', places: nearestOf((p) => p.id == 's_wc' || p.id == 's_info', 2));
    }
    if (_any(q, ['موقف', 'مواقف', 'باركنق', 'سياره', 'parking', 'car'])) {
      return AssistantReply(ar ? 'هذه أقرب مواقف للسيارات:' : 'Nearest parking:', places: nearestOf((p) => p.id.startsWith('s_parking'), 2));
    }
    if (_any(q, ['اسعاف', 'طوارئ', 'مصاب', 'دكتور', 'first aid', 'emergency', 'doctor'])) {
      return AssistantReply(ar ? 'نقطة الإسعافات الأولية تعمل 24 ساعة. في الحالات الطارئة اتصل بـ 997.' : 'First aid is open 24/7. For emergencies call 997.',
          places: [places.firstWhere((p) => p.id == 's_aid')]);
    }
    if (_any(q, ['صلاه', 'مسجد', 'مصلي', 'prayer', 'mosque'])) {
      return AssistantReply(ar ? 'أقرب المساجد إليك:' : 'Nearest mosques:', places: nearestOf((p) => p.id == 's_mosque' || p.id == 'p_island_mosque', 2));
    }
    if (_any(q, ['فعاليه', 'فعاليات', 'حفل', 'اليوم', 'الليله', 'event', 'tonight', 'today', 'show', 'concert'])) {
      final ev = Recommender.eventsFor(s, n: 3);
      return AssistantReply(ar ? 'اخترت لك هذه الفعاليات حسب اهتماماتك:' : 'Events picked for your interests:', events: ev);
    }
    if (_any(q, ['جوعان', 'اكل', 'مطعم', 'عشاء', 'غداء', 'سمك', 'food', 'eat', 'hungry', 'restaurant', 'dinner', 'lunch'])) {
      final r = Recommender.recommend(s, n: 3, only: Cat.food).map((e) => e.place).toList();
      return AssistantReply(ar ? 'هذه أفضل المطاعم المناسبة لك الآن، ويمكنك حجز طاولة مباشرة:' : 'Best restaurants for you now — you can book a table directly:', places: r);
    }
    if (_any(q, ['قهوه', 'كوفي', 'مقهي', 'coffee', 'cafe'])) {
      final r = Recommender.recommend(s, n: 3, only: Cat.cafe).map((e) => e.place).toList();
      return AssistantReply(ar ? 'مقاهٍ أنصحك بها:' : 'Cafés I recommend:', places: r);
    }
    if (_any(q, ['فندق', 'سكن', 'غرفه', 'hotel', 'stay', 'room'])) {
      return AssistantReply(ar ? 'فنادق قريبة من الواجهة:' : 'Hotels near the waterfront:', places: places.where((p) => p.cat == Cat.hotel).toList());
    }
    if (_any(q, ['اطفال', 'عائله', 'kids', 'family', 'children'])) {
      return AssistantReply(ar ? 'أنشطة عائلية ممتعة:' : 'Fun family activities:',
          places: places.where((p) => p.tags.contains('family') && p.cat != Cat.food).take(3).toList());
    }
    if (_any(q, ['رياضه', 'جري', 'دراجه', 'ملعب', 'sport', 'run', 'bike', 'gym'])) {
      return AssistantReply(ar ? 'خيارات رياضية في الواجهة:' : 'Sports options:', places: places.where((p) => p.cat == Cat.sports).toList());
    }
    if (_any(q, ['بحر', 'قارب', 'غوص', 'كاياك', 'sea', 'boat', 'dive', 'kayak'])) {
      return AssistantReply(ar ? 'أنشطة بحرية رائعة:' : 'Great sea activities:', places: places.where((p) => p.cat == Cat.sea).toList());
    }
    if (_any(q, ['اقترح', 'انصح', 'وش اسوي', 'ملل', 'suggest', 'recommend', 'what to do', 'bored'])) {
      final r = Recommender.recommend(s, n: 3);
      return AssistantReply(ar ? 'بناءً على اهتماماتك ووقتك الحالي، أقترح:' : 'Based on your interests and the time now, I suggest:', places: r.map((e) => e.place).toList());
    }
    if (_any(q, ['شكرا', 'يعطيك', 'thanks', 'thank'])) {
      return AssistantReply(ar ? 'العفو! استمتع بوقتك في الواجهة البحرية 🌅' : 'You’re welcome! Enjoy the waterfront 🌅');
    }
    final r = Recommender.recommend(s, n: 2);
    return AssistantReply(
        ar
            ? 'لم أفهم طلبك تماماً 🤔 جرّب: "أقرب مطعم"، "فعاليات اليوم"، "كيف أروح للحلبة"، "دورات المياه". وإليك اقتراحين قد يعجبانك:'
            : 'I didn’t fully get that 🤔 Try: "nearest restaurant", "events today", "how to get to the circuit", "restrooms". Here are two ideas:',
        places: r.map((e) => e.place).toList());
  }
}
