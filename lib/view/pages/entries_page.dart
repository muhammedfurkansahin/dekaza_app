import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../../controller/reports.dart';
import '../../controller/schedule.dart';
import '../widget/common.dart';
import '../widget/entry_tile.dart';

enum _Kind { all, expense, income }

/// Türkçe büyük/küçük harfe duyarsız arama için.
String foldTr(String s) => s.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

class EntriesPage extends StatefulWidget {
  const EntriesPage({super.key});

  @override
  State<EntriesPage> createState() => _EntriesPageState();
}

class _EntriesPageState extends State<EntriesPage> {
  String query = '';
  _Kind kind = _Kind.all;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<FinanceCubit>().state;
    final q = foldTr(query.trim());
    final found = s.entries.where((e) {
      if (kind == _Kind.expense && e.isIncome || kind == _Kind.income && !e.isIncome) return false;
      if (q.isEmpty) return true;
      return foldTr('${e.description} ${categoryById(e.category, income: e.isIncome).name} '
              '${s.account(e.cardId)?.cardName ?? ''}')
          .contains(q);
    }).toList();

    // Gün başlıkları ve kayıtlar tek listede; uzun geçmişte de akıcı kalır.
    final rows = <Object>[];
    DateTime? last;
    for (final e in found) {
      final d = dayOf(e.transactionDate);
      if (d != last) rows.add(d);
      last = d;
      rows.add(e);
    }
    final totals = <DateTime, double>{};
    for (final e in found) {
      final t = totalsOf([e]);
      totals.update(dayOf(e.transactionDate), (v) => v + t.net, ifAbsent: () => t.net);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('İşlemler')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
          child: TextField(
            onChanged: (v) => setState(() => query = v),
            decoration: const InputDecoration(
              hintText: 'Açıklama, kategori ya da hesap ara',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
          child: Segmented<_Kind>(
            options: const {_Kind.all: 'Tümü', _Kind.expense: 'Gider', _Kind.income: 'Gelir'},
            value: kind,
            onChanged: (v) => setState(() => kind = v),
          ),
        ),
        Expanded(
          child: rows.isEmpty
              ? ListView(children: const [
                  EmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'Eşleşen işlem yok',
                      body: 'Aramayı ya da filtreyi değiştirip tekrar dene.'),
                ])
              : ListView.builder(
                  itemCount: rows.length,
                  itemBuilder: (context, i) => switch (rows[i]) {
                    final DateTime d => Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                        child: Row(children: [
                          Expanded(child: Text(relativeDay(d), style: context.t.titleSmall)),
                          Text(money(totals[d]!, sign: true), style: context.t.labelSmall),
                        ]),
                      ),
                    final Entry e => EntryTile(e, accountName: s.account(e.cardId)?.cardName),
                    _ => const SizedBox(),
                  },
                ),
        ),
      ]),
    );
  }
}
