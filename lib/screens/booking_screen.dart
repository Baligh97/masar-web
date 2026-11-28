import 'dart:math';
import 'package:flutter/material.dart';
import '../data.dart';
import '../models.dart';
import '../state.dart';
import '../widgets.dart';
import 'tickets_screen.dart';

/// شاشة الحجز الموحدة: تذاكر الأماكن، الفعاليات، طاولات المطاعم، غرف الفنادق
class BookingScreen extends StatefulWidget {
  final Place place;
  final EventItem? event;
  const BookingScreen._(this.place, this.event);
  factory BookingScreen.place(Place p) => BookingScreen._(p, null);
  factory BookingScreen.event(EventItem e) => BookingScreen._(placeById(e.placeId), e);
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  int _day = 0;
  String? _time;
  int _adults = 2, _children = 0;
  String _pay = 'mada';
  bool _busy = false;

  EventItem? get e => widget.event;
  Place get p => widget.place;
  BookKind get kind => e != null ? BookKind.ticket : p.book;

  double get unit => e != null ? e!.price : (kind == BookKind.table ? 0 : p.fee);

  List<String> get slots {
    if (e != null) return [e!.time];
    switch (kind) {
      case BookKind.table:
        return ['1:00 PM', '3:00 PM', '7:00 PM', '8:00 PM', '9:00 PM', '10:30 PM'];
      case BookKind.room:
        return ['1', '2', '3', '4', '5'];
      default:
        return ['10:00 AM', '12:00 PM', '4:00 PM', '5:30 PM', '8:00 PM'];
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final discount = p.offerAr != null && p.offerAr!.contains('15') ? .15 : 0.0;
    final nights = kind == BookKind.room ? int.parse(_time ?? '1') : 1;
    final sub = kind == BookKind.room ? unit * nights : unit * _adults + unit * .5 * _children;
    final disc = sub * discount;
    final net = sub - disc;
    final vat = net * .15;
    final total = net + vat;
    final title = e?.title(s.ar) ?? p.name(s.ar);
    final days = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
    final date = e?.date ?? days[_day];
    _time ??= slots.first;

    return Scaffold(
      appBar: AppBar(title: Text(s.tx('إتمام الحجز', 'Checkout'))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(children: [
              SizedBox(width: 72, child: PlaceCover(place: p, height: 72, radius: 14)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(p.name(s.ar), style: const TextStyle(color: MC.muted)),
                  if (e != null) Text(e!.desc(s.ar), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: MC.muted)),
                ]),
              ),
            ]),
          ),
        ),
        if (e == null) ...[
          _h(s.tx('اختر التاريخ', 'Choose date')),
          SizedBox(
            height: 78,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (c, i) {
                final sel = _day == i;
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => _day = i),
                  child: Container(
                    width: 64,
                    decoration: BoxDecoration(color: sel ? MC.deep : Colors.white, borderRadius: BorderRadius.circular(16)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(i == 0 ? s.tx('اليوم', 'Today') : dayName(days[i], s.ar), style: TextStyle(fontSize: 12, color: sel ? Colors.white70 : MC.muted)),
                      Text('${days[i].day}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: sel ? Colors.white : MC.ink)),
                    ]),
                  ),
                );
              },
            ),
          ),
        ] else ...[
          _h(s.tx('موعد الفعالية', 'Event date')),
          Text('${fmtDate(date, s.ar)} • ${e!.time}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ],
        _h(kind == BookKind.room ? s.tx('عدد الليالي', 'Nights') : s.tx('الوقت', 'Time')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: slots
              .map((t) => ChoiceChip(
                    label: Text(kind == BookKind.room ? '$t ${s.tx('ليلة', 'night')}' : t),
                    selected: _time == t,
                    onSelected: (_) => setState(() => _time = t),
                  ))
              .toList(),
        ),
        _h(kind == BookKind.table ? s.tx('عدد الأشخاص', 'Guests') : (kind == BookKind.room ? s.tx('النزلاء', 'Guests') : s.tx('التذاكر', 'Tickets'))),
        _counter(s.tx('بالغون', 'Adults'), _adults, (v) => setState(() => _adults = v), min: 1),
        if (kind != BookKind.room) _counter(s.tx('أطفال (نصف السعر)', 'Children (half price)'), _children, (v) => setState(() => _children = v)),
        if (unit > 0) ...[
          _h(s.tx('طريقة الدفع', 'Payment method')),
          RadioGroup<String>(
            groupValue: _pay,
            onChanged: (v) => setState(() => _pay = v!),
            child: Column(children: [('mada', 'مدى', 'mada', Icons.credit_card_rounded), ('apple', 'Apple Pay', 'Apple Pay', Icons.phone_iphone_rounded), ('stc', 'STC Pay', 'STC Pay', Icons.account_balance_wallet_rounded), ('tabby', 'تقسيط (تابي)', 'Tabby (instalments)', Icons.calendar_view_month_rounded)]
              .map((m) => Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: RadioListTile<String>(
                      value: m.$1,
                      title: Text(s.ar ? m.$2 : m.$3, style: const TextStyle(fontWeight: FontWeight.w700)),
                      secondary: Icon(m.$4, color: MC.deep),
                    ),
                  )).toList()),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              if (unit == 0)
                Row(children: [
                  const Icon(Icons.check_circle_rounded, color: Color(0xFF2E9D57)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s.tx('الحجز مجاني – ادفع في المكان', 'Free reservation – pay at venue'), style: const TextStyle(fontWeight: FontWeight.w700))),
                ])
              else ...[
                _row(s.tx('المجموع الفرعي', 'Subtotal'), fmtMoney(sub, s.ar)),
                if (disc > 0) _row(s.tx('خصم مَسار 15%', 'MASAR discount 15%'), '- ${fmtMoney(disc, s.ar)}', color: const Color(0xFF2E9D57)),
                _row(s.tx('ضريبة القيمة المضافة 15%', 'VAT 15%'), fmtMoney(vat, s.ar)),
                const Divider(height: 22),
                _row(s.tx('الإجمالي', 'Total'), fmtMoney(total, s.ar), bold: true),
              ],
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          const Icon(Icons.lock_rounded, size: 14, color: MC.muted),
          const SizedBox(width: 4),
          Expanded(child: Text(s.tx('عملية دفع تجريبية (نموذج أولي) – لن يتم خصم أي مبلغ.', 'Demo payment (prototype) – no money is charged.'), style: const TextStyle(fontSize: 12, color: MC.muted))),
        ]),
        const SizedBox(height: 90),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            key: const Key('btn_confirm'),
            onPressed: _busy
                ? null
                : () async {
                    setState(() => _busy = true);
                    await Future.delayed(const Duration(milliseconds: 1200));
                    if (!context.mounted) return;
                    final t = Ticket(
                      id: 'MSR-${100000 + Random().nextInt(899999)}',
                      title: title,
                      place: p.name(s.ar),
                      dateLabel: fmtDate(date, s.ar),
                      time: kind == BookKind.room ? '${_time!} ${s.tx('ليلة', 'night(s)')}' : _time!,
                      kind: kind.name,
                      placeId: p.id,
                      adults: _adults,
                      children: _children,
                      total: unit == 0 ? 0 : total,
                      created: DateTime.now(),
                    );
                    s.addTicket(t, e?.tags ?? p.tags);
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => TicketDetail(ticket: t, justBooked: true)));
                  },
            child: _busy
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3))
                : Text(unit == 0 ? s.tx('تأكيد الحجز', 'Confirm reservation') : '${s.tx('ادفع', 'Pay')} ${fmtMoney(total, s.ar)}'),
          ),
        ),
      ),
    );
  }

  Widget _h(String t) => Padding(padding: const EdgeInsets.only(top: 20, bottom: 10), child: Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: MC.navy)));

  Widget _row(String k, String v, {bool bold = false, Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(children: [
          Text(k, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w500, fontSize: bold ? 17 : 14)),
          const Spacer(),
          Text(v, style: TextStyle(fontWeight: bold ? FontWeight.w800 : FontWeight.w600, fontSize: bold ? 18 : 14, color: color ?? (bold ? MC.deep : MC.ink))),
        ]),
      );

  Widget _counter(String label, int v, ValueChanged<int> on, {int min = 0}) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          child: Row(children: [
            Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700))),
            IconButton.filledTonal(onPressed: v > min ? () => on(v - 1) : null, icon: const Icon(Icons.remove_rounded)),
            SizedBox(width: 36, child: Text('$v', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
            IconButton.filledTonal(onPressed: v < 10 ? () => on(v + 1) : null, icon: const Icon(Icons.add_rounded)),
          ]),
        ),
      );
}
