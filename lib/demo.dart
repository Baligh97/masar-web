import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'data.dart';
import 'models.dart';
import 'state.dart';
import 'screens/assistant_screen.dart';
import 'screens/booking_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/map_screen.dart';
import 'screens/onboarding.dart';
import 'screens/place_screen.dart';
import 'screens/shell.dart';
import 'screens/tickets_screen.dart';

/// وضع العرض التوضيحي (للنسخة الويب فقط): يفتح شاشة محددة عبر ?demo=... لأغراض العرض التقديمي واللقطات.
String? demoKey() {
  if (!kIsWeb) return null;
  return Uri.base.queryParameters['demo'];
}

void applyDemoState(AppState s) {
  final q = Uri.base.queryParameters;
  s.lang = q['lang'] ?? 'ar';
  if (q['demo'] == 'splash' || (q['demo'] ?? '').startsWith('onb')) return;
  s.onboarded = true;
  s.interests = {for (final i in interestsList) i.key: ['sea', 'food', 'photo', 'family'].contains(i.key) ? 1.0 : 0.1};
  s.interests['sea'] = 1.6;
  s.interests['photo'] = 1.3;
  s.companions = 'family';
  s.favorites = {'p_marina', 'c_sunset'};
  s.views = {'p_marina': 2, 'p_roshn': 1, 'c_sunset': 1};
  s.learnEvents = 7;
  final e = events[1];
  s.tickets = [
    Ticket(
      id: 'MSR-482915',
      title: e.title(s.ar),
      place: placeById(e.placeId).name(s.ar),
      dateLabel: fmtDate(e.date, s.ar),
      time: e.time,
      kind: 'ticket',
      placeId: e.placeId,
      adults: 2,
      children: 1,
      total: 234.6,
      created: DateTime.now(),
    ),
  ];
}

Widget demoScreen(String key, AppState s) {
  switch (key) {
    case 'onb0':
      return const OnboardingScreen();
    case 'onb1':
      return const OnboardingScreen(initialPage: 1);
    case 'onb2':
      return const OnboardingScreen(initialPage: 2);
    case 'map':
      s.tab = 1;
      return const Shell();
    case 'route':
    case 'nav':
      s.tab = 1;
      s.gateId = 'g2';
      if (key == 'nav') MapScreen.demoProgress = .42;
      s.navTarget = placeById('p_circuit');
      return const Shell();
    case 'events':
      s.tab = 2;
      return const Shell();
    case 'tickets':
      s.tab = 3;
      return const Shell();
    case 'profile':
      s.tab = 4;
      return const Shell();
    case 'place':
      return PlaceScreen(place: placeById('p_marina'));
    case 'booking':
      return BookingScreen.event(events[1]);
    case 'ticket':
      return TicketDetail(ticket: s.tickets.first, justBooked: true);
    case 'assistant':
      return AssistantScreen(seed: s.ar ? const ['وين أقرب مطعم؟', 'كيف أروح للحلبة؟'] : const ['Nearest restaurant?', 'How do I get to the circuit?']);
    case 'explore':
      return const ExploreScreen(aiSort: true);
    default:
      s.tab = 0;
      return const Shell();
  }
}
