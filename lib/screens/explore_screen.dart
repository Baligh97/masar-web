import 'package:flutter/material.dart';
import '../ai.dart';
import '../data.dart';
import '../models.dart';
import '../route.dart';
import '../state.dart';
import '../widgets.dart';
import 'place_screen.dart';

class ExploreScreen extends StatefulWidget {
  final Cat? initialCat;
  final bool aiSort;
  const ExploreScreen({super.key, this.initialCat, this.aiSort = false});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Cat? _cat = widget.initialCat;
  String _q = '';
  late String _sort = widget.aiSort ? 'ai' : 'ai';

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final gate = gateById(s.gateId);
    final recs = {for (final r in Recommender.recommend(s, n: 100)) r.place.id: r};
    final qn = Assistant.norm(_q);
    var list = places.where((p) {
      if (_cat != null && p.cat != _cat) return false;
      if (qn.isEmpty) return true;
      return Assistant.norm(p.nameAr).contains(qn) || p.nameEn.toLowerCase().contains(qn) || Assistant.norm(p.descAr).contains(qn);
    }).toList();
    if (_sort == 'ai') {
      list.sort((a, b) => (recs[b.id]?.score ?? 0).compareTo(recs[a.id]?.score ?? 0));
    } else if (_sort == 'rating') {
      list.sort((a, b) => b.rating.compareTo(a.rating));
    } else {
      list.sort((a, b) => distanceFrom(gate, a).compareTo(distanceFrom(gate, b)));
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.tx('استكشف الواجهة', 'Explore'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: TextField(
            key: const Key('search_field'),
            autofocus: widget.initialCat == null && !widget.aiSort,
            decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: s.tx('ابحث...', 'Search...')),
            onChanged: (v) => setState(() => _q = v),
          ),
        ),
        SizedBox(
          height: 42,
          child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(label: Text(s.tx('الكل', 'All')), selected: _cat == null, onSelected: (_) => setState(() => _cat = null)),
            ),
            ...Cat.values.map((c) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    avatar: Icon(catInfo[c]!.icon, size: 16, color: catInfo[c]!.color),
                    label: Text(s.ar ? catInfo[c]!.ar : catInfo[c]!.en),
                    selected: _cat == c,
                    onSelected: (_) => setState(() => _cat = c),
                  ),
                )),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('${list.length} ${s.tx('نتيجة', 'results')}', style: const TextStyle(color: MC.muted)),
            const SizedBox(height: 6),
            SegmentedButton<String>(
              showSelectedIcon: false,
              style: const ButtonStyle(visualDensity: VisualDensity.compact),
              segments: [
                ButtonSegment(value: 'ai', icon: const Icon(Icons.auto_awesome_rounded, size: 16), label: Text(s.tx('لك', 'For you'))),
                ButtonSegment(value: 'near', label: Text(s.tx('الأقرب', 'Nearest'))),
                ButtonSegment(value: 'rating', label: Text(s.tx('الأعلى', 'Top'))),
              ],
              selected: {_sort},
              onSelectionChanged: (v) => setState(() => _sort = v.first),
            ),
          ]),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (c, i) {
              final p = list[i];
              final r = recs[p.id];
              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => openPlace(context, p),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(children: [
                      SizedBox(width: 86, child: PlaceCover(place: p, height: 86, radius: 14)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(p.name(s.ar), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 4),
                          Row(children: [
                            RatingChip(p.rating),
                            const SizedBox(width: 8),
                            Flexible(child: Text('• ${fmtDist(distanceFrom(gate, p), s.ar)} • ${priceLabel(p, s.ar)}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MC.muted, fontSize: 12))),
                          ]),
                          const SizedBox(height: 6),
                          if (r != null && _sort == 'ai') Pill('${r.match}% • ${r.reason(s.ar)}', icon: Icons.auto_awesome_rounded, color: MC.coral),
                          if (r == null || _sort != 'ai') Pill(s.ar ? p.info.ar : p.info.en, color: p.info.color),
                        ]),
                      ),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}
