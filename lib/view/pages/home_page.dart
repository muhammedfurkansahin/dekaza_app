import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../../controller/reports.dart';
import '../../controller/schedule.dart';
import '../charts/charts.dart';
import '../sheets/plan_sheets.dart';
import '../widget/account_card.dart';
import '../widget/common.dart';
import '../widget/entry_tile.dart';
import 'account_page.dart';
import 'entries_page.dart';
import 'entry_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  final ValueChanged<int> goTo;
  const HomePage({super.key, required this.goTo});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<FinanceCubit>().state;
    final now = DateTime.now();
    final month = DateSpan.of(Span.ay, now);
    final entries = entriesIn(s.entries, month);
    final spentBy = {for (final e in byCategory(entries)) e.key: e.value};
    final limits = s.budgets.entries.where((b) => b.key != totalBudgetId).toList()
      ..sort((a, b) => ((spentBy[b.key] ?? 0) / b.value).compareTo((spentBy[a.key] ?? 0) / a.value));
    final week = dayOf(now).add(const Duration(days: 14));
    final upcoming = s.subscriptions.where((x) => x.active && !x.nextDate.isAfter(week)).take(3).toList();
    final recent = s.entries.take(6).toList();

    return ListView(padding: const EdgeInsets.only(bottom: 24), children: [
      _Hero(state: s, now: now),
      const SizedBox(height: 14),
      SizedBox(
        height: 226 / 1.586 + 4,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          for (final a in s.accounts)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: SizedBox(width: 226, child: AccountCard.of(a, onTap: () => openAccount(context, a.id))),
            ),
        ]),
      ),
      if (limits.isNotEmpty) ...[
        SectionHeader('Bütçe durumu', action: 'Tümü', onAction: () => goTo(2)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(children: [
            for (final b in limits.take(3))
              BudgetRow(
                name: categoryById(b.key).name,
                leading: CategoryIcon(categoryById(b.key)),
                spent: spentBy[b.key] ?? 0,
                limit: b.value,
                onTap: () => goTo(2),
              ),
          ]),
        ),
      ],
      if (upcoming.isNotEmpty) ...[
        SectionHeader('Yaklaşan ödemeler', action: 'Tümü', onAction: () => goTo(2)),
        for (final sub in upcoming) SubscriptionTile(sub),
      ],
      SectionHeader('Son işlemler',
          action: recent.isEmpty ? null : 'Tümü',
          onAction: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EntriesPage()))),
      if (recent.isEmpty)
        EmptyState(
          icon: Icons.receipt_long_rounded,
          title: 'Henüz işlem yok',
          body: 'İlk harcamanı ekle, grafikler kendiliğinden dolmaya başlasın.',
          action: 'Gider ekle',
          onAction: () => openEntryPage(context),
        )
      else
        for (final e in recent) EntryTile(e, accountName: s.account(e.cardId)?.cardName, showDate: true),
    ]);
  }
}

class _Hero extends StatelessWidget {
  final FinanceState state;
  final DateTime now;
  const _Hero({required this.state, required this.now});

  @override
  Widget build(BuildContext context) {
    final month = DateSpan.of(Span.ay, now);
    final daily = dailyExpense(state.entries, month);
    final totals = totalsOf(entriesIn(state.entries, month));
    final limit = state.totalBudget;
    final soft = context.t.bodyMedium!.copyWith(color: const Color(0xFFDDB6C0));
    final left = limit == null ? null : limit - totals.expense;
    final today = limit == null
        ? null
        : dailyAllowance(limit: limit, spent: totals.expense, spentToday: daily[now.day - 1], now: now);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: context.c.cherry,
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 6),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(left: 20, right: 8),
            child: Row(children: [
              Expanded(child: Text(monthYear(now), style: context.t.titleMedium!.copyWith(color: Colors.white))),
              IconButton(
                icon: const Icon(Icons.settings_rounded, color: Colors.white),
                tooltip: 'Ayarlar',
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(left == null ? 'Toplam bakiye' : (left >= 0 ? 'Bütçenden kalan' : 'Bütçeni aştın'), style: soft),
              const SizedBox(height: 2),
              FittedBox(
                child: Text(money(left?.abs() ?? state.totalBalance),
                    style: context.t.displayLarge!.copyWith(color: Colors.white)),
              ),
              const SizedBox(height: 6),
              if (today != null)
                Text(
                    today >= 1
                        ? 'Bugün ${money(today.floorToDouble())} daha harcayabilirsin.'
                        : 'Bugünkü payını kullandın.',
                    style: context.t.titleSmall!.copyWith(color: Colors.white))
              else
                InkWell(
                  onTap: () => showFormSheet(
                      context, BudgetSheet(db: context.read<FinanceCubit>().db, category: totalBudgetId)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text('Aylık bütçe belirle',
                        style: context.t.titleSmall!.copyWith(
                            color: const Color(0xFFFFB3B9),
                            decoration: TextDecoration.underline,
                            decorationColor: const Color(0xFFFFB3B9))),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          HeroLine(values: cumulative(daily).sublist(0, math.min(now.day, daily.length)), days: month.days, limit: limit),
          Container(
            color: Colors.white.withValues(alpha: .07),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Row(children: [
              for (final (label, v) in [
                ('Gelir', totals.income),
                ('Gider', totals.expense),
                if (limit != null) ('Bakiye', state.totalBalance) else ('Fark', totals.net),
              ])
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(label, style: context.t.bodySmall!.copyWith(color: const Color(0xFFDDB6C0))),
                    FittedBox(
                        child: Text(money(v.roundToDouble()),
                            style: context.t.labelLarge!.copyWith(color: Colors.white, fontSize: 16))),
                  ]),
                ),
            ]),
          ),
        ]),
      ),
    );
  }
}
