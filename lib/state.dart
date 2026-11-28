import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  SharedPreferences? _p;
  String lang = 'ar';
  bool onboarded = false;
  String name = '';
  String companions = 'family'; // solo | family | friends | couple
  Map<String, double> interests = {};
  Set<String> favorites = {};
  Map<String, int> views = {};
  List<Ticket> tickets = [];
  int learnEvents = 0;

  // حالة الواجهة (غير محفوظة)
  int tab = 0;
  Place? navTarget;
  String gateId = 'g2';
  bool offlineMap = false; // يُستخدم في الاختبارات الآلية

  bool get ar => lang == 'ar';
  String tx(String a, String e) => ar ? a : e;

  Future<void> load() async {
    try {
      _p = await SharedPreferences.getInstance();
      final raw = _p!.getString('masar_state');
      if (raw != null) {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        lang = j['lang'] ?? 'ar';
        onboarded = j['onboarded'] ?? false;
        name = j['name'] ?? '';
        companions = j['companions'] ?? 'family';
        interests = (j['interests'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toDouble()));
        favorites = Set<String>.from(j['favorites'] ?? []);
        views = (j['views'] as Map? ?? {}).map((k, v) => MapEntry(k as String, (v as num).toInt()));
        tickets = (j['tickets'] as List? ?? []).map((e) => Ticket.fromJson(Map<String, dynamic>.from(e))).toList();
        learnEvents = j['learnEvents'] ?? 0;
        gateId = j['gateId'] ?? 'g2';
      }
    } catch (_) {}
  }

  void _save() {
    final j = {
      'lang': lang,
      'onboarded': onboarded,
      'name': name,
      'companions': companions,
      'interests': interests,
      'favorites': favorites.toList(),
      'views': views,
      'tickets': tickets.map((t) => t.toJson()).toList(),
      'learnEvents': learnEvents,
      'gateId': gateId,
    };
    _p?.setString('masar_state', jsonEncode(j));
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void setLang(String l) {
    lang = l;
    _changed();
  }

  void setName(String n) {
    name = n;
    _changed();
  }

  void setCompanions(String c) {
    companions = c;
    _changed();
  }

  void setGate(String g) {
    gateId = g;
    _changed();
  }

  void completeOnboarding(Set<String> ints, String comp) {
    interests = {for (final i in interestsList) i.key: ints.contains(i.key) ? 1.0 : 0.1};
    companions = comp;
    onboarded = true;
    _changed();
  }

  void toggleInterest(String k) {
    final v = interests[k] ?? 0.1;
    interests[k] = v >= 0.5 ? 0.1 : 1.0;
    _changed();
  }

  /// التعلّم الضمني: تحديث متجه التفضيلات بناءً على سلوك المستخدم
  void _learn(List<String> tags, double w) {
    for (final t in tags) {
      if (interestByKey(t) == null) continue;
      interests[t] = ((interests[t] ?? 0.1) + w).clamp(0.0, 3.0);
    }
    learnEvents++;
  }

  void registerView(Place p) {
    views[p.id] = (views[p.id] ?? 0) + 1;
    _learn(p.tags, 0.08);
    _changed();
  }

  void toggleFav(Place p) {
    if (favorites.contains(p.id)) {
      favorites.remove(p.id);
      _learn(p.tags, -0.2);
    } else {
      favorites.add(p.id);
      _learn(p.tags, 0.35);
    }
    _changed();
  }

  void dislike(Place p) {
    _learn(p.tags, -0.3);
    _changed();
  }

  void addTicket(Ticket t, List<String> tags) {
    tickets.insert(0, t);
    _learn(tags, 0.5);
    _changed();
  }

  void setTab(int i) {
    tab = i;
    notifyListeners();
  }

  void navigateTo(Place p) {
    navTarget = p;
    tab = 1;
    notifyListeners();
  }

  void clearNav() {
    navTarget = null;
    notifyListeners();
  }

  Future<void> reset() async {
    await _p?.clear();
    onboarded = false;
    interests = {};
    favorites = {};
    views = {};
    tickets = [];
    learnEvents = 0;
    name = '';
    tab = 0;
    navTarget = null;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState super.notifier, required super.child});
  static AppState of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
  static AppState read(BuildContext c) => c.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
