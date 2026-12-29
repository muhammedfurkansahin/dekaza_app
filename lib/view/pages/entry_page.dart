import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../widget/common.dart';

Future<void> openEntryPage(BuildContext context, {Entry? entry, bool income = false, int? accountId}) =>
    Navigator.of(context).push(entryRoute(entry: entry, income: income, accountId: accountId));

Route<void> entryRoute({Entry? entry, bool income = false, int? accountId}) => MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => EntryPage(entry: entry, income: income, accountId: accountId),
    );

/// Hızlı kayıt ekranı: tutar kendi tuş takımıyla girilir, tek zorunlu alan tutardır.
class EntryPage extends StatefulWidget {
  final Entry? entry;
  final bool income;
  final int? accountId;
  const EntryPage({super.key, this.entry, this.income = false, this.accountId});

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  late bool income = widget.entry?.isIncome ?? widget.income;
  late String amount = widget.entry == null ? '' : moneyInput(widget.entry!.amount);
  late String category = widget.entry?.category ?? (income ? 'maas' : 'gida');
  late DateTime date = widget.entry?.transactionDate ?? DateTime.now();
  late String note = widget.entry?.description ?? '';
  late int? accountId = widget.entry?.cardId ?? widget.accountId;
  bool saving = false;

  void _type(String k) {
    HapticFeedback.selectionClick();
    setState(() {
      if (k == '<') {
        if (amount.isNotEmpty) amount = amount.substring(0, amount.length - 1);
        return;
      }
      final comma = amount.indexOf(',');
      if (k == ',') {
        if (comma < 0) amount = amount.isEmpty ? '0,' : '$amount,';
      } else if (comma >= 0) {
        if (amount.length - comma <= 2) amount += k;
      } else if (amount == '0') {
        amount = k;
      } else if (amount.length < 9) {
        amount += k;
      }
    });
  }

  void _setIncome(bool v) => setState(() {
        if (income == v) return;
        income = v;
        category = v ? 'maas' : 'gida';
      });

  Future<void> _save(int account) async {
    final v = parseMoney(amount) ?? 0;
    if (v <= 0 || saving) return;
    setState(() => saving = true);
    final nav = Navigator.of(context);
    try {
      await context.read<FinanceCubit>().db.saveEntry(
            id: widget.entry?.id,
            cardId: account,
            amount: v,
            description: note.trim(),
            isIncome: income,
            category: category,
            date: date,
          );
      HapticFeedback.mediumImpact();
      nav.pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      toast(context, 'Kaydedilemedi. Tekrar dene.');
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 366)),
    );
    if (d != null) setState(() => date = DateTime(d.year, d.month, d.day, date.hour, date.minute));
  }

  Future<void> _pickAccount(List<Account> accounts) async {
    final id = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          for (final a in accounts)
            ListTile(
              leading: CircleAvatar(radius: 8, backgroundColor: Color(a.cardColor)),
              title: Text(a.cardName),
              trailing: Text(money(a.balance), style: context.t.labelLarge),
              onTap: () => Navigator.pop(context, a.id),
            ),
        ]),
      ),
    );
    if (id != null) setState(() => accountId = id);
  }

  Future<void> _editNote() async {
    final controller = TextEditingController(text: note);
    final v = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Açıklama', style: context.t.titleLarge),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(hintText: 'Ör. market alışverişi'),
          onSubmitted: (v) => Navigator.pop(context, v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Tamam')),
        ],
      ),
    );
    if (v != null && mounted) setState(() => note = v);
  }

  @override
  Widget build(BuildContext context) {
    final accounts = context.watch<FinanceCubit>().state.accounts;
    final account = accounts.where((a) => a.id == accountId).firstOrNull ?? accounts.firstOrNull;
    final color = income ? context.c.income : context.c.expense;
    final cats = income ? incomeCategories : expenseCategories;
    final valid = (parseMoney(amount) ?? 0) > 0 && account != null;

    return Scaffold(
      backgroundColor: context.c.surface,
      appBar: AppBar(
        backgroundColor: context.c.surface,
        leading: IconButton(
            icon: const Icon(Icons.close_rounded), tooltip: 'Kapat', onPressed: () => Navigator.pop(context)),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Segmented<bool>(
            options: const {false: 'Gider', true: 'Gelir'},
            value: income,
            onChanged: _setIncome,
            selectedColor: color,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FittedBox(
                  child: Text('${_pretty(amount)} ₺',
                      style: context.t.displayLarge!
                          .copyWith(fontSize: 64, color: amount.isEmpty ? context.c.muted : context.c.ink)),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
              _Chip(Icons.credit_card_rounded, account?.cardName ?? 'Hesap yok', () => _pickAccount(accounts)),
              _Chip(Icons.event_rounded, relativeDay(date), _pickDate),
              _Chip(Icons.notes_rounded, note.isEmpty ? 'Açıklama ekle' : note, _editNote),
            ]),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 64 + MediaQuery.textScalerOf(context).scale(20),
            child: ListView(
              key: ValueKey(income),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final cat in cats)
                  Semantics(
                    selected: cat.id == category,
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => setState(() => category = cat.id),
                      child: Container(
                        width: 78,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cat.id == category ? color : Colors.transparent, width: 2),
                        ),
                        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          CategoryIcon(cat, size: 40),
                          const SizedBox(height: 5),
                          Text(cat.name,
                              maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.labelSmall),
                        ]),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _Keypad(_type),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: color),
              onPressed: valid && !saving ? () => _save(account.id) : null,
              child: Text(widget.entry != null ? 'Değişikliği kaydet' : (income ? 'Gelir ekle' : 'Gider ekle')),
            ),
          ),
        ]),
      ),
    );
  }

  static String _pretty(String raw) {
    if (raw.isEmpty) return '0';
    final parts = raw.split(',');
    final whole = parts[0].replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');
    return parts.length > 1 ? '$whole,${parts[1]}' : whole;
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Chip(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Material(
          color: context.c.raised,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Icon(icon, size: 17, color: context.c.muted),
                const SizedBox(width: 7),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.labelMedium),
                ),
              ]),
            ),
          ),
        ),
      );
}

class _Keypad extends StatelessWidget {
  final ValueChanged<String> onKey;
  const _Keypad(this.onKey);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        // Kısa ekranlarda tuşlar küçülür, tutar alanı kaybolmaz.
        child: Column(children: [
          for (final row in const ['123', '456', '789', ',0<'])
            Row(children: [
              for (final k in row.split(''))
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => onKey(k),
                    child: SizedBox(
                      height: MediaQuery.sizeOf(context).height < 700 ? 46 : 56,
                      child: Center(
                        child: k == '<'
                            ? Icon(Icons.backspace_outlined, size: 22, color: context.c.ink, semanticLabel: 'Sil')
                            : Text(k, style: context.t.headlineMedium),
                      ),
                    ),
                  ),
                ),
            ]),
        ]),
      );
}
