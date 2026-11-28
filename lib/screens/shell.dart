import 'package:flutter/material.dart';
import '../models.dart';
import '../state.dart';
import 'home.dart';
import 'map_screen.dart';
import 'events_screen.dart';
import 'tickets_screen.dart';
import 'profile_screen.dart';
import 'assistant_screen.dart';

class Shell extends StatelessWidget {
  const Shell({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(index: s.tab, children: const [HomeScreen(), MapScreen(), EventsScreen(), TicketsScreen(), ProfileScreen()]),
      floatingActionButton: s.tab == 0 || s.tab == 2
          ? FloatingActionButton.extended(
              key: const Key('fab_assistant'),
              backgroundColor: MC.coral,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(s.tx('المساعد الذكي', 'AI Assistant'), style: const TextStyle(fontWeight: FontWeight.w800)),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AssistantScreen())),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.tab,
        onDestinationSelected: s.setTab,
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: s.tx('الرئيسية', 'Home')),
          NavigationDestination(icon: const Icon(Icons.map_outlined), selectedIcon: const Icon(Icons.map_rounded), label: s.tx('الخريطة', 'Map')),
          NavigationDestination(icon: const Icon(Icons.event_outlined), selectedIcon: const Icon(Icons.event_rounded), label: s.tx('الفعاليات', 'Events')),
          NavigationDestination(
            icon: Badge(isLabelVisible: s.tickets.isNotEmpty, label: Text('${s.tickets.length}'), child: const Icon(Icons.confirmation_number_outlined)),
            selectedIcon: const Icon(Icons.confirmation_number_rounded),
            label: s.tx('تذاكري', 'Tickets'),
          ),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: s.tx('حسابي', 'Profile')),
        ],
      ),
    );
  }
}
