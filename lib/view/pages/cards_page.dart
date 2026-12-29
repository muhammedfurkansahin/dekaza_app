import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../sheets/account_sheet.dart';
import '../widget/account_card.dart';
import 'account_page.dart';

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<FinanceCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Kartlar'), actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton(onPressed: () => openAccountSheet(context), child: const Text('Kart ekle')),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 24), children: [
        Text('Toplam ${money(s.totalBalance)}', style: context.t.bodyLarge!.copyWith(color: context.c.muted)),
        const SizedBox(height: 16),
        for (final a in s.accounts)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AccountCard.of(a, onTap: () => openAccount(context, a.id)),
              ),
            ),
          ),
      ]),
    );
  }
}
