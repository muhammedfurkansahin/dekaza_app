import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/cubit/finance_cubit.dart';
import '../../controller/cubit/settings_cubit.dart';
import '../widget/common.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsCubit>();
    final finance = context.watch<FinanceCubit>();
    final accounts = finance.state.accounts;
    final target = finance.state.account(settings.state.widgetAccount ?? -1) ?? accounts.firstOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
        Panel(
          title: 'Görünüm',
          child: Segmented<ThemeMode>(
            options: const {ThemeMode.system: 'Sistem', ThemeMode.light: 'Açık', ThemeMode.dark: 'Koyu'},
            value: settings.state.theme,
            onChanged: settings.setTheme,
          ),
        ),
        Panel(
          title: 'Ana ekran widget\'ı',
          note: 'Uygulamayı açmadan gelir ve gider ekle. Ana ekranda boş bir yere basılı tut, '
              'widget listesinden Dekaza\'yı seç.',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (target != null)
              DropdownButtonFormField<int>(
                key: ValueKey(target.id),
                initialValue: target.id,
                decoration: const InputDecoration(labelText: 'Kayıtların yazılacağı hesap'),
                items: [for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(a.cardName))],
                onChanged: (v) => v == null ? null : settings.setWidgetAccount(v),
              ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Hızlı tutarlar'),
              subtitle: Text(settings.state.presets.map((x) => money(x.toDouble())).join(', ')),
              trailing: const Icon(Icons.edit_rounded),
              onTap: () => showFormSheet(context, _PresetSheet(settings)),
            ),
          ]),
        ),
        Panel(
          title: 'Verilerin',
          note: 'Her şey yalnızca bu cihazda saklanır. Telefon değiştirirken ya da uygulamayı silmeden önce yedek al.',
          child: Column(children: [
            _Row(Icons.ios_share_rounded, 'Yedek al', () => _export(context, finance)),
            _Row(Icons.restore_rounded, 'Yedekten geri yükle', () => _import(context, finance)),
            _Row(Icons.delete_outline_rounded, 'Tüm verileri sil', () async {
              final ok = await confirm(context,
                  title: 'Tüm veriler silinsin mi?',
                  body: 'Hesaplar, işlemler, abonelikler ve bütçeler silinir. Bu geri alınamaz.',
                  action: 'Hepsini sil');
              if (!ok) return;
              await finance.db.wipe();
              if (context.mounted) toast(context, 'Tüm veriler silindi');
            }),
          ]),
        ),
      ]),
    );
  }

  static Future<void> _export(BuildContext context, FinanceCubit f) async {
    try {
      final d = DateTime.now();
      final name = 'dekaza-yedek-${d.year}-${'${d.month}'.padLeft(2, '0')}-${'${d.day}'.padLeft(2, '0')}.json';
      final file = File(p.join((await getTemporaryDirectory()).path, name));
      await file.writeAsString(jsonEncode(await f.db.exportJson()));
      if (!context.mounted) return;
      final box = context.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        // iPad'de paylaşım penceresinin çıkacağı yer
        sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & const Size(1, 1),
      ));
    } catch (_) {
      if (context.mounted) toast(context, 'Yedek oluşturulamadı. Boş alanı kontrol edip tekrar dene.');
    }
  }

  static Future<void> _import(BuildContext context, FinanceCubit f) async {
    try {
      final file = await openFile(acceptedTypeGroups: const [
        XTypeGroup(
            label: 'Dekaza yedeği',
            extensions: ['json'],
            mimeTypes: ['application/json', 'text/plain', 'application/octet-stream'],
            uniformTypeIdentifiers: ['public.json']),
      ]);
      if (file == null || !context.mounted) return;
      final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      if (!context.mounted) return;
      final ok = await confirm(context,
          title: 'Yedek geri yüklensin mi?',
          body: 'Şu anki verilerin yerine yedekteki veriler gelir.',
          action: 'Geri yükle');
      if (!ok) return;
      await f.db.importJson(json);
      if (context.mounted) toast(context, 'Yedek geri yüklendi');
    } catch (_) {
      if (context.mounted) toast(context, 'Bu dosya okunamadı. Dekaza\'dan alınmış bir yedek seç.');
    }
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Row(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon, color: context.c.expense),
        title: Text(label, style: context.t.titleMedium!.copyWith(fontSize: 15)),
        onTap: onTap,
      );
}

class _PresetSheet extends StatefulWidget {
  final SettingsCubit settings;
  const _PresetSheet(this.settings);

  @override
  State<_PresetSheet> createState() => _PresetSheetState();
}

class _PresetSheetState extends State<_PresetSheet> {
  late final fields = [for (final v in widget.settings.state.presets) TextEditingController(text: '$v')];
  String? error;

  @override
  void dispose() {
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  void _save() {
    final v = [for (final f in fields) int.tryParse(f.text) ?? 0];
    if (v.any((x) => x <= 0)) {
      setState(() => error = 'Dört tutar da sıfırdan büyük olmalı.');
      return;
    }
    widget.settings.setPresets(v..sort());
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Hızlı tutarlar', style: context.t.headlineMedium),
        const SizedBox(height: 6),
        Text('Widget\'ta seçebileceğin dört tutar.', style: context.t.bodyMedium!.copyWith(color: context.c.muted)),
        const SizedBox(height: 16),
        Row(children: [
          for (final (i, f) in fields.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: f,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(vertical: 16)),
              ),
            ),
          ],
        ]),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(error!, style: context.t.bodyMedium!.copyWith(color: context.c.expense)),
          ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _save, child: const Text('Tutarları kaydet')),
      ]);
}
