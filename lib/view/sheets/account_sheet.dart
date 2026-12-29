import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/database/card_database.dart';
import '../widget/account_card.dart';
import '../widget/common.dart';

void openAccountSheet(BuildContext context, [Account? account]) =>
    showFormSheet(context, AccountSheet(db: context.read<FinanceCubit>().db, account: account));

class AccountSheet extends StatefulWidget {
  final Account? account;
  final AppDatabase db;
  const AccountSheet({super.key, this.account, required this.db});

  @override
  State<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<AccountSheet> {
  final form = GlobalKey<FormState>();
  late final a = widget.account;
  late final name = TextEditingController(text: a?.cardName);
  late final number = TextEditingController(text: a == null ? '' : lastDigits(a!.cardNumber));
  late final expiry = TextEditingController(text: a?.expiryDate);
  late final iban = TextEditingController(text: a?.iban);
  late final balance = TextEditingController(text: a == null ? '' : moneyInput(a!.balance));
  late String kind = a?.kind ?? 'kart';
  late int color = a?.cardColor ?? accountColors.first.toARGB32();

  @override
  void initState() {
    super.initState();
    for (final c in [name, number, expiry, balance]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final c in [name, number, expiry, iban, balance]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!form.currentState!.validate()) return;
    final nav = Navigator.of(context);
    final digits = number.text;
    // Eski sürümde girilmiş tam numara, son 4 hane değişmediyse olduğu gibi kalır.
    final keep = a != null && lastDigits(a!.cardNumber) == digits;
    await widget.db.saveAccount(
      id: a?.id,
      name: name.text.trim(),
      kind: kind,
      number: kind == 'nakit' ? '' : (keep ? a!.cardNumber : digits),
      expiry: kind == 'kart' ? expiry.text : '',
      iban: kind == 'nakit' || iban.text.trim().isEmpty ? null : iban.text.trim(),
      color: color,
      balance: parseMoney(balance.text) ?? 0,
    );
    nav.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
        key: form,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(a == null ? 'Yeni kart veya hesap' : 'Hesabı düzenle', style: context.t.headlineMedium),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 250,
              child: AccountCard(
                name: name.text.isEmpty ? 'Hesap adı' : name.text,
                kind: kind,
                number: kind == 'nakit' ? '' : number.text,
                expiry: kind == 'kart' ? expiry.text : '',
                balance: parseMoney(balance.text) ?? 0,
                color: Color(color),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(spacing: 4, runSpacing: 4, children: [
            for (final x in {if (a != null) a!.cardColor, for (final k in accountColors) k.toARGB32()})
              Semantics(
                label: 'Kart rengi',
                button: true,
                selected: x == color,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => setState(() => color = x),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: CircleAvatar(
                      radius: 14.5,
                      backgroundColor: Color(x),
                      child: x == color ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                    ),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          Segmented<String>(
            options: const {'kart': 'Kart', 'banka': 'Banka', 'nakit': 'Nakit'},
            value: kind,
            onChanged: (v) => setState(() => kind = v),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Ad', hintText: 'Ör. maaş kartı'),
            validator: (v) => (v ?? '').trim().isEmpty ? 'Hesaba bir ad ver' : null,
          ),
          if (kind != 'nakit') ...[
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: TextFormField(
                  controller: number,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                  decoration: const InputDecoration(labelText: 'Son 4 hane'),
                  validator: (v) => v!.isNotEmpty && v.length != 4 ? '4 hane gir' : null,
                ),
              ),
              if (kind == 'kart') ...[
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: expiry,
                    keyboardType: TextInputType.number,
                    inputFormatters: [_ExpiryFormatter()],
                    decoration: const InputDecoration(labelText: 'Son kullanma', hintText: 'AA/YY'),
                    validator: (v) =>
                        v!.isNotEmpty && !RegExp(r'^(0[1-9]|1[0-2])/\d\d$').hasMatch(v) ? 'AA/YY biçiminde gir' : null,
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 12),
            TextFormField(
              controller: iban,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'IBAN (isteğe bağlı)'),
            ),
          ],
          const SizedBox(height: 12),
          TextFormField(
            controller: balance,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            inputFormatters: [signedMoneyFormatter],
            decoration: InputDecoration(
              labelText: a == null ? 'Şu anki bakiye' : 'Bakiye',
              suffixText: '₺',
              helperText: kind == 'kart' ? 'Kredi kartı borcu için başına − koy.' : null,
            ),
            validator: (v) => v!.isNotEmpty && parseMoney(v) == null ? 'Geçerli bir tutar gir' : null,
          ),
          const SizedBox(height: 18),
          FilledButton(onPressed: _save, child: const Text('Hesabı kaydet')),
        ]),
      );
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue now) {
    var d = now.text.replaceAll(RegExp(r'\D'), '');
    if (d.length > 4) d = d.substring(0, 4);
    final s = d.length > 2 ? '${d.substring(0, 2)}/${d.substring(2)}' : d;
    return TextEditingValue(text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}
