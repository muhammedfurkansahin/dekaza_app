import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../pages/entry_page.dart';
import 'common.dart';

/// Tek işlem satırı: dokununca düzenler, sola kaydırınca siler (geri alınabilir).
class EntryTile extends StatelessWidget {
  final Entry entry;
  final String? accountName;
  final bool showDate;
  const EntryTile(this.entry, {super.key, this.accountName, this.showDate = false});

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final cat = categoryById(e.category, income: e.isIncome);
    final db = context.read<FinanceCubit>().db;
    final messenger = ScaffoldMessenger.of(context);
    final sub = [cat.name, if (accountName != null) accountName!, if (showDate) relativeDay(e.transactionDate)];
    return Dismissible(
      key: ValueKey('entry-${e.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: context.c.expense,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) async {
        await db.deleteEntry(e.id);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: const Text('İşlem silindi'),
            action: SnackBarAction(label: 'Geri al', onPressed: () => db.restoreEntry(e)),
          ));
      },
      child: InkWell(
        onTap: e.category == balanceCategoryId ? null : () => openEntryPage(context, entry: e),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(children: [
            CategoryIcon(cat),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(e.description.isEmpty ? cat.name : e.description,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 15)),
                Text(sub.join(', '), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall),
              ]),
            ),
            const SizedBox(width: 12),
            Text(money(e.isIncome ? e.amount : -e.amount, sign: true),
                style: context.t.labelLarge!.copyWith(color: e.isIncome ? context.c.income : context.c.ink)),
          ]),
        ),
      ),
    );
  }
}
