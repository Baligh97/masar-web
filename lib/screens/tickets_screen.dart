import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../data.dart';
import '../models.dart';
import '../state.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.tx('تذاكري وحجوزاتي', 'My tickets & bookings')), automaticallyImplyLeading: false),
      body: s.tickets.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(color: MC.teal.withValues(alpha: .12), shape: BoxShape.circle),
                    child: const Icon(Icons.confirmation_number_rounded, size: 64, color: MC.teal),
                  ),
                  const SizedBox(height: 18),
                  Text(s.tx('لا توجد حجوزات بعد', 'No bookings yet'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text(s.tx('احجز فعالية أو تجربة وستظهر تذكرتك هنا مع رمز QR للدخول.', 'Book an event or experience and your QR ticket will appear here.'),
                      textAlign: TextAlign.center, style: const TextStyle(color: MC.muted)),
                  const SizedBox(height: 18),
                  FilledButton(onPressed: () => s.setTab(2), child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text(s.tx('تصفح الفعاليات', 'Browse events')))),
                ]),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              itemCount: s.tickets.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (c, i) {
                final t = s.tickets[i];
                final p = placeById(t.placeId);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetail(ticket: t))),
                    child: Row(children: [
                      Container(width: 8, height: 96, color: p.info.color),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                          const SizedBox(height: 4),
                          Text('${t.dateLabel} • ${t.time}', style: const TextStyle(color: MC.muted)),
                          const SizedBox(height: 4),
                          Text(t.id, style: const TextStyle(color: MC.deep, fontWeight: FontWeight.w700, fontSize: 12)),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: QrImageView(data: t.id, size: 64, padding: EdgeInsets.zero),
                      ),
                    ]),
                  ),
                );
              },
            ),
    );
  }
}

class TicketDetail extends StatelessWidget {
  final Ticket ticket;
  final bool justBooked;
  const TicketDetail({super.key, required this.ticket, this.justBooked = false});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final t = ticket;
    final p = placeById(t.placeId);
    return Scaffold(
      backgroundColor: MC.navy,
      appBar: AppBar(backgroundColor: MC.navy, foregroundColor: Colors.white, title: Text(s.tx('تذكرتك', 'Your ticket'), style: const TextStyle(color: Colors.white))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        if (justBooked)
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: const Color(0xFF2E9D57), borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(child: Text(s.tx('تم الحجز بنجاح! أُرسلت نسخة إلى تذاكري.', 'Booking confirmed! Saved to My Tickets.'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700))),
            ]),
          ),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
          child: Column(children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [p.info.color, MC.deep]),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Row(children: [
                Image.asset('assets/img/mark.png', width: 40),
                const SizedBox(width: 10),
                Expanded(child: Text(t.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800))),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                QrImageView(data: 'MASAR|${t.id}|${t.placeId}|${t.dateLabel}|${t.time}', size: 210, eyeStyle: const QrEyeStyle(color: MC.navy, eyeShape: QrEyeShape.square), dataModuleStyle: const QrDataModuleStyle(color: MC.navy, dataModuleShape: QrDataModuleShape.circle)),
                const SizedBox(height: 8),
                Text(t.id, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2, color: MC.deep)),
                const Divider(height: 30),
                _kv(s.tx('المكان', 'Venue'), t.place),
                _kv(s.tx('التاريخ', 'Date'), t.dateLabel),
                _kv(s.tx('الوقت', 'Time'), t.time),
                _kv(s.tx('الأشخاص', 'Guests'), '${t.adults} ${s.tx('بالغ', 'adult')}${t.children > 0 ? ' + ${t.children} ${s.tx('طفل', 'child')}' : ''}'),
                _kv(s.tx('المدفوع', 'Paid'), t.total == 0 ? s.tx('مجاني / الدفع في المكان', 'Free / pay at venue') : fmtMoney(t.total, s.ar)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(s.tx('اعرض رمز QR عند البوابة للدخول السريع.', 'Show this QR code at the gate for fast entry.'), textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: MC.coral),
          onPressed: () {
            s.navigateTo(p);
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
          icon: const Icon(Icons.directions_walk_rounded),
          label: Text(s.tx('خذني إلى المكان', 'Take me there')),
        ),
      ]),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [Text(k, style: const TextStyle(color: MC.muted)), const Spacer(), Flexible(child: Text(v, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700)))]),
      );
}
