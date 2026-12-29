import 'dart:convert';
import 'dart:math';

import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:dekaza_app/controller/schedule.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Testlerde kutucuk yerine gerçek yazı tipleri çizilsin.
Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final f in manifest) {
    final loader = FontLoader(f['family'] as String);
    for (final a in f['fonts'] as List) {
      loader.addFont(rootBundle.load(a['asset'] as String));
    }
    await loader.load();
  }
}

/// home_widget eklentisinin yerine [store] haritasını koyar.
void mockPlugins(Map<String, Object?> store) {
  final m = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  m.setMockMethodCallHandler(const MethodChannel('home_widget/updates'), (_) async => null);
  m.setMockMethodCallHandler(const MethodChannel('home_widget'), (call) async {
    final args = call.arguments;
    switch (call.method) {
      case 'getWidgetData':
        return store[args['id']];
      case 'saveWidgetData':
        store[args['id'] as String] = args['data'];
        return true;
    }
    return null;
  });
}

/// Bir yıllık inandırıcı örnek veri; her çalıştırmada aynı.
Future<void> seedDemo(AppDatabase db, DateTime now) async {
  final r = Random(7);
  await db.ensureAccount();
  await db.saveAccount(name: 'Maaş hesabı', kind: 'banka', number: '4821', expiry: '', iban: 'TR00 0000 0000 0000 0000 0000 00', color: 0xFF1F5FB0, balance: -160000);
  await db.saveAccount(name: 'Kredi kartı', kind: 'kart', number: '7306', expiry: '09/29', color: 0xFFD62E3C, balance: 0);
  // Açılış bakiyeleri geçmişte kalsın; kart borcu ve nakit yıl sonunda makul görünsün.
  await db.saveAccount(id: 1, name: 'Nakit', kind: 'nakit', number: '', expiry: '', color: 0xFF6B2135, balance: 11900);
  await db.saveAccount(id: 3, name: 'Kredi kartı', kind: 'kart', number: '7306', expiry: '09/29', color: 0xFFD62E3C, balance: 162000);
  await db.update(db.transactions).write(TransactionsCompanion(transactionDate: Value(DateTime(now.year - 1, now.month - 1))));
  Future<void> add(int card, double a, String d, String c, DateTime t, [bool inc = false]) => t.isAfter(now)
      ? Future.value()
      : db.saveEntry(cardId: card, amount: a, description: d, isIncome: inc, category: c, date: t);
  const spend = [
    ('Market', 'gida', 350, 900, 9), ('Kahve', 'gida', 90, 160, 7), ('Toplu taşıma', 'ulasim', 40, 120, 9), //
    ('Akşam yemeği', 'gida', 450, 1100, 4), ('Eczane', 'saglik', 150, 600, 1), ('Kıyafet', 'alisveris', 700, 2400, 2),
    ('Sinema', 'eglence', 250, 500, 2), ('Kitap', 'egitim', 150, 450, 2), ('Taksi', 'ulasim', 150, 380, 3),
  ];
  for (var back = 11; back >= 0; back--) {
    final m = DateTime(now.year, now.month - back);
    final days = daysInMonth(m.year, m.month);
    await add(2, 52000, 'Maaş', 'maas', DateTime(m.year, m.month, 1, 9), true);
    if (back % 3 == 0) await add(2, 6500, 'Serbest iş', 'ek_gelir', DateTime(m.year, m.month, 12, 15), true);
    await add(2, 17500, 'Kira', 'ev', DateTime(m.year, m.month, 3, 10));
    await add(2, 900.0 + r.nextInt(900), 'Elektrik ve su', 'fatura', DateTime(m.year, m.month, 9, 11));
    for (final (d, c, lo, hi, n) in spend) {
      for (var i = 0; i < n; i++) {
        await add(d == 'Kahve' ? 1 : 3, (lo + r.nextInt(hi - lo)).toDouble(), d, c,
            DateTime(m.year, m.month, 1 + r.nextInt(days), 8 + r.nextInt(12)));
      }
    }
  }
  final today = dayOf(now);
  for (final (n, a, p, d, c) in [
    ('Müzik üyeliği', 69.99, 'aylik', 2, 'abonelik'), ('Ev interneti', 649.0, 'aylik', 6, 'fatura'), //
    ('Spor salonu', 1450.0, 'aylik', 11, 'saglik'), ('Bulut depolama', 1199.0, 'yillik', 40, 'abonelik'),
  ]) {
    final next = today.add(Duration(days: d));
    await db.saveSubscription(SubscriptionsCompanion.insert(
        name: n, amount: a, cardId: 3, nextDate: next, anchorDay: next.day)
      .copyWith(period: Value(p), category: Value(c)));
  }
  for (final (c, l) in [(totalBudgetId, 46000.0), ('gida', 13000.0), ('ulasim', 2600.0), ('alisveris', 2500.0), ('eglence', 1200.0)]) {
    await db.saveBudget(c, l);
  }
}
