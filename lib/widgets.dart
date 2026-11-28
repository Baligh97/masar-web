import 'package:flutter/material.dart';
import 'models.dart';
import 'state.dart';

/// غلاف بصري للمكان (تدرج لوني + أيقونة + نمط موجي) بدون الحاجة لصور من الإنترنت
class PlaceCover extends StatelessWidget {
  final Place place;
  final double height;
  final double radius;
  final bool big;
  const PlaceCover({super.key, required this.place, this.height = 120, this.radius = 18, this.big = false});

  @override
  Widget build(BuildContext context) {
    final c = place.info.color;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: Stack(fit: StackFit.expand, children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color.lerp(c, Colors.white, .15)!, Color.lerp(c, MC.navy, .55)!],
              ),
            ),
          ),
          CustomPaint(painter: _WavesPainter()),
          Positioned(
            right: big ? 24 : 12,
            top: big ? 30 : 12,
            child: Icon(place.info.icon, size: big ? 96 : 46, color: Colors.white.withValues(alpha: .9)),
          ),
          Positioned(
            left: big ? 20 : 10,
            top: big ? 20 : 10,
            child: Container(
              width: big ? 70 : 34,
              height: big ? 70 : 34,
              decoration: BoxDecoration(color: MC.coral.withValues(alpha: .85), shape: BoxShape.circle),
            ),
          ),
        ]),
      ),
    );
  }
}

class _WavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p1 = Paint()..color = Colors.white.withValues(alpha: .16);
    final p2 = Paint()..color = Colors.white.withValues(alpha: .10);
    for (final e in [(p1, .70), (p2, .82)]) {
      final y = s.height * e.$2;
      final path = Path()..moveTo(0, y);
      final w = s.width / 4;
      for (var i = 0; i < 4; i++) {
        path.quadraticBezierTo(w * i + w / 4, y - 12, w * i + w / 2, y);
        path.quadraticBezierTo(w * i + 3 * w / 4, y + 12, w * (i + 1), y);
      }
      path
        ..lineTo(s.width, s.height)
        ..lineTo(0, s.height)
        ..close();
      canvas.drawPath(path, e.$1);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RatingChip extends StatelessWidget {
  final double rating;
  final int? reviews;
  final bool light;
  const RatingChip(this.rating, {super.key, this.reviews, this.light = false});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.star_rounded, color: Color(0xFFFFB300), size: 18),
      const SizedBox(width: 2),
      Text(rating.toStringAsFixed(1), style: TextStyle(fontWeight: FontWeight.w700, color: light ? Colors.white : MC.ink)),
      if (reviews != null)
        Text(' (${reviews! >= 1000 ? '${(reviews! / 1000).toStringAsFixed(1)}${s.tx('ألف', 'k')}' : reviews})',
            style: TextStyle(color: light ? Colors.white70 : MC.muted, fontSize: 12)),
    ]);
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  final IconData? icon;
  const SectionTitle(this.title, {super.key, this.action, this.onAction, this.icon});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, color: MC.teal, size: 22), const SizedBox(width: 6)],
        Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: MC.navy))),
        if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
      ]),
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  const Pill(this.text, {super.key, this.color = MC.teal, this.icon});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 14, color: color), const SizedBox(width: 4)],
        Flexible(child: Text(text, overflow: TextOverflow.ellipsis, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12))),
      ]),
    );
  }
}

String priceLabel(Place p, bool ar) {
  if (p.book == BookKind.ticket) return fmtMoney(p.fee, ar);
  if (p.book == BookKind.room) return ar ? '${fmtMoney(p.fee, true)} / ليلة' : '${fmtMoney(p.fee, false)} / night';
  if (p.price == 0) return ar ? 'مجاني' : 'Free';
  return '\$' * p.price;
}
