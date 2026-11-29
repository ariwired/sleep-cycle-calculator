import 'package:flutter/material.dart';

import '../data/history.dart';
import '../l10n/app_localizations.dart';
import 'calculator_form.dart';
import 'generation_history_screen.dart';
import 'home_screen.dart';
import 'sleep_history_screen.dart';

/// Bottom navigation between the calculator and the two histories.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _form = CalculatorForm();
  int _index = 0;

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  void _editGeneration(GenerationEntry entry) {
    _form.load(entry);
    setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(form: _form),
          const SleepHistoryScreen(),
          GenerationHistoryScreen(onEdit: _editGeneration),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.calculate_outlined),
            selectedIcon: const Icon(Icons.calculate_rounded),
            label: l10n.tabCalculate,
          ),
          NavigationDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: l10n.tabSleep,
          ),
          NavigationDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: l10n.tabGenerations,
          ),
        ],
      ),
    );
  }
}
