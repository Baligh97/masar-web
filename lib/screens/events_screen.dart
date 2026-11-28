import 'package:flutter/material.dart';
import '../ai.dart';
import '../data.dart';
import '../models.dart';
import '../state.dart';
import 'booking_screen.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});
  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  int _f = 99; // 0 اليوم، 1 غداً، 7 الأسبوع، 99 الكل
  bool _forMe = false;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    var list = events.where((e) {
      if (_f == 0) return e.dayOffset == 0;
      if (_f == 1) return e.dayOffset == 1;
      if (_f == 7) return e.dayOffset <= 7;
      return true;
    }).toList();
    if (_forMe) {
      final ranked = Recommender.eventsFor(s, n: 100).map((e) => e.id).toList();
      list.sort((a, b) => ranked.indexOf(a.id).compareTo(ranked.indexOf(b.id)));
    } else {
      list.sort((a, b) => a.dayOffset.compareTo(b.dayOffset));
    }
    return Scaffold(
      appBar: AppBar(title: Text(s.tx('الفعاليات والتجارب', 'Events & Experiences')), automaticallyImplyLeading: false),
      body: Column(children: [
        SizedBox(
          height: 44,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            for (final f in [(99, 'الكل', 'All'), (0, 'اليوم', 'Today'), (1, 'غداً', 'Tomorrow'), (7, 'هذا الأسبوع', 'This week')])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(label: Text(s.ar ? f.$2 : f.$3), selected: _f == f.$1, onSelected: (_) => setState(() => _f = f.$1)),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                avatar: const Icon(Icons.auto_awesome_rounded, size: 16, color: MC.coral),
                label: Text(s.tx('مرتبة لك', 'Ranked for you')),
                selected: _forMe,
                onSelected: (v) => setState(() => _forMe = v),
              ),
            ),
          ]),
        ),
        Expanded(
          child: list.isEmpty
              ? Center(child: Text(s.tx('لا توجد فعاليات في هذا اليوم', 'No events on this day')))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (c, i) => EventTile(list[i]),
                ),
        ),
      ]),
    );
  }
}

class EventTile extends StatelessWidget {
  final EventItem e;
  const EventTile(this.e, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = placeById(e.placeId);
    final info = catInfo[e.cat]!;
    final d = e.date;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen.event(e))),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(
              width: 74,
              decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [info.color, Color.lerp(info.color, MC.navy, .5)!])),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('${d.day}', style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                Text(monthName(d, s.ar), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 4),
                Icon(info.icon, color: Colors.white, size: 20),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.title(s.ar), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(e.desc(s.ar), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MC.muted, fontSize: 12.5, height: 1.4)),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.place_rounded, size: 14, color: MC.teal),
                    Expanded(child: Text(' ${p.name(s.ar)} • ${e.time}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: e.price == 0 ? const Color(0xFFE6F7EE) : MC.coral.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
                      child: Text(e.price == 0 ? s.tx('مجاني', 'Free') : fmtMoney(e.price, s.ar),
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: e.price == 0 ? const Color(0xFF2E9D57) : MC.coral)),
                    ),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
