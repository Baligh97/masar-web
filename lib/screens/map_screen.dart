import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import '../data.dart';
import '../models.dart';
import '../route.dart';
import '../state.dart';
import '../widgets.dart';
import 'place_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  static double? demoProgress; // للعرض التوضيحي فقط
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  Cat? _filter;
  Place? _sel;
  RouteResult? _route;
  bool _navigating = false;
  double _progress = 0;
  Timer? _timer;
  bool _ready = false;
  Place? _lastTarget;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = AppScope.of(context);
    if (s.navTarget != null && s.navTarget != _lastTarget) {
      _lastTarget = s.navTarget;
      WidgetsBinding.instance.addPostFrameCallback((_) => _planTo(s.navTarget!));
    }
  }

  void _planTo(Place p) {
    final s = AppScope.read(context);
    _timer?.cancel();
    setState(() {
      _sel = p;
      _route = buildRoute(gateById(s.gateId), p);
      _navigating = false;
      _progress = 0;
    });
    if (_ready) _fit();
    final dp = MapScreen.demoProgress;
    if (dp != null) {
      MapScreen.demoProgress = null;
      setState(() {
        _navigating = true;
        _progress = dp;
      });
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _map.move(pointAt(_route!.points, dp), 16.5);
      });
    }
  }

  void _fit() {
    final r = _route;
    if (r == null) return;
    _map.fitCamera(CameraFit.bounds(bounds: LatLngBounds.fromPoints(r.points), padding: const EdgeInsets.fromLTRB(50, 160, 50, 330)));
  }

  void _startNav() {
    setState(() {
      _navigating = true;
      _progress = 0;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      if (!mounted) return t.cancel();
      setState(() => _progress = (_progress + 0.006).clamp(0.0, 1.0));
      final pos = pointAt(_route!.points, _progress);
      _map.move(pos, 17);
      if (_progress >= 1) {
        t.cancel();
        _arrived();
      }
    });
  }

  void _arrived() {
    final s = AppScope.read(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.flag_circle_rounded, color: MC.teal, size: 56),
        title: Text(s.tx('وصلت بالسلامة! 🎉', 'You have arrived! 🎉')),
        content: Text(s.tx('أهلاً بك في ${_sel!.nameAr}. نتمنى لك وقتاً ممتعاً.', 'Welcome to ${_sel!.nameEn}. Enjoy your time!'), textAlign: TextAlign.center),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(context);
                _clear();
              },
              child: Text(s.tx('تم', 'Done'))),
          FilledButton(
              onPressed: () {
                Navigator.pop(context);
                openPlace(context, _sel!);
              },
              child: Text(s.tx('تفاصيل المكان', 'Place details'))),
        ],
      ),
    );
  }

  void _clear() {
    _timer?.cancel();
    AppScope.read(context).clearNav();
    setState(() {
      _route = null;
      _sel = null;
      _navigating = false;
      _progress = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final gate = gateById(s.gateId);
    final shown = places.where((p) => _filter == null || p.cat == _filter).toList();
    final me = _navigating && _route != null ? pointAt(_route!.points, _progress) : gate.pos;

    return Scaffold(
      body: Stack(children: [
        FlutterMap(
          mapController: _map,
          options: MapOptions(
            initialCenter: center,
            initialZoom: 14.6,
            minZoom: 12,
            maxZoom: 19,
            onMapReady: () {
              _ready = true;
              if (_route != null) _fit();
            },
            onTap: (_, _) {
              if (!_navigating && _route == null) setState(() => _sel = null);
            },
          ),
          children: [
            if (!s.offlineMap)
              TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'sa.masar.masar',
              maxZoom: 19,
            ),
            PolylineLayer(polylines: [
              Polyline(points: promenade, color: MC.teal.withValues(alpha: .35), strokeWidth: 7),
              if (_route != null) Polyline(points: _route!.points, color: MC.deep, strokeWidth: 6, borderColor: Colors.white, borderStrokeWidth: 2),
            ]),
            MarkerLayer(markers: [
              ...gates.map((g) => Marker(
                    point: g.pos,
                    width: 34,
                    height: 34,
                    child: Container(
                      decoration: BoxDecoration(color: MC.navy, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                      child: const Icon(Icons.door_front_door_rounded, color: Colors.white, size: 18),
                    ),
                  )),
              ...shown.map((p) {
                final sel = _sel?.id == p.id;
                return Marker(
                  point: p.pos,
                  width: sel ? 52 : 40,
                  height: sel ? 52 : 40,
                  child: GestureDetector(
                    onTap: () => setState(() => _sel = p),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      decoration: BoxDecoration(
                        color: p.info.color,
                        shape: BoxShape.circle,
                        border: Border.all(color: sel ? MC.coral : Colors.white, width: sel ? 4 : 2.5),
                        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))],
                      ),
                      child: Icon(p.info.icon, color: Colors.white, size: sel ? 26 : 20),
                    ),
                  ),
                );
              }),
              Marker(
                point: me,
                width: 46,
                height: 46,
                child: Container(
                  decoration: BoxDecoration(color: const Color(0xFF2979FF).withValues(alpha: .22), shape: BoxShape.circle),
                  child: Center(
                    child: Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(color: const Color(0xFF2979FF), shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                    ),
                  ),
                ),
              ),
            ]),
            const RichAttributionWidget(attributions: [TextSourceAttribution('OpenStreetMap contributors')]),
          ],
        ),
        // شريط علوي
        SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10)]),
                child: Row(children: [
                  const Icon(Icons.my_location_rounded, color: Color(0xFF2979FF)),
                  const SizedBox(width: 8),
                  Text(s.tx('أنت عند: ', 'You are at: '), style: const TextStyle(color: MC.muted)),
                  Expanded(
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: s.gateId,
                        items: gates.map((g) => DropdownMenuItem(value: g.id, child: Text(g.name(s.ar), style: const TextStyle(fontWeight: FontWeight.w700)))).toList(),
                        onChanged: _navigating
                            ? null
                            : (v) {
                                s.setGate(v!);
                                if (_sel != null && _route != null) _planTo(_sel!);
                              },
                      ),
                    ),
                  ),
                ]),
              ),
            ),
            if (!_navigating)
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _chip(s.tx('الكل', 'All'), null, Icons.apps_rounded),
                    ...Cat.values.map((c) => _chip(s.ar ? catInfo[c]!.ar : catInfo[c]!.en, c, catInfo[c]!.icon)),
                  ],
                ),
              ),
          ]),
        ),
        if (_sel != null) Positioned(left: 12, right: 12, bottom: 12, child: _bottomCard(s)),
      ]),
    );
  }

  Widget _chip(String label, Cat? c, IconData icon) {
    final sel = _filter == c;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        avatar: Icon(icon, size: 16, color: sel ? Colors.white : (c == null ? MC.deep : catInfo[c]!.color)),
        label: Text(label),
        selected: sel,
        showCheckmark: false,
        selectedColor: MC.deep,
        labelStyle: TextStyle(color: sel ? Colors.white : MC.ink, fontWeight: FontWeight.w700, fontFamily: 'Tajawal'),
        elevation: 2,
        onSelected: (_) => setState(() => _filter = c),
      ),
    );
  }

  Widget _bottomCard(AppState s) {
    final p = _sel!;
    final r = _route;
    if (r != null && _navigating) {
      final remain = r.meters * (1 - _progress);
      final idx = (_progress < .08) ? 0 : (_progress < .9 ? 1 : 2);
      final step = r.steps[idx.clamp(0, r.steps.length - 1)];
      return Card(
        elevation: 8,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: MC.deep, borderRadius: BorderRadius.circular(14)),
                child: Icon(idx == 0 ? Icons.navigation_rounded : (idx == 1 ? Icons.straight_rounded : Icons.turn_right_rounded), color: Colors.white, size: 30),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(s.ar ? step.ar : step.en, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, height: 1.4))),
            ]),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: _progress, minHeight: 8, borderRadius: BorderRadius.circular(8), color: MC.teal, backgroundColor: MC.teal.withValues(alpha: .15)),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: Text('${s.tx('المتبقي', 'Remaining')}: ${fmtDist(remain, s.ar)} • ${(remain / 75).ceil()} ${s.tx('د', 'min')}', style: const TextStyle(fontWeight: FontWeight.w700))),
              TextButton.icon(onPressed: _clear, icon: const Icon(Icons.close_rounded), label: Text(s.tx('إنهاء', 'End'))),
            ]),
          ]),
        ),
      );
    }
    return Card(
      elevation: 8,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            SizedBox(width: 64, child: PlaceCover(place: p, height: 64, radius: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(p.name(s.ar), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 4),
                Row(children: [RatingChip(p.rating), const SizedBox(width: 10), Text(priceLabel(p, s.ar), style: const TextStyle(color: MC.muted))]),
              ]),
            ),
            IconButton(onPressed: () => openPlace(context, p), icon: const Icon(Icons.info_outline_rounded, color: MC.deep)),
          ]),
          if (r != null) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 6, children: [
              _stat(Icons.directions_walk_rounded, fmtDist(r.meters, s.ar)),
              _stat(Icons.timer_outlined, '${r.minutes} ${s.tx('دقيقة', 'min')}'),
              _stat(Icons.accessible_rounded, s.tx('مسار ميسّر', 'Accessible')),
            ]),
            const SizedBox(height: 10),
            ...r.steps.map((st) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Icon(st.iconCode == 3 ? Icons.flag_rounded : Icons.circle, size: st.iconCode == 3 ? 16 : 9, color: st.iconCode == 3 ? MC.coral : MC.teal),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s.ar ? st.ar : st.en, style: const TextStyle(fontSize: 13, height: 1.4))),
                  ]),
                )),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  key: const Key('btn_start_nav'),
                  onPressed: _startNav,
                  icon: const Icon(Icons.navigation_rounded),
                  label: Text(s.tx('ابدأ الملاحة', 'Start navigation')),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(onPressed: _clear, icon: const Icon(Icons.close_rounded)),
            ]),
          ] else ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const Key('btn_route'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              onPressed: () => _planTo(p),
              icon: const Icon(Icons.alt_route_rounded),
              label: Text(s.tx('اعرض المسار', 'Show route')),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _stat(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(color: MC.bg, borderRadius: BorderRadius.circular(12)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(i, size: 16, color: MC.deep), const SizedBox(width: 4), Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12))]),
      );
}
