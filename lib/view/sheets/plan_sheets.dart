import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../../controller/schedule.dart';
import '../widget/common.dart';

/// Aylık bütçe sınırı. Sıfır ya da boş bırakılırsa sınır kaldırılır.
class BudgetSheet extends StatefulWidget {
  final AppDatabase db;
  final String category;
  final double? limit;
  const BudgetSheet({super.key, required this.db, required this.category, this.limit});

  @override
  State<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<BudgetSheet> {
  late final field = TextEditingController(text: widget.limit == null ? '' : moneyInput(widget.limit!));

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  Future<void> _save(double? v) async {
    final nav = Navigator.of(context);
    await widget.db.saveBudget(widget.category, v);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.category == totalBudgetId;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(total ? 'Aylık toplam bütçe' : '${categoryById(widget.category).name} bütçesi', style: context.t.headlineMedium),
      const SizedBox(height: 6),
      Text(
          total
              ? 'Bir ayda en çok ne kadar harcamak istiyorsun? Özet ekranı ve widget kalan tutarı buna göre gösterir.'
              : 'Bu kategoride aylık üst sınır.',
          style: context.t.bodyMedium!.copyWith(color: context.c.muted)),
      const SizedBox(height: 18),
      TextField(
        controller: field,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [moneyFormatter],
        style: context.t.headlineMedium,
        decoration: const InputDecoration(labelText: 'Aylık sınır', suffixText: '₺'),
        onSubmitted: (v) => _save(parseMoney(v)),
      ),
      const SizedBox(height: 16),
      FilledButton(onPressed: () => _save(parseMoney(field.text)), child: const Text('Bütçeyi kaydet')),
      if (widget.limit != null)
        Center(child: TextButton(onPressed: () => _save(null), child: const Text('Bütçeyi kaldır'))),
    ]);
  }
}

class SubscriptionSheet extends StatefulWidget {
  final Subscription? subscription;
  final List<Account> accounts;
  final AppDatabase db;
  const SubscriptionSheet({super.key, this.subscription, required this.accounts, required this.db});

  @override
  State<SubscriptionSheet> createState() => _SubscriptionSheetState();
}

class _SubscriptionSheetState extends State<SubscriptionSheet> {
  final form = GlobalKey<FormState>();
  late final s = widget.subscription;
  late final name = TextEditingController(text: s?.name);
  late final amount = TextEditingController(text: s == null ? '' : moneyInput(s!.amount));
  late Period period = Period.parse(s?.period ?? 'aylik');
  late DateTime next = s?.nextDate ?? dayOf(DateTime.now());
  late int anchor = s?.anchorDay ?? next.day;
  late String category = s?.category ?? 'abonelik';
  late int? account = s?.cardId ?? widget.accounts.firstOrNull?.id;
  late bool active = s?.active ?? true;

  @override
  void dispose() {
    name.dispose();
    amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!form.currentState!.validate() || account == null) return;
    final nav = Navigator.of(context);
    // Duraklatılmış abonelik yeniden açılınca geçmiş ödemeler toplu yazılmasın.
    if (s != null && !s!.active && active) {
      final today = dayOf(DateTime.now());
      while (next.isBefore(today)) {
        next = nextOccurrence(next, period, anchor);
      }
    }
    await widget.db.saveSubscription(SubscriptionsCompanion(
      id: s == null ? const Value.absent() : Value(s!.id),
      name: Value(name.text.trim()),
      amount: Value(parseMoney(amount.text)!),
      cardId: Value(account!),
      category: Value(category),
      period: Value(period.name),
      nextDate: Value(next),
      anchorDay: Value(anchor),
      active: Value(active),
    ));
    await widget.db.processDueSubscriptions(DateTime.now());
    nav.pop();
  }

  Future<void> _delete() async {
    final ok = await confirm(context,
        title: '${s!.name} silinsin mi?', body: 'Geçmiş ödemelerin işlem listesinde kalır.', action: 'Aboneliği sil');
    if (!ok || !mounted) return;
    final nav = Navigator.of(context);
    await widget.db.deleteSubscription(s!.id);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
        key: form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(s == null ? 'Yeni abonelik' : 'Aboneliği düzenle', style: context.t.headlineMedium),
          const SizedBox(height: 18),
          TextFormField(
            controller: name,
            autofocus: s == null,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Ad', hintText: 'Ör. internet faturası'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Aboneliğe bir ad ver' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFormatter],
            decoration: const InputDecoration(labelText: 'Tutar', suffixText: '₺'),
            validator: (v) => (parseMoney(v ?? '') ?? 0) <= 0 ? 'Sıfırdan büyük bir tutar gir' : null,
          ),
          const SizedBox(height: 12),
          Segmented<Period>(
            options: {for (final p in Period.values) p: p.label},
            value: period,
            onChanged: (p) => setState(() => period = p),
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () async {
              final today = dayOf(DateTime.now());
              final d = await showDatePicker(
                context: context,
                initialDate: next,
                firstDate: next.isBefore(today) ? next : today,
                lastDate: today.add(const Duration(days: 800)),
              );
              if (d != null) {
                setState(() {
                  next = d;
                  anchor = d.day;
                });
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Sıradaki ödeme', suffixIcon: Icon(Icons.event_rounded)),
              child: Text(relativeDay(next), style: context.t.bodyLarge),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: account,
            decoration: const InputDecoration(labelText: 'Ödenen hesap'),
            items: [for (final a in widget.accounts) DropdownMenuItem(value: a.id, child: Text(a.cardName))],
            onChanged: (v) => account = v,
            validator: (v) => v == null ? 'Bir hesap seç' : null,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: category,
            decoration: const InputDecoration(labelText: 'Kategori'),
            items: [for (final x in expenseCategories) DropdownMenuItem(value: x.id, child: Text(x.name))],
            onChanged: (v) => category = v ?? category,
          ),
          if (s != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Etkin'),
              subtitle: const Text('Kapalıyken ödeme işlenmez.'),
              value: active,
              onChanged: (v) => setState(() => active = v),
            ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Aboneliği kaydet')),
          if (s != null) Center(child: TextButton(onPressed: _delete, child: const Text('Aboneliği sil'))),
        ]),
      );
}

void openSubscriptionSheet(BuildContext context, [Subscription? s]) {
  final cubit = context.read<FinanceCubit>();
  showFormSheet(context, SubscriptionSheet(subscription: s, accounts: cubit.state.accounts, db: cubit.db));
}

class SubscriptionTile extends StatelessWidget {
  final Subscription sub;
  const SubscriptionTile(this.sub, {super.key});

  @override
  Widget build(BuildContext context) {
    final period = Period.parse(sub.period);
    return InkWell(
      onTap: () => openSubscriptionSheet(context, sub),
      child: Opacity(
        opacity: sub.active ? 1 : .55,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Row(children: [
            CategoryIcon(categoryById(sub.category)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sub.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleMedium!.copyWith(fontSize: 15)),
                Text(sub.active ? relativeDay(sub.nextDate) : 'Duraklatıldı', style: context.t.bodySmall),
              ]),
            ),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(money(sub.amount), style: context.t.labelLarge),
              Text('her ${period.unit}', style: context.t.bodySmall),
            ]),
          ]),
        ),
      ),
    );
  }
}
