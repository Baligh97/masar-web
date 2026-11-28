import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import 'shell.dart';

class OnboardingScreen extends StatefulWidget {
  final int initialPage;
  const OnboardingScreen({super.key, this.initialPage = 0});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final _pc = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;
  final Set<String> _ints = {'sea', 'food', 'photo'};
  String _comp = 'family';

  void _next() {
    if (_page < 2) {
      _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    } else {
      AppScope.read(context).completeOnboarding(_ints, _comp);
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const Shell()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Row(children: [
              Image.asset('assets/img/mark.png', width: 38),
              const SizedBox(width: 8),
              Text(s.tx('مَسار', 'MASAR'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: MC.navy)),
              const Spacer(),
              SegmentedButton<String>(
                segments: const [ButtonSegment(value: 'ar', label: Text('عربي')), ButtonSegment(value: 'en', label: Text('EN'))],
                selected: {s.lang},
                showSelectedIcon: false,
                onSelectionChanged: (v) => s.setLang(v.first),
              ),
            ]),
          ),
          Expanded(
            child: PageView(
              controller: _pc,
              onPageChanged: (i) => setState(() => _page = i),
              children: [_welcome(s), _interests(s), _companions(s)],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(children: [
              Row(
                children: List.generate(
                  3,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: _page == i ? 26 : 8,
                    height: 8,
                    decoration: BoxDecoration(color: _page == i ? MC.teal : Colors.black12, borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                key: const Key('onb_next'),
                onPressed: _page == 1 && _ints.length < 2 ? null : _next,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Text(_page == 2 ? s.tx('ابدأ رحلتك', 'Start exploring') : s.tx('التالي', 'Next')),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _welcome(AppState s) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(
          height: 230,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [MC.navy, MC.deep, MC.teal]),
          ),
          child: Stack(children: [
            const Positioned(right: 30, top: 26, child: CircleAvatar(radius: 34, backgroundColor: MC.coral)),
            const Positioned(left: 26, bottom: 30, child: Icon(Icons.sailing_rounded, size: 70, color: Colors.white70)),
            Center(child: Image.asset('assets/img/mark.png', width: 120)),
          ]),
        ),
        const SizedBox(height: 30),
        Text(s.tx('أهلاً بك في واجهة جدة البحرية', 'Welcome to Jeddah Waterfront'),
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: MC.navy)),
        const SizedBox(height: 12),
        Text(
          s.tx('مَسار يرشدك خطوة بخطوة إلى المعالم والمطاعم والفعاليات، ويقترح عليك بالذكاء الاصطناعي ما يناسب ذوقك، ويتيح لك الحجز في ثوانٍ.',
              'MASAR guides you step by step to landmarks, restaurants and events, recommends what suits you using AI, and lets you book in seconds.'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: MC.muted, height: 1.6),
        ),
      ]),
    );
  }

  Widget _interests(AppState s) {
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text(s.tx('ما الذي يستهويك؟', 'What do you enjoy?'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: MC.navy)),
      const SizedBox(height: 8),
      Text(s.tx('اختر اهتمامين على الأقل ليتعلّم محرك التوصيات الذكي ذوقك.', 'Pick at least two so our AI engine learns your taste.'),
          style: const TextStyle(color: MC.muted, fontSize: 15)),
      const SizedBox(height: 20),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: interestsList.map((i) {
          final sel = _ints.contains(i.key);
          return FilterChip(
            key: Key('int_${i.key}'),
            avatar: Icon(i.icon, size: 18, color: sel ? MC.deep : MC.muted),
            label: Text(s.ar ? i.ar : i.en),
            selected: sel,
            showCheckmark: false,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            side: BorderSide(color: sel ? MC.teal : Colors.black12),
            onSelected: (v) => setState(() => v ? _ints.add(i.key) : _ints.remove(i.key)),
          );
        }).toList(),
      ),
    ]);
  }

  Widget _companions(AppState s) {
    final opts = [
      ('family', Icons.family_restroom_rounded, 'مع العائلة', 'With family'),
      ('friends', Icons.groups_rounded, 'مع الأصدقاء', 'With friends'),
      ('couple', Icons.favorite_rounded, 'مع شريك الحياة', 'As a couple'),
      ('solo', Icons.person_rounded, 'بمفردي', 'Solo'),
    ];
    return ListView(padding: const EdgeInsets.all(24), children: [
      Text(s.tx('مع من تزور الواجهة؟', 'Who are you visiting with?'), style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800, color: MC.navy)),
      const SizedBox(height: 8),
      Text(s.tx('نستخدم ذلك لتخصيص الاقتراحات حسب السياق.', 'We use this to personalise suggestions by context.'), style: const TextStyle(color: MC.muted, fontSize: 15)),
      const SizedBox(height: 20),
      ...opts.map((o) {
        final sel = _comp == o.$1;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _comp = o.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: sel ? MC.teal.withValues(alpha: .12) : MC.bg,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: sel ? MC.teal : Colors.transparent, width: 1.6),
              ),
              child: Row(children: [
                Icon(o.$2, color: sel ? MC.deep : MC.muted, size: 28),
                const SizedBox(width: 14),
                Text(s.ar ? o.$3 : o.$4, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                const Spacer(),
                if (sel) const Icon(Icons.check_circle_rounded, color: MC.teal),
              ]),
            ),
          ),
        );
      }),
    ]);
  }
}
