import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../../controller/reports.dart';
import '../sheets/plan_sheets.dart';
import '../widget/common.dart';

/// Bütçe sınırları ve abonelikler: ileriye dönük her şey.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  bool subs = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<FinanceCubit>().state;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan'),
        actions: [
          if (subs)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton(onPressed: () => openSubscriptionSheet(context), child: const Text('Abonelik ekle')),
            ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
          child: Segmented<bool>(
            options: const {false: 'Bütçe', true: 'Abonelikler'},
            value: subs,
            onChanged: (v) => setState(() => subs = v),
          ),
        ),
        Expanded(child: subs ? _subscriptions(context, s) : _budgets(context, s)),
      ]),
    );
  }

  Widget _budgets(BuildContext context, FinanceState s) {
    final db = context.read<FinanceCubit>().db;
    final entries = entriesIn(s.entries, DateSpan.of(Span.ay, DateTime.now()));
    final spent = {for (final e in byCategory(entries)) e.key: e.value};
    final total = totalsOf(entries).expense;
    void edit(String id) => showFormSheet(context, BudgetSheet(db: db, category: id, limit: s.budgets[id]));
    final limited = expenseCategories.where((c) => s.budgets.containsKey(c.id)).toList();
    final open = expenseCategories.where((c) => !s.budgets.containsKey(c.id)).toList();

    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Panel(
        title: 'Toplam bütçe',
        child: s.totalBudget == null
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Bu ay ${money(total)} harcadın. Bir üst sınır koy, günlük payını hesaplayalım.',
                    style: context.t.bodyMedium!.copyWith(color: context.c.muted)),
                const SizedBox(height: 14),
                FilledButton(onPressed: () => edit(totalBudgetId), child: const Text('Aylık bütçe belirle')),
              ])
            : BudgetRow(
                name: 'Bu ay', spent: total, limit: s.totalBudget!, onTap: () => edit(totalBudgetId)),
      ),
      if (limited.isNotEmpty)
        Panel(
          title: 'Kategori bütçeleri',
          child: Column(children: [
            for (final c in limited)
              BudgetRow(
                name: c.name,
                leading: CategoryIcon(c),
                spent: spent[c.id] ?? 0,
                limit: s.budgets[c.id]!,
                onTap: () => edit(c.id),
              ),
          ]),
        ),
      if (open.isNotEmpty) ...[
        const SectionHeader('Sınır eklenebilecekler'),
        for (final c in open)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
            leading: CategoryIcon(c),
            title: Text(c.name, style: context.t.titleMedium!.copyWith(fontSize: 15)),
            subtitle: Text('Bu ay ${money(spent[c.id] ?? 0)}', style: context.t.bodySmall),
            trailing: Icon(Icons.add_rounded, color: context.c.expense, semanticLabel: 'Sınır ekle'),
            onTap: () => edit(c.id),
          ),
      ],
    ]);
  }

  Widget _subscriptions(BuildContext context, FinanceState s) {
    if (s.subscriptions.isEmpty) {
      return ListView(children: [
        EmptyState(
          icon: Icons.autorenew_rounded,
          title: 'Henüz abonelik yok',
          body: 'Müzik, internet, kira gibi düzenli ödemeleri ekle. Günü gelince gider olarak kendiliğinden işlenir.',
          action: 'Abonelik ekle',
          onAction: () => openSubscriptionSheet(context),
        ),
      ]);
    }
    final monthly = monthlyCost(s.subscriptions);
    final active = s.subscriptions.where((x) => x.active).toList();
    final paused = s.subscriptions.where((x) => !x.active).toList();
    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      Panel(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Aylık ortalama', style: context.t.bodyMedium!.copyWith(color: context.c.muted)),
          Text(money(monthly.roundToDouble()), style: context.t.displaySmall),
          const SizedBox(height: 4),
          Text('Yılda yaklaşık ${money((monthly * 12).roundToDouble())}', style: context.t.titleSmall),
        ]),
      ),
      if (active.isNotEmpty) const SectionHeader('Sıradaki ödemeler'),
      for (final x in active) SubscriptionTile(x),
      if (paused.isNotEmpty) const SectionHeader('Duraklatılanlar'),
      for (final x in paused) SubscriptionTile(x),
    ]);
  }
}
