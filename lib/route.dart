import 'dart:math';
import 'package:latlong2/latlong.dart';
import 'data.dart';
import 'models.dart';

class RouteStep {
  final String ar, en;
  final double meters;
  final int iconCode; // 0 start, 1 straight, 2 turn, 3 arrive
  RouteStep(this.ar, this.en, this.meters, this.iconCode);
}

class RouteResult {
  final List<LatLng> points;
  final double meters;
  final int minutes;
  final List<RouteStep> steps;
  RouteResult(this.points, this.meters, this.minutes, this.steps);
}

const _d = Distance();

int _nearestIdx(LatLng p) {
  var best = 0;
  var bd = double.infinity;
  for (var i = 0; i < promenade.length; i++) {
    final d = _d.as(LengthUnit.Meter, p, promenade[i]);
    if (d < bd) {
      bd = d;
      best = i;
    }
  }
  return best;
}

String _dirAr(double b) {
  const n = ['شمالاً', 'شمالاً شرقياً', 'شرقاً', 'جنوباً شرقياً', 'جنوباً', 'جنوباً غربياً', 'غرباً (نحو البحر)', 'شمالاً غربياً'];
  return n[(((b + 360) % 360 + 22.5) ~/ 45) % 8];
}

String _dirEn(double b) {
  const n = ['north', 'north-east', 'east', 'south-east', 'south', 'south-west', 'west (towards the sea)', 'north-west'];
  return n[(((b + 360) % 360 + 22.5) ~/ 45) % 8];
}

/// حساب مسار المشي عبر ممشى الكورنيش (Wayfinding)
RouteResult buildRoute(Gate from, Place to) {
  final a = _nearestIdx(from.pos), b = _nearestIdx(to.pos);
  final pts = <LatLng>[from.pos];
  if (a <= b) {
    for (var i = a; i <= b; i++) {
      pts.add(promenade[i]);
    }
  } else {
    for (var i = a; i >= b; i--) {
      pts.add(promenade[i]);
    }
  }
  pts.add(to.pos);
  double total = 0;
  for (var i = 1; i < pts.length; i++) {
    total += _d.as(LengthUnit.Meter, pts[i - 1], pts[i]);
  }
  final steps = <RouteStep>[];
  final toPromenade = _d.as(LengthUnit.Meter, pts[0], pts[1]);
  steps.add(RouteStep('انطلق من ${from.ar} باتجاه ممشى الكورنيش', 'Start at ${from.en} and head to the Corniche promenade', toPromenade, 0));
  if (pts.length > 3) {
    double walk = 0;
    for (var i = 2; i < pts.length - 1; i++) {
      walk += _d.as(LengthUnit.Meter, pts[i - 1], pts[i]);
    }
    final bear = _d.bearing(pts[1], pts[pts.length - 2]);
    final landmarks = places.where((p) => p.cat != Cat.service && p.id != to.id).where((p) {
      final lat = p.pos.latitude;
      final lo = min(pts[1].latitude, pts[pts.length - 2].latitude), hi = max(pts[1].latitude, pts[pts.length - 2].latitude);
      return lat > lo && lat < hi;
    }).toList();
    final lm = landmarks.isNotEmpty ? landmarks[landmarks.length ~/ 2] : null;
    steps.add(RouteStep(
      'سر على ممشى الكورنيش ${_dirAr(bear)} لمسافة ${fmtDist(walk, true)}${lm != null ? ' مروراً بـ${lm.nameAr}' : ''}',
      'Walk ${_dirEn(bear)} along the promenade for ${fmtDist(walk, false)}${lm != null ? ', passing ${lm.nameEn}' : ''}',
      walk,
      1,
    ));
  }
  final last = _d.as(LengthUnit.Meter, pts[pts.length - 2], pts.last);
  final lb = _d.bearing(pts[pts.length - 2], pts.last);
  steps.add(RouteStep('انعطف ${_dirAr(lb)} نحو ${to.nameAr} (${fmtDist(last, true)})', 'Turn ${_dirEn(lb)} towards ${to.nameEn} (${fmtDist(last, false)})', last, 2));
  steps.add(RouteStep('وصلت إلى ${to.nameAr} 🎉', 'You have arrived at ${to.nameEn} 🎉', 0, 3));
  return RouteResult(pts, total, max(1, (total / 75).round()), steps);
}

/// نقطة على المسار عند نسبة تقدم t (0..1) – تستخدم لمحاكاة الملاحة
LatLng pointAt(List<LatLng> pts, double t) {
  if (t <= 0) return pts.first;
  if (t >= 1) return pts.last;
  final seg = <double>[];
  double total = 0;
  for (var i = 1; i < pts.length; i++) {
    final d = _d.as(LengthUnit.Meter, pts[i - 1], pts[i]);
    seg.add(d);
    total += d;
  }
  var target = total * t;
  for (var i = 0; i < seg.length; i++) {
    if (target <= seg[i]) {
      final f = seg[i] == 0 ? 0 : target / seg[i];
      final a = pts[i], b = pts[i + 1];
      return LatLng(a.latitude + (b.latitude - a.latitude) * f, a.longitude + (b.longitude - a.longitude) * f);
    }
    target -= seg[i];
  }
  return pts.last;
}

double distanceFrom(Gate g, Place p) => _d.as(LengthUnit.Meter, g.pos, p.pos);
