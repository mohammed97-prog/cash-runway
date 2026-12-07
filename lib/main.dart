import 'package:flutter/material.dart';

import 'app_state.dart';
import 'screens/items_screen.dart';
import 'screens/projection_screen.dart';
import 'screens/reports_screen.dart';

void main() => runApp(const CashRunwayApp());

class CashRunwayApp extends StatelessWidget {
  const CashRunwayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cash runway',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F5C4A)),
      ),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final AppState state = AppState();
  int index = 0;

  @override
  void initState() {
    super.initState();
    // A link like #reports opens the app on that tab.
    final fragment = Uri.base.fragment;
    final tab = _tabs.indexOf(fragment);
    if (tab >= 0) index = tab;
  }

  static const _tabs = ['items', 'projection', 'reports'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash runway'),
        centerTitle: false,
      ),
      body: IndexedStack(
        index: index,
        children: [
          ItemsScreen(state: state),
          ProjectionScreen(state: state),
          ReportsScreen(state: state),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        key: const Key('tabs'),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Items',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart_outlined),
            selectedIcon: Icon(Icons.show_chart),
            label: 'Projection',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
