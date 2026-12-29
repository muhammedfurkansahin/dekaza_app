import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../app/theme.dart';
import '../controller/cubit/finance_cubit.dart';
import 'pages/cards_page.dart';
import 'pages/entry_page.dart';
import 'pages/home_page.dart';
import 'pages/plan_page.dart';
import 'pages/reports_page.dart';

class Shell extends StatefulWidget {
  final int initialTab;
  const Shell({super.key, this.initialTab = 0});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  late int tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    final ready = context.select((FinanceCubit c) => c.state.ready);
    if (!ready) return const Scaffold();
    void goTo(int i) => setState(() => tab = i);
    return Scaffold(
      body: switch (tab) {
        0 => HomePage(goTo: goTo),
        1 => const ReportsPage(),
        2 => const PlanPage(),
        _ => const CardsPage(),
      },
      bottomNavigationBar: Material(
        color: context.c.surface,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 44 + MediaQuery.textScalerOf(context).scale(24),
            child: Row(children: [
              _Tab(Icons.home_rounded, 'Özet', tab == 0, () => goTo(0)),
              _Tab(Icons.bar_chart_rounded, 'Grafikler', tab == 1, () => goTo(1)),
              Semantics(
                button: true,
                label: 'İşlem ekle',
                child: Material(
                  color: context.c.expense,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => openEntryPage(context),
                    onLongPress: () => openEntryPage(context, income: true),
                    child: const SizedBox(
                        width: 60, height: 50, child: Icon(Icons.add_rounded, color: Colors.white, size: 30)),
                  ),
                ),
              ),
              _Tab(Icons.event_note_rounded, 'Plan', tab == 2, () => goTo(2)),
              _Tab(Icons.credit_card_rounded, 'Kartlar', tab == 3, () => goTo(3)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _Tab(this.icon, this.label, this.selected, this.onTap);

  @override
  Widget build(BuildContext context) {
    final color = selected ? context.c.expense : context.c.muted;
    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: InkResponse(
          onTap: onTap,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 3),
            Text(label,
                style: context.t.labelSmall!.copyWith(color: selected ? context.c.ink : context.c.muted)),
          ]),
        ),
      ),
    );
  }
}
