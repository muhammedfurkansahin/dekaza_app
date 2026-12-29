import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/reports.dart';
import '../charts/charts.dart';
import '../sheets/account_sheet.dart';
import '../widget/account_card.dart';
import '../widget/common.dart';
import '../widget/entry_tile.dart';
import 'entry_page.dart';

void openAccount(BuildContext context, int id) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => AccountPage(id)));

class AccountPage extends StatelessWidget {
  final int id;
  const AccountPage(this.id, {super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<FinanceCubit>();
    final a = cubit.state.account(id);
    if (a == null) return const Scaffold();
    final entries = cubit.state.entries.where((e) => e.cardId == id).toList();
    final now = DateTime.now();
    final past = history(entries, DateSpan.of(Span.ay, now), 6);

    return Scaffold(
      appBar: AppBar(title: Text(a.cardName), actions: [
        IconButton(
            icon: const Icon(Icons.edit_rounded), tooltip: 'Düzenle', onPressed: () => openAccountSheet(context, a)),
        if (cubit.state.accounts.length > 1)
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Sil',
            onPressed: () async {
              final subs = cubit.state.subscriptions.where((s) => s.cardId == id).length;
              final ok = await confirm(
                context,
                title: '${a.cardName} silinsin mi?',
                body: 'Bu hesaptaki ${entries.length} işlem${subs > 0 ? ' ve $subs abonelik' : ''} de silinir. '
                    'Bu geri alınamaz.',
                action: 'Hesabı sil',
              );
              if (!ok || !context.mounted) return;
              Navigator.pop(context);
              await cubit.db.deleteAccount(id);
            },
          ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: context.c.expense,
        foregroundColor: Colors.white,
        onPressed: () => openEntryPage(context, accountId: id),
        icon: const Icon(Icons.add_rounded),
        label: const Text('İşlem ekle'),
      ),
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: AccountCard.of(a)),
            ),
            if (a.iban != null)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                title: Text(a.iban!, style: context.t.bodyLarge),
                subtitle: const Text('IBAN'),
                trailing: IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: 'Kopyala',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: a.iban!));
                    toast(context, 'IBAN kopyalandı');
                  },
                ),
              ),
            if (past.any((p) => p.$2.income + p.$2.expense > 0))
              Panel(
                title: 'Son 6 ay',
                child: IncomeExpenseChart(data: past, label: (p) => monthShort(p.start)),
              ),
            const SectionHeader('İşlemler'),
            if (entries.isEmpty)
              const EmptyState(
                  icon: Icons.receipt_long_rounded,
                  title: 'Bu hesapta işlem yok',
                  body: 'Eklediğin gelir ve giderler burada listelenir.'),
          ]),
        ),
        SliverList.builder(
            itemCount: entries.length, itemBuilder: (_, i) => EntryTile(entries[i], showDate: true)),
        const SliverToBoxAdapter(child: SizedBox(height: 96)),
      ]),
    );
  }
}
