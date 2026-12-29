import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'cubit/finance_cubit.dart';
import 'database/card_database.dart';
import 'reports.dart';

/// Ana ekran widget'ında bekleyen, henüz veritabanına işlenmemiş kayıt.
class PendingEntry {
  final String id;
  final double amount;
  final bool isIncome;
  final DateTime date;
  const PendingEntry(this.id, this.amount, this.isIncome, this.date);
}

/// Widget'ın yazdığı kuyruk: `[{"id": "...", "k": kuruş, "in": true, "t": epochMs}]`
List<PendingEntry> parsePending(String? raw) {
  if (raw == null || raw.isEmpty) return const [];
  try {
    return [
      for (final m in jsonDecode(raw) as List)
        PendingEntry(m['id'] as String, (m['k'] as num) / 100, m['in'] as bool,
            DateTime.fromMillisecondsSinceEpoch((m['t'] as num).toInt())),
    ];
  } catch (e) {
    debugPrint('Widget kuyruğu okunamadı: $e');
    return const [];
  }
}

/// Kuyruktan işlenen kayıtları çıkarır; o sırada eklenenleri korur.
String removePending(String? raw, Set<String> done) {
  if (raw == null || raw.isEmpty) return '[]';
  try {
    return jsonEncode([for (final m in jsonDecode(raw) as List) if (!done.contains(m['id'])) m]);
  } catch (_) {
    return '[]';
  }
}

/// Uygulama ile iOS/Android widget'ları arasındaki köprü. Widget kayıtları ortak
/// alandaki kuyruğa yazar, uygulama açıldığında kuyruk veritabanına aktarılır.
class WidgetBridge {
  static const _group = 'group.com.example.dekazaApp';
  static const _pending = 'w_pending';

  static Future<void> init() async {
    try {
      await HomeWidget.setAppGroupId(_group);
    } catch (e) {
      debugPrint('Widget kullanılamıyor: $e');
    }
  }

  static Stream<Uri?> get clicks => HomeWidget.widgetClicked;
  static Future<Uri?> launchUri() => HomeWidget.initiallyLaunchedFromHomeWidget();

  static Future<void> drain(AppDatabase db, Future<int?> Function() targetAccount) async {
    try {
      final items = parsePending(await HomeWidget.getWidgetData<String>(_pending));
      if (items.isEmpty) return;
      final account = await targetAccount();
      if (account == null) return;
      for (final p in items) {
        await db.saveEntry(
          cardId: account,
          amount: p.amount,
          description: p.isIncome ? 'Hızlı gelir' : 'Hızlı gider',
          isIncome: p.isIncome,
          category: 'genel',
          date: p.date,
          externalId: 'widget:${p.id}',
        );
      }
      final latest = await HomeWidget.getWidgetData<String>(_pending);
      await HomeWidget.saveWidgetData(_pending, removePending(latest, {for (final p in items) p.id}));
    } catch (e) {
      debugPrint('Widget kayıtları aktarılamadı: $e');
    }
  }

  static Future<void> push(FinanceState s, List<int> presets) async {
    final now = DateTime.now();
    final t = totalsOf(entriesIn(s.entries, DateSpan.of(Span.ay, now)));
    final data = {
      'w_balance': _kurus(s.totalBalance),
      'w_spent': _kurus(t.expense),
      'w_budget': _kurus(s.totalBudget ?? 0),
      'w_month': '${now.year}-${now.month}',
      'w_presets': presets.join(','),
    };
    try {
      for (final e in data.entries) {
        await HomeWidget.saveWidgetData(e.key, e.value);
      }
      await HomeWidget.updateWidget(androidName: 'QuickEntryWidget', iOSName: 'QuickEntryWidget');
    } catch (e) {
      debugPrint('Widget güncellenemedi: $e');
    }
  }

  static String _kurus(double v) => (v * 100).round().toString();
}
