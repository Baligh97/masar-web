import 'package:flutter/material.dart';
import '../ai.dart';
import '../models.dart';
import '../state.dart';
import '../widgets.dart';
import 'booking_screen.dart';
import 'place_screen.dart';

class _Msg {
  final bool me;
  final String text;
  final AssistantReply? reply;
  _Msg(this.me, this.text, [this.reply]);
}

class AssistantScreen extends StatefulWidget {
  final List<String> seed;
  const AssistantScreen({super.key, this.seed = const []});
  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _ctl = TextEditingController();
  final _scroll = ScrollController();
  final List<_Msg> _msgs = [];
  bool _typing = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_msgs.isEmpty) {
      final s = AppScope.of(context);
      _msgs.add(_Msg(false, s.tx('أهلاً! أنا مساعد مَسار الذكي 🤖🌊\nاسألني عن أي شيء في واجهة جدة البحرية: الطرق، المطاعم، الفعاليات، الخدمات، أو اطلب اقتراحاً يناسبك.',
          'Hi! I’m MASAR’s smart assistant 🤖🌊\nAsk me anything about Jeddah Waterfront: directions, food, events, services — or ask for a personal suggestion.')));
      for (final q in widget.seed) {
        _msgs.add(_Msg(true, q));
        final r = Assistant.reply(s, q);
        _msgs.add(_Msg(false, r.text, r));
      }
    }
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    final s = AppScope.read(context);
    setState(() {
      _msgs.add(_Msg(true, text));
      _typing = true;
    });
    _ctl.clear();
    _toEnd();
    await Future.delayed(const Duration(milliseconds: 700));
    final r = Assistant.reply(s, text);
    if (!mounted) return;
    setState(() {
      _typing = false;
      _msgs.add(_Msg(false, r.text, r));
    });
    _toEnd();
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent + 200, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      });

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final quick = s.ar
        ? ['اقترح لي شيئاً', 'أقرب مطعم', 'فعاليات اليوم', 'كيف أروح للحلبة؟', 'دورات المياه', 'أنشطة للأطفال']
        : ['Suggest something', 'Nearest restaurant', 'Events today', 'How to get to the circuit?', 'Restrooms', 'Kids activities'];
    return Scaffold(
      appBar: AppBar(
        title: Row(mainAxisSize: MainAxisSize.min, children: [
          const CircleAvatar(radius: 16, backgroundColor: MC.coral, child: Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 18)),
          const SizedBox(width: 8),
          Flexible(child: Text(s.tx('مساعد مَسار الذكي', 'MASAR Assistant'), overflow: TextOverflow.ellipsis)),
        ]),
      ),
      body: Column(children: [
        Expanded(
          child: ListView.builder(
            controller: _scroll,
            padding: const EdgeInsets.all(14),
            itemCount: _msgs.length + (_typing ? 1 : 0),
            itemBuilder: (c, i) {
              if (i == _msgs.length) return _bubble(false, s.tx('يكتب...', 'typing...'), italic: true);
              final m = _msgs[i];
              return Column(crossAxisAlignment: m.me ? CrossAxisAlignment.start : CrossAxisAlignment.end, children: [
                _bubble(m.me, m.text),
                if (m.reply != null) ...m.reply!.places.map((p) => _placeCard(p)),
                if (m.reply != null) ...m.reply!.events.map((e) => _eventCard(e)),
              ]);
            },
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            children: quick.map((q) => Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ActionChip(label: Text(q), onPressed: () => _send(q)))).toList(),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
            child: Row(children: [
              Expanded(
                child: TextField(
                  key: const Key('chat_input'),
                  controller: _ctl,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _send,
                  decoration: InputDecoration(hintText: s.tx('اكتب سؤالك...', 'Type your question...')),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                key: const Key('chat_send'),
                style: IconButton.styleFrom(backgroundColor: MC.deep, minimumSize: const Size(50, 50)),
                onPressed: () => _send(_ctl.text),
                icon: const Icon(Icons.send_rounded),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  Widget _bubble(bool me, String text, {bool italic = false}) {
    return Align(
      alignment: me ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: const BoxConstraints(maxWidth: 310),
        decoration: BoxDecoration(
          color: me ? MC.deep : Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(text, style: TextStyle(color: me ? Colors.white : MC.ink, height: 1.5, fontStyle: italic ? FontStyle.italic : null)),
      ),
    );
  }

  Widget _placeCard(Place p) {
    final s = AppScope.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(bottom: 6),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                SizedBox(width: 50, child: PlaceCover(place: p, height: 50, radius: 12)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name(s.ar), style: const TextStyle(fontWeight: FontWeight.w800)),
                    RatingChip(p.rating),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(
                  child: TextButton.icon(
                    onPressed: () {
                      s.navigateTo(p);
                      Navigator.of(context).popUntil((r) => r.isFirst);
                    },
                    icon: const Icon(Icons.directions_walk_rounded, size: 18),
                    label: Text(s.tx('خذني هناك', 'Take me'), style: const TextStyle(fontSize: 13)),
                  ),
                ),
                Expanded(
                  child: TextButton.icon(
                    onPressed: () => openPlace(context, p),
                    icon: const Icon(Icons.info_outline_rounded, size: 18),
                    label: Text(s.tx('التفاصيل', 'Details'), style: const TextStyle(fontSize: 13)),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _eventCard(EventItem e) {
    final s = AppScope.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: 300,
        margin: const EdgeInsets.only(bottom: 6),
        child: Card(
          child: ListTile(
            leading: Icon(catInfo[e.cat]!.icon, color: catInfo[e.cat]!.color),
            title: Text(e.title(s.ar), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            subtitle: Text('${fmtDate(e.date, s.ar)} • ${e.time}'),
            trailing: const Icon(Icons.chevron_left_rounded),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen.event(e))),
          ),
        ),
      ),
    );
  }
}
