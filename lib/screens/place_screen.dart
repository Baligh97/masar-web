import 'package:flutter/material.dart';
import '../ai.dart';
import '../data.dart';
import '../models.dart';
import '../route.dart';
import '../state.dart';
import '../widgets.dart';
import 'booking_screen.dart';

void openPlace(BuildContext context, Place p) {
  AppScope.read(context).registerView(p);
  Navigator.push(context, MaterialPageRoute(builder: (_) => PlaceScreen(place: p)));
}

class PlaceScreen extends StatelessWidget {
  final Place place;
  const PlaceScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = place;
    final fav = s.favorites.contains(p.id);
    final gate = gateById(s.gateId);
    final d = distanceFrom(gate, p);
    final sim = Recommender.similar(p);
    final evs = events.where((e) => e.placeId == p.id).toList();
    String bookLabel = '';
    if (p.book == BookKind.ticket) bookLabel = s.tx('احجز تذكرة', 'Book ticket');
    if (p.book == BookKind.table) bookLabel = s.tx('احجز طاولة', 'Book a table');
    if (p.book == BookKind.room) bookLabel = s.tx('احجز غرفة', 'Book a room');

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 250,
          pinned: true,
          backgroundColor: p.info.color,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
              key: const Key('fav_btn'),
              icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: fav ? MC.coral : Colors.white),
              onPressed: () {
                s.toggleFav(p);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(fav ? s.tx('أُزيل من المفضلة', 'Removed from favourites') : s.tx('أُضيف للمفضلة – سيتعلم مَسار ذوقك 🤖', 'Saved – MASAR is learning your taste 🤖')),
                  duration: const Duration(seconds: 2),
                ));
              },
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(background: PlaceCover(place: p, height: 250, radius: 0, big: true)),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Wrap(spacing: 8, runSpacing: 6, children: [
                Pill(s.ar ? p.info.ar : p.info.en, color: p.info.color, icon: p.info.icon),
                if (p.offerAr != null) Pill(s.ar ? p.offerAr! : p.offerEn!, color: MC.coral, icon: Icons.local_offer_rounded),
              ]),
              const SizedBox(height: 12),
              Text(p.name(s.ar), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: MC.navy)),
              const SizedBox(height: 8),
              Wrap(spacing: 14, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                RatingChip(p.rating, reviews: p.reviews),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.directions_walk_rounded, size: 18, color: MC.muted),
                  Text(' ${fmtDist(d, s.ar)} • ${(d / 75).ceil()} ${s.tx('د', 'min')}', style: const TextStyle(color: MC.muted)),
                ]),
              ]),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(children: [
                  _info(Icons.schedule_rounded, s.tx('أوقات العمل', 'Hours'), p.hours(s.ar)),
                  const Divider(height: 20),
                  _info(Icons.payments_rounded, s.tx('السعر', 'Price'), priceLabel(p, s.ar)),
                  const Divider(height: 20),
                  _info(Icons.my_location_rounded, s.tx('من موقعك', 'From you'), gate.name(s.ar)),
                ]),
              ),
              const SizedBox(height: 18),
              Text(s.tx('عن المكان', 'About'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(p.desc(s.ar), style: const TextStyle(fontSize: 15, height: 1.7, color: MC.ink)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: p.tags.where((t) => interestByKey(t) != null).map((t) {
                  final it = interestByKey(t)!;
                  return Pill(s.ar ? it.ar : it.en, icon: it.icon, color: MC.deep);
                }).toList(),
              ),
              if (evs.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(s.tx('فعاليات قادمة هنا', 'Upcoming events here'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                ...evs.map((e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_available_rounded, color: MC.coral),
                      title: Text(e.title(s.ar), style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text('${fmtDate(e.date, s.ar)} • ${e.time}'),
                    )),
              ],
              const SizedBox(height: 16),
              Row(children: [
                const Icon(Icons.auto_awesome_rounded, color: MC.coral, size: 20),
                const SizedBox(width: 6),
                Text(s.tx('قد يعجبك أيضاً', 'You may also like'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: sim.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (c, i) => SizedBox(
                    width: 150,
                    child: InkWell(
                      onTap: () => openPlace(context, sim[i]),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        PlaceCover(place: sim[i], height: 100, radius: 14),
                        const SizedBox(height: 6),
                        Text(sim[i].name(s.ar), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 90),
            ]),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 12)]),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('btn_navigate'),
                icon: const Icon(Icons.directions_walk_rounded),
                label: Text(s.tx('خذني إلى هناك', 'Take me there')),
                onPressed: () {
                  s.navigateTo(p);
                  Navigator.of(context).popUntil((r) => r.isFirst);
                },
              ),
            ),
            if (p.book != BookKind.none) ...[
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  key: const Key('btn_book'),
                  icon: const Icon(Icons.confirmation_number_rounded),
                  label: Text(bookLabel),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen.place(p))),
                ),
              ),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _info(IconData i, String k, String v) => Row(children: [
        Icon(i, color: MC.teal, size: 20),
        const SizedBox(width: 10),
        Text(k, style: const TextStyle(color: MC.muted)),
        const Spacer(),
        Flexible(child: Text(v, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700))),
      ]);
}
