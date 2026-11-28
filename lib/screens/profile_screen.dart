import 'package:flutter/material.dart';
import '../data.dart';
import '../main.dart';
import '../models.dart';
import '../state.dart';
import 'place_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sorted = interestsList.toList()..sort((a, b) => (s.interests[b.key] ?? 0).compareTo(s.interests[a.key] ?? 0));
    final maxW = sorted.isEmpty ? 1.0 : (s.interests[sorted.first.key] ?? 1).clamp(1.0, 3.0);
    final favs = places.where((p) => s.favorites.contains(p.id)).toList();
    return Scaffold(
      appBar: AppBar(title: Text(s.tx('حسابي', 'My profile')), automaticallyImplyLeading: false),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 100), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(gradient: const LinearGradient(colors: [MC.navy, MC.deep]), borderRadius: BorderRadius.circular(22)),
          child: Row(children: [
            CircleAvatar(radius: 30, backgroundColor: MC.coral, child: Text(s.name.isEmpty ? '👋' : s.name.characters.first, style: const TextStyle(fontSize: 24, color: Colors.white))),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.name.isEmpty ? s.tx('زائر الواجهة', 'Waterfront visitor') : s.name, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('${s.tickets.length} ${s.tx('حجوزات', 'bookings')} • ${s.favorites.length} ${s.tx('مفضلة', 'favourites')} • ${s.views.length} ${s.tx('أماكن مُستكشفة', 'explored')}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
              ]),
            ),
            IconButton(
              icon: const Icon(Icons.edit_rounded, color: Colors.white),
              onPressed: () async {
                final c = TextEditingController(text: s.name);
                final v = await showDialog<String>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(s.tx('اسمك', 'Your name')),
                    content: TextField(controller: c, autofocus: true),
                    actions: [FilledButton(onPressed: () => Navigator.pop(context, c.text), child: Text(s.tx('حفظ', 'Save')))],
                  ),
                );
                if (v != null) s.setName(v.trim());
              },
            ),
          ]),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.psychology_rounded, color: MC.coral),
                const SizedBox(width: 6),
                Expanded(child: Text(s.tx('ملفك الذكي (ما تعلّمه مَسار عنك)', 'Your AI taste profile'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
              ]),
              const SizedBox(height: 4),
              Text(s.tx('يتحدّث تلقائياً من تفاعلاتك (${s.learnEvents} تفاعل) لتحسين التوصيات.', 'Auto-updates from your interactions (${s.learnEvents}) to improve suggestions.'),
                  style: const TextStyle(color: MC.muted, fontSize: 12.5)),
              const SizedBox(height: 12),
              ...sorted.map((i) {
                final w = (s.interests[i.key] ?? 0) / maxW;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(children: [
                    Icon(i.icon, size: 18, color: MC.deep),
                    const SizedBox(width: 6),
                    SizedBox(width: 105, child: Text(s.ar ? i.ar : i.en, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(value: w.clamp(0.02, 1.0), minHeight: 10, color: Color.lerp(MC.teal, MC.coral, 1 - w)!, backgroundColor: MC.bg),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Switch(value: (s.interests[i.key] ?? 0) >= .5, onChanged: (_) => s.toggleInterest(i.key)),
                  ]),
                );
              }),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.language_rounded, color: MC.deep),
              title: Text(s.tx('اللغة', 'Language')),
              trailing: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: const [ButtonSegment(value: 'ar', label: Text('عربي')), ButtonSegment(value: 'en', label: Text('EN'))],
                selected: {s.lang},
                onSelectionChanged: (v) => s.setLang(v.first),
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.groups_rounded, color: MC.deep),
              title: Text(s.tx('أزور مع', 'Visiting with')),
              trailing: DropdownButton<String>(
                value: s.companions,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(value: 'family', child: Text(s.tx('العائلة', 'Family'))),
                  DropdownMenuItem(value: 'friends', child: Text(s.tx('الأصدقاء', 'Friends'))),
                  DropdownMenuItem(value: 'couple', child: Text(s.tx('شريك الحياة', 'Partner'))),
                  DropdownMenuItem(value: 'solo', child: Text(s.tx('بمفردي', 'Solo'))),
                ],
                onChanged: (v) => s.setCompanions(v!),
              ),
            ),
          ]),
        ),
        if (favs.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(s.tx('المفضلة', 'Favourites'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          ...favs.map((p) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Icon(p.info.icon, color: p.info.color),
                  title: Text(p.name(s.ar), style: const TextStyle(fontWeight: FontWeight.w700)),
                  trailing: const Icon(Icons.favorite_rounded, color: MC.coral),
                  onTap: () => openPlace(context, p),
                ),
              )),
        ],
        const SizedBox(height: 14),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.info_outline_rounded, color: MC.deep),
              title: Text(s.tx('عن مَسار', 'About MASAR')),
              subtitle: Text(s.tx('الإصدار 1.0.0 – مشروع ريادي، الكلية التقنية العالمية للبنات بجدة', 'v1.0.0 – Entrepreneurship project, Jeddah')),
              onTap: () => showAboutDialog(
                context: context,
                applicationName: 'مَسار | MASAR',
                applicationVersion: '1.0.0',
                applicationIcon: Image.asset('assets/img/mark.png', width: 48),
                children: [
                  Text(s.tx('تطبيق سياحي ذكي لواجهة جدة البحرية: توجيه داخلي، توصيات بالذكاء الاصطناعي، حجوزات وفعاليات.\nبيانات الخرائط © مساهمو OpenStreetMap.',
                      'Smart tourism app for Jeddah Waterfront: wayfinding, AI recommendations, bookings and events.\nMap data © OpenStreetMap contributors.')),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.restart_alt_rounded, color: MC.coral),
              title: Text(s.tx('إعادة ضبط التطبيق', 'Reset app')),
              onTap: () async {
                await s.reset();
                if (!context.mounted) return;
                Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const SplashScreen()), (_) => false);
              },
            ),
          ]),
        ),
      ]),
    );
  }
}
