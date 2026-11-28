import 'package:flutter/material.dart';
import '../ai.dart';
import '../data.dart';
import '../models.dart';
import '../route.dart';
import '../state.dart';
import '../widgets.dart';
import 'events_screen.dart';
import 'explore_screen.dart';
import 'place_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final now = DateTime.now();
    final recs = Recommender.recommend(s, n: 8);
    final evs = Recommender.eventsFor(s, n: 4);
    final h = now.hour;
    final greet = h < 12 ? s.tx('صباح الخير', 'Good morning') : s.tx('مساء الخير', 'Good evening');
    final gate = gateById(s.gateId);

    String ctxTitle, ctxBody;
    IconData ctxIcon;
    if (h >= 15 && h < 19) {
      ctxIcon = Icons.wb_twilight_rounded;
      ctxTitle = s.tx('الغروب يقترب 🌅', 'Sunset is near 🌅');
      ctxBody = s.tx('أفضل وقت لجولة قارب الغروب أو التصوير عند البساط الطائر.', 'Best time for a sunset cruise or photos at the Flying Carpet.');
    } else if (h >= 19 || h < 4) {
      ctxIcon = Icons.nightlight_round;
      ctxTitle = s.tx('أمسية على البحر ✨', 'An evening by the sea ✨');
      ctxBody = s.tx('عروض ليلية ومطاعم مفتوحة الآن بالقرب منك.', 'Night shows and restaurants are open near you.');
    } else {
      ctxIcon = Icons.wb_sunny_rounded;
      ctxTitle = s.tx('جو مثالي للنشاط ☀️', 'Perfect weather to be active ☀️');
      ctxBody = s.tx('جرّب مسار الجري أو تجديف الكاياك قبل ارتفاع الحرارة.', 'Try the running track or kayaking before it gets hot.');
    }

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Container(
          padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [MC.navy, MC.deep, Color(0xFF14A8A0)]),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: Image.asset('assets/img/mark.png', width: 34),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$greet${s.name.isNotEmpty ? '، ${s.name}' : ''} 👋', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                  Text(s.tx('واجهة جدة البحرية', 'Jeddah Waterfront'), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ]),
              ),
              _GatePicker(),
            ]),
            const SizedBox(height: 18),
            InkWell(
              key: const Key('home_search'),
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExploreScreen())),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  const Icon(Icons.search_rounded, color: MC.muted),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.tx('ابحث عن معلم، مطعم، فعالية...', 'Search landmarks, food, events...'), style: const TextStyle(color: MC.muted))),
                  const Icon(Icons.tune_rounded, color: MC.teal),
                ]),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: .14), borderRadius: BorderRadius.circular(18)),
              child: Row(children: [
                Icon(ctxIcon, color: const Color(0xFFFFD27A), size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(ctxTitle, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(ctxBody, style: const TextStyle(color: Colors.white70, fontSize: 13, height: 1.4)),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
      SliverToBoxAdapter(
        child: SectionTitle(s.tx('مقترح لك بالذكاء الاصطناعي', 'AI picks for you'), icon: Icons.auto_awesome_rounded,
            action: s.tx('المزيد', 'More'), onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExploreScreen(aiSort: true)))),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 262,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            scrollDirection: Axis.horizontal,
            itemCount: recs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (c, i) => _RecCard(recs[i], gate),
          ),
        ),
      ),
      SliverToBoxAdapter(child: SectionTitle(s.tx('استكشف حسب الفئة', 'Explore by category'))),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 98,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            scrollDirection: Axis.horizontal,
            children: Cat.values.map((c) {
              final info = catInfo[c]!;
              return InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ExploreScreen(initialCat: c))),
                child: SizedBox(
                  width: 82,
                  child: Column(children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(color: info.color.withValues(alpha: .13), borderRadius: BorderRadius.circular(18)),
                      child: Icon(info.icon, color: info.color, size: 28),
                    ),
                    const SizedBox(height: 6),
                    Text(s.ar ? info.ar : info.en, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ]),
                ),
              );
            }).toList(),
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: SectionTitle(s.tx('فعاليات تناسبك', 'Events for you'), icon: Icons.celebration_rounded, action: s.tx('الكل', 'All'), onAction: () => s.setTab(2)),
      ),
      SliverList.separated(
        itemCount: evs.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (c, i) => Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: EventTile(evs[i])),
      ),
      SliverToBoxAdapter(child: SectionTitle(s.tx('خدمات قريبة منك', 'Nearby services'), icon: Icons.room_service_rounded)),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Row(children: [
            for (final id in ['s_wc', 's_parking1', 's_mosque', 's_aid'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _ServiceButton(placeById(id)),
                ),
              ),
          ]),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 100)),
    ]);
  }
}

class _GatePicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return PopupMenuButton<String>(
      tooltip: s.tx('موقعي', 'My location'),
      onSelected: s.setGate,
      itemBuilder: (_) => gates.map((g) => PopupMenuItem(value: g.id, child: Text(g.name(s.ar)))).toList(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .16), borderRadius: BorderRadius.circular(30)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.my_location_rounded, color: Colors.white, size: 16),
          const SizedBox(width: 4),
          Text(gateById(s.gateId).name(s.ar).split(' (').first, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
      ),
    );
  }
}

class _RecCard extends StatelessWidget {
  final Rec r;
  final Gate gate;
  const _RecCard(this.r, this.gate);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = r.place;
    return SizedBox(
      width: 210,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openPlace(context, p),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Stack(children: [
              PlaceCover(place: p, height: 118, radius: 0),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                  child: Text('${r.match}% ${s.tx('تطابق', 'match')}', style: const TextStyle(color: MC.deep, fontWeight: FontWeight.w800, fontSize: 12)),
                ),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name(s.ar), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 4),
                Row(children: [
                  RatingChip(p.rating),
                  const Spacer(),
                  Text(fmtDist(distanceFrom(gate, p), s.ar), style: const TextStyle(color: MC.muted, fontSize: 12)),
                ]),
                const SizedBox(height: 8),
                Pill(r.reason(s.ar), icon: Icons.auto_awesome_rounded, color: MC.coral),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ServiceButton extends StatelessWidget {
  final Place p;
  const _ServiceButton(this.p);
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final icons = {'s_wc': Icons.wc_rounded, 's_parking1': Icons.local_parking_rounded, 's_mosque': Icons.mosque_rounded, 's_aid': Icons.medical_services_rounded};
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => s.navigateTo(p),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(children: [
            Icon(icons[p.id], color: MC.deep),
            const SizedBox(height: 4),
            Text(p.name(s.ar).split(' ').take(2).join(' '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}
