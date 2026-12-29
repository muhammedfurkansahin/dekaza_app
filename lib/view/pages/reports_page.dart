import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../../controller/reports.dart';
import '../charts/charts.dart';
import '../widget/common.dart';
import '../widget/entry_tile.dart';

const _weekdays = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
const _weekdaysLong = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  Span span = Span.ay;
  int offset = 0;
  bool donutIncome = false;

  String _title(DateSpan p) => switch (p.span) {
        Span.hafta => '${dayMonthShort(p.start)} – ${dayMonthShort(p.end.subtract(const Duration(hours: 12)))}',
        Span.ay => monthYear(p.start),
        Span.yil => '${p.start.year}',
      };

  String _short(DateSpan p) => switch (p.span) {
        Span.hafta => '${p.start.day}.${p.start.month}',
        Span.ay => monthShort(p.start),
        Span.yil => '${p.start.year}',
      };

  @override
  Widget build(BuildContext context) {
    final s = context.watch<FinanceCubit>().state;
    final now = DateTime.now();
    final p = DateSpan.of(span, now).shift(offset);
    final prev = p.shift(-1);
    final unit = span.label.toLowerCase();
    final entries = entriesIn(s.entries, p);
    final totals = totalsOf(entries);
    final running = p.contains(now);
    // Süren dönem, öncekinin aynı gününe kadarki kısmıyla karşılaştırılır.
    final elapsed = running ? dayDiff(p.start, now) + 1 : p.days;
    final prevDaily = dailyExpense(s.entries, prev);
    final prevSame = prevDaily.take(elapsed).fold(0.0, (a, b) => a + b);
    final daily = dailyExpense(s.entries, p);
    final past = history(s.entries, p, span == Span.yil ? 4 : 6)
        .skipWhile((e) => span == Span.yil && e.$1.start != p.start && e.$2.income + e.$2.expense == 0)
        .toList();
    final donut = byCategory(entries, income: donutIncome);
    final weekday = weekdayAverage(s.entries, p, now);
    final biggest = entries.where((e) => !e.isIncome).toList()..sort((a, b) => b.amount.compareTo(a.amount));

    String? dayAxis(int i) => switch (span) {
          Span.hafta => i < 7 ? _weekdays[i] : null,
          Span.ay => i % 7 == 0 ? '${i + 1}' : null,
          Span.yil => () {
              final d = DateTime(p.start.year, 1, i + 1);
              return d.day == 1 && d.month % 3 == 1 ? monthShort(d) : null;
            }(),
        };
    DateTime dayAt(int i) => DateTime(p.start.year, p.start.month, p.start.day + i);

    // Bakiye seyri: ilk nokta dönem başlamadan önceki bakiye; sonra hafta ve ayda her gün, yılda her ay sonu.
    final before = DateTime(p.start.year, p.start.month, p.start.day - 1);
    final balanceDays = span == Span.yil
        ? [
            before,
            for (var m = 1; m <= 12; m++)
              if (DateTime(p.start.year, m).isBefore(now)) DateTime(p.start.year, m + 1, 0),
          ]
        : [before, for (var i = 0; i < elapsed; i++) dayAt(i)];
    final balances = balanceAt(s.entries, s.totalBalance, balanceDays);

    final byAccount = <int, double>{};
    for (final e in entries.where((e) => !e.isIncome)) {
      byAccount[e.cardId] = (byAccount[e.cardId] ?? 0) + e.amount;
    }
    final accountParts = byAccount.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    // Hesabın rengi sırasına değil kendisine bağlı; dönem değişince renk değişmez.
    Color colorOf(int id) => context.c.series[s.accounts.indexWhere((a) => a.id == id) % context.c.series.length];

    return Scaffold(
      appBar: AppBar(title: const Text('Grafikler')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
          child: Segmented<Span>(
            options: {for (final x in Span.values) x: x.label},
            value: span,
            onChanged: (v) => setState(() {
              span = v;
              offset = 0;
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Row(children: [
            IconButton(
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: 'Önceki $unit',
                onPressed: () => setState(() => offset--)),
            Expanded(child: Text(_title(p), textAlign: TextAlign.center, style: context.t.titleMedium)),
            IconButton(
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: 'Sonraki $unit',
                onPressed: offset < 0 ? () => setState(() => offset++) : null),
          ]),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
            Panel(
              child: Row(children: [
                for (final (label, v, color) in [
                  ('Gelir', totals.income, context.c.income),
                  ('Gider', totals.expense, context.c.expense),
                  ('Kalan', totals.net, context.c.series[0]),
                ])
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      LegendDot(color, label),
                      const SizedBox(height: 4),
                      FittedBox(child: Text(money(v.roundToDouble()), style: context.t.titleLarge)),
                    ]),
                  ),
              ]),
            ),
            if (entries.isEmpty)
              Panel(
                child: EmptyState(
                  icon: Icons.insights_rounded,
                  title: 'Bu ${unit == 'yıl' ? 'yılda' : unit == 'ay' ? 'ayda' : 'haftada'} işlem yok',
                  body: 'İşlem ekledikçe dağılım, takvim ve eğilim grafikleri burada görünür.',
                ),
              ),
            if (entries.isNotEmpty) ...[
              if (daily.any((v) => v > 0) || prevDaily.any((v) => v > 0))
                Panel(
                  title: 'Harcama temposu',
                  note: _paceNote(totals.expense, prevSame, unit),
                  child: CumulativeChart(
                    current: cumulative(daily.take(elapsed).toList()),
                    previous: prevDaily.any((v) => v > 0) ? cumulative(prevDaily) : const [],
                    limit: span == Span.ay ? s.totalBudget : null,
                    axis: dayAxis,
                    tip: (i) => span == Span.ay ? '${i + 1}. gün' : (span == Span.hafta ? _weekdaysLong[i] : dayMonth(dayAt(i))),
                    currentName: _title(p),
                    previousName: _title(prev),
                  ),
                ),
              Panel(
                title: 'Kategoriler',
                trailing: SizedBox(
                  width: 150,
                  child: Segmented<bool>(
                    options: const {false: 'Gider', true: 'Gelir'},
                    value: donutIncome,
                    onChanged: (v) => setState(() => donutIncome = v),
                  ),
                ),
                child: donut.isEmpty
                    ? Text('Bu dönemde ${donutIncome ? 'gelir' : 'gider'} yok.', style: context.t.bodyMedium)
                    : CategoryDonut(data: donut, income: donutIncome),
              ),
              if (span == Span.ay && s.budgets.isNotEmpty) _budgets(context, s, entries),
              if (daily.any((v) => v > 0))
                Panel(
                  title: switch (span) {
                    Span.hafta => 'Gün gün harcama',
                    Span.ay => 'Harcama takvimi',
                    Span.yil => 'Yılın haritası',
                  },
                  note: _peakNote(daily, dayAt),
                  child: switch (span) {
                    Span.hafta => ColumnsChart(values: daily, axis: dayAxis, tip: (i) => dayMonth(dayAt(i))),
                    Span.ay => MonthHeatmap(month: p, daily: daily, now: now),
                    Span.yil => YearHeatmap(year: p, daily: daily),
                  },
                ),
            ],
            if (past.any((e) => e.$2.income + e.$2.expense > 0)) ...[
              Panel(
                title: 'Gelir ve gider',
                note: 'Son ${past.length} $unit',
                child: IncomeExpenseChart(data: past, label: _short),
              ),
              Panel(
                title: 'Elde kalan',
                note: totals.income > 0
                    ? (totals.net >= 0
                        ? 'Gelirinin %${(totals.net / totals.income * 100).round()} kadarı elinde kaldı.'
                        : 'Gelirinden ${money(-totals.net)} fazla harcadın.')
                    : 'Gelirden gider çıkınca kalan tutar.',
                child: NetChart(data: past, label: _short),
              ),
            ],
            if (span != Span.hafta && weekday.any((v) => v > 0))
              Panel(
                title: 'Haftanın günleri',
                note: 'En çok ${_weekdaysLong[weekday.indexOf(weekday.reduce(math.max))].toLowerCase()} günleri harcıyorsun.',
                child: ColumnsChart(
                    values: weekday, axis: (i) => _weekdays[i], tip: (i) => '${_weekdaysLong[i]} ortalaması'),
              ),
            if (balances.length > 1 && s.entries.isNotEmpty)
              Panel(
                title: 'Bakiye seyri',
                note: _balanceNote(balances),
                child: BalanceChart(
                  values: balances,
                  axis: span == Span.yil ? (i) => i.isOdd ? monthShort(balanceDays[i]) : null : (i) => i == 0 ? null : dayAxis(i - 1),
                  tip: (i) => span == Span.yil ? monthYear(balanceDays[i]) : dayMonth(balanceDays[i]),
                ),
              ),
            if (accountParts.length > 1)
              Panel(
                title: 'Hesaplara göre gider',
                child: ShareBar(parts: [
                  for (final e in accountParts.take(6))
                    (s.account(e.key)?.cardName ?? '', e.value, colorOf(e.key)),
                  if (accountParts.length > 6)
                    ('Diğerleri', accountParts.skip(6).fold(0.0, (t, e) => t + e.value), context.c.muted),
                ]),
              ),
            if (biggest.isNotEmpty) ...[
              const SectionHeader('En büyük harcamalar'),
              for (final e in biggest.take(5)) EntryTile(e, accountName: s.account(e.cardId)?.cardName, showDate: true),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _budgets(BuildContext context, FinanceState s, List<Entry> entries) {
    final spent = {for (final e in byCategory(entries)) e.key: e.value};
    final total = totalsOf(entries).expense;
    final rows = s.budgets.entries.toList()
      ..sort((a, b) => a.key == totalBudgetId ? -1 : (b.key == totalBudgetId ? 1 : b.value.compareTo(a.value)));
    return Panel(
      title: 'Bütçe ve gerçekleşen',
      child: Column(children: [
        for (final b in rows)
          BudgetRow(
            name: b.key == totalBudgetId ? 'Toplam' : categoryById(b.key).name,
            spent: b.key == totalBudgetId ? total : (spent[b.key] ?? 0),
            limit: b.value,
          ),
      ]),
    );
  }

  static String? _paceNote(double now, double before, String unit) {
    if (before <= 0) return 'Karşılaştırılacak önceki $unit yok.';
    final d = ((now - before) / before * 100).round();
    if (d == 0) return 'Önceki $unit ile aynı tempodasın.';
    final of = switch (unit) { 'yıl' => 'yılın', 'ay' => 'ayın', _ => 'haftanın' };
    return 'Önceki $of aynı gününe göre %${d.abs()} daha ${d < 0 ? 'az' : 'çok'} harcadın.';
  }

  static String _peakNote(List<double> daily, DateTime Function(int) dayAt) {
    final max = daily.reduce(math.max);
    return 'En yüksek gün ${dayMonth(dayAt(daily.indexOf(max)))}, ${money(max)}.';
  }

  static String _balanceNote(List<double> b) {
    final d = b.last - b.first;
    if (d.abs() < .01) return 'Dönem başına göre değişmedi.';
    return 'Dönem başına göre ${money(d.abs())} ${d > 0 ? 'arttı' : 'azaldı'}.';
  }
}
