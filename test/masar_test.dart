import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:masar/ai.dart';
import 'package:masar/data.dart';
import 'package:masar/main.dart';
import 'package:masar/models.dart';
import 'package:masar/route.dart';
import 'package:masar/state.dart';
import 'package:masar/screens/place_screen.dart';
import 'package:masar/screens/explore_screen.dart';
import 'package:masar/screens/assistant_screen.dart';

AppState makeState(Set<String> ints, {String comp = 'family'}) {
  final s = AppState();
  s.completeOnboarding(ints, comp);
  return s;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('محرك التوصيات', () {
    test('يقدّم توصيات مرتبة بلا خدمات ومع نسبة تطابق وتفسير', () {
      final s = makeState({'sea', 'photo'});
      final r = Recommender.recommend(s, n: 8, now: DateTime(2026, 11, 28, 17));
      expect(r.length, 8);
      expect(r.every((e) => e.place.cat != Cat.service), isTrue);
      for (var i = 1; i < r.length; i++) {
        expect(r[i - 1].score >= r[i].score, isTrue);
      }
      expect(r.first.match, inInclusiveRange(72, 98));
      expect(r.first.reasonAr.isNotEmpty, isTrue);
      expect(r.take(3).any((e) => e.place.tags.contains('sea')), isTrue);
    });

    test('يتعلّم من السلوك: تفضيل الأماكن الثقافية يرفع ترتيبها', () {
      final s = makeState({'sports'}, comp: 'solo');
      final museum = placeById('p_museum');
      int rankOf(AppState st) => Recommender.recommend(st, n: 100, now: DateTime(2026, 11, 28, 10)).indexWhere((e) => e.place.id == museum.id);
      final before = rankOf(s);
      s.toggleFav(museum);
      s.registerView(museum);
      s.addTicket(
          Ticket(id: 'T', title: 't', place: 'p', dateLabel: 'd', time: 't', kind: 'ticket', placeId: museum.id, adults: 1, children: 0, total: 1, created: DateTime.now()),
          museum.tags);
      final after = rankOf(s);
      expect(after < before, isTrue, reason: 'before=$before after=$after');
      expect(s.learnEvents, greaterThanOrEqualTo(3));
    });

    test('الأماكن المشابهة لا تتضمن المكان نفسه', () {
      final sim = Recommender.similar(placeById('p_marina'));
      expect(sim.length, 4);
      expect(sim.any((p) => p.id == 'p_marina'), isFalse);
    });
  });

  group('المساعد الذكي', () {
    test('يفهم طلب التوجيه بالعربية', () {
      final s = makeState({'sea', 'food'});
      final r = Assistant.reply(s, 'كيف أروح للحلبة؟');
      expect(r.places.single.id, 'p_circuit');
    });
    test('يفهم طلب دورات المياه والمطاعم والفعاليات', () {
      final s = makeState({'sea', 'food'});
      expect(Assistant.reply(s, 'وين دورات المياه').places.first.id, 's_wc');
      expect(Assistant.reply(s, 'أنا جوعان').places.every((p) => p.cat == Cat.food), isTrue);
      expect(Assistant.reply(s, 'فعاليات اليوم').events, isNotEmpty);
    });
    test('يدعم الإنجليزية', () {
      final s = makeState({'sea', 'food'})..setLang('en');
      expect(Assistant.reply(s, 'take me to the marina').places.first.id, 'p_marina');
      expect(Assistant.reply(s, 'where is parking?').places.first.id, startsWith('s_parking'));
    });
  });

  group('حساب المسارات', () {
    test('ينتج مساراً منطقياً بخطوات تنتهي بالوصول', () {
      final r = buildRoute(gates[0], placeById('p_circuit'));
      expect(r.meters, greaterThan(3000));
      expect(r.meters, lessThan(7000));
      expect(r.minutes, greaterThan(30));
      expect(r.steps.last.iconCode, 3);
      expect(r.points.first, gates[0].pos);
      expect(r.points.last, placeById('p_circuit').pos);
      expect(pointAt(r.points, 0), r.points.first);
      expect(pointAt(r.points, 1), r.points.last);
    });
    test('مسار قصير لمكان قريب', () {
      final r = buildRoute(gates[1], placeById('p_roshn'));
      expect(r.meters, lessThan(500));
    });
  });

  group('واجهة المستخدم', () {
    testWidgets('رحلة كاملة: التهيئة ← الرئيسية ← تفاصيل ← حجز ← تذكرة', (t) async {
      await t.binding.setSurfaceSize(const Size(430, 932));
      final s = AppState();
      await s.load();
      s.offlineMap = true;
      await t.pumpWidget(MasarApp(state: s));
      await t.pump(const Duration(milliseconds: 2600));
      await t.pumpAndSettle();
      expect(find.text('أهلاً بك في واجهة جدة البحرية'), findsOneWidget);

      await t.tap(find.byKey(const Key('onb_next')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('int_family')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('onb_next')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('onb_next')));
      await t.pumpAndSettle();
      expect(s.onboarded, isTrue);
      expect(find.text('مقترح لك بالذكاء الاصطناعي'), findsOneWidget);

      // الفعاليات ← الحجز
      await t.tap(find.text('الفعاليات').last);
      await t.pumpAndSettle();
      await t.tap(find.text('جولة قارب الغروب').first);
      await t.pumpAndSettle();
      expect(find.text('إتمام الحجز'), findsOneWidget);
      await t.tap(find.byKey(const Key('btn_confirm')));
      await t.pump(const Duration(milliseconds: 1500));
      await t.pumpAndSettle();
      expect(find.textContaining('تم الحجز بنجاح'), findsOneWidget);
      expect(s.tickets.length, 1);
      // 2 بالغ × 120 = 240 – خصم 15% = 204 + ضريبة 15% = 234.6
      expect(s.tickets.first.total, closeTo(234.6, .01));
    });

    testWidgets('المساعد الذكي يرد على الرسائل', (t) async {
      await t.binding.setSurfaceSize(const Size(430, 932));
      final s = makeState({'food', 'sea'});
      s.offlineMap = true;
      await t.pumpWidget(MasarApp(state: s));
      await t.pump(const Duration(milliseconds: 2600));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('fab_assistant')));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('chat_input')), 'وين مواقف السيارات');
      await t.tap(find.byKey(const Key('chat_send')));
      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();
      expect(find.text('مواقف السيارات P1'), findsOneWidget);
    });

    testWidgets('التوجيه من صفحة المكان إلى الخريطة وبدء الملاحة', (t) async {
      await t.binding.setSurfaceSize(const Size(430, 932));
      final s = makeState({'sports'});
      s.offlineMap = true;
      await t.pumpWidget(MasarApp(state: s));
      await t.pump(const Duration(milliseconds: 2600));
      await t.pumpAndSettle();
      s.navigateTo(placeById('p_circuit'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('btn_start_nav')), findsOneWidget);
      await t.tap(find.byKey(const Key('btn_start_nav')));
      await t.pump(const Duration(seconds: 20));
      await t.pumpAndSettle();
      expect(find.text('وصلت بالسلامة! 🎉'), findsOneWidget);
    });
  });

  for (final lang in ['ar', 'en']) {
    testWidgets('كل الشاشات بدون أخطاء تخطيط على شاشة صغيرة ($lang)', (t) async {
      await t.binding.setSurfaceSize(const Size(360, 740));
      final s = makeState({'food', 'sea', 'family'});
      s.offlineMap = true;
      s.setLang(lang);
      await t.pumpWidget(MasarApp(state: s));
      await t.pump(const Duration(milliseconds: 2600));
      await t.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        s.setTab(i);
        await t.pumpAndSettle();
      }
      s.setTab(0);
      await t.pumpAndSettle();
      final nav = t.state<NavigatorState>(find.byType(Navigator).first);
      for (final id in ['p_museum', 'f_hijazi', 'h_pearl', 's_wc', 'p_marina']) {
        nav.push(MaterialPageRoute(builder: (_) => PlaceScreen(place: placeById(id))));
        await t.pumpAndSettle();
        if (find.byKey(const Key('btn_book')).evaluate().isNotEmpty) {
          await t.tap(find.byKey(const Key('btn_book')));
          await t.pumpAndSettle();
          nav.pop();
          await t.pumpAndSettle();
        }
        nav.pop();
        await t.pumpAndSettle();
      }
      nav.push(MaterialPageRoute(builder: (_) => const ExploreScreen(aiSort: true)));
      await t.pumpAndSettle();
      nav.pop();
      nav.push(MaterialPageRoute(builder: (_) => const AssistantScreen()));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('chat_input')), lang == 'ar' ? 'اقترح لي' : 'suggest something');
      await t.tap(find.byKey(const Key('chat_send')));
      await t.pump(const Duration(milliseconds: 900));
      await t.pumpAndSettle();
      nav.pop();
      await t.pumpAndSettle();
      s.navigateTo(placeById('p_kayak'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('btn_start_nav')), findsOneWidget);
    });
  }
}
