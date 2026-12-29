import 'package:dekaza_app/controller/categories.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

void main() {
  late AppDatabase db;
  tearDown(() => db.close());

  Future<double> balance([int i = 0]) async => (await db.watchAccounts().first)[i].balance;

  test('v3 verisi korunarak yükseltilir', () async {
    final raw = sql.sqlite3.openInMemory();
    // İlk sürümün oluşturduğu şema
    raw.execute('''
      CREATE TABLE "cards" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, "card_name" TEXT NOT NULL,
        "card_number" TEXT NOT NULL, "expiry_date" TEXT NOT NULL, "cvv" TEXT NOT NULL, "iban" TEXT NULL,
        "balance" REAL NOT NULL DEFAULT 0.0, "card_color" INTEGER NOT NULL DEFAULT 4294198070,
        "created_at" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)));
      CREATE TABLE "transactions" ("id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        "card_id" INTEGER NOT NULL REFERENCES cards (id), "amount" REAL NOT NULL, "description" TEXT NOT NULL,
        "is_income" INTEGER NOT NULL DEFAULT 0 CHECK ("is_income" IN (0, 1)),
        "category" TEXT NOT NULL DEFAULT 'genel',
        "transaction_date" INTEGER NOT NULL DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)));
      INSERT INTO cards (card_name, card_number, expiry_date, cvv, balance) VALUES ('Ali', '1111222233334444', '10/28', '123', 900);
      INSERT INTO transactions (card_id, amount, description, is_income) VALUES (1, 1000, 'Başlangıç Bakiyesi', 1);
      INSERT INTO transactions (card_id, amount, description, is_income, category) VALUES (1, 100, 'Market', 0, 'gida');
      PRAGMA user_version = 3;
    ''');
    db = AppDatabase(NativeDatabase.opened(raw));
    final a = (await db.watchAccounts().first).single;
    expect((a.cardName, a.balance, a.kind, a.cardNumber), ('Ali', 900, 'kart', '1111222233334444'));
    final e = await db.watchEntries().first;
    expect(e.length, 2);
    expect(e.firstWhere((x) => x.amount == 1000).category, balanceCategoryId);
    await db.saveBudget('gida', 500);
    expect((await db.watchBudgets().first).single.monthlyLimit, 500);
  });

  group('yeni veritabanı', () {
    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureAccount();
      await db.ensureAccount();
    });

    Future<void> add(double amount, {bool income = false, String? ext, int? id, int card = 1}) => db.saveEntry(
        id: id,
        cardId: card,
        amount: amount,
        description: 'x',
        isIncome: income,
        category: 'genel',
        date: DateTime(2026, 1, 1),
        externalId: ext);

    test('ekleme, düzenleme, silme ve geri alma bakiyeyi doğru tutar', () async {
      expect((await db.watchAccounts().first).length, 1);
      await add(100, income: true);
      await add(30);
      expect(await balance(), 70);
      final e = (await db.watchEntries().first).firstWhere((x) => !x.isIncome);
      await add(50, id: e.id, income: true);
      expect(await balance(), 150);
      final edited = (await db.watchEntries().first).firstWhere((x) => x.id == e.id);
      await db.deleteEntry(e.id);
      expect(await balance(), 100);
      await db.deleteEntry(e.id);
      expect(await balance(), 100);
      await db.restoreEntry(edited);
      expect(await balance(), 150);
    });

    test('işlem başka hesaba taşınınca iki bakiye de düzelir', () async {
      await db.saveAccount(name: 'B', kind: 'banka', number: '', expiry: '', color: 1, balance: 500);
      await add(100);
      final e = (await db.watchEntries().first).firstWhere((x) => x.cardId == 1);
      await add(100, id: e.id, card: 2);
      expect(await balance(0), 0);
      expect(await balance(1), 400);
    });

    test('aynı widget kaydı iki kez işlenmez', () async {
      await add(10, ext: 'widget:a');
      await add(10, ext: 'widget:a');
      expect(await balance(), -10);
    });

    test('kaçırılan abonelik ödemeleri bir kez işlenir', () async {
      await db.saveSubscription(SubscriptionsCompanion.insert(
          name: 'Müzik', amount: 60, cardId: 1, nextDate: DateTime(2026, 1, 31), anchorDay: 31));
      expect(await db.processDueSubscriptions(DateTime(2026, 3, 31, 9)), 3);
      expect(await db.processDueSubscriptions(DateTime(2026, 3, 31, 10)), 0);
      expect(await balance(), -180);
      expect((await db.watchSubscriptions().first).single.nextDate, DateTime(2026, 4, 30));
      await (db.update(db.subscriptions)).write(const SubscriptionsCompanion(active: Value(false)));
      expect(await db.processDueSubscriptions(DateTime(2027)), 0);
    });

    test('bakiye düzenlemesi düzeltme kaydı oluşturur', () async {
      await db.saveAccount(id: 1, name: 'Nakit', kind: 'nakit', number: '', expiry: '', color: 1, balance: -250);
      expect(await balance(), -250);
      expect((await db.watchEntries().first).single.category, balanceCategoryId);
    });

    test('hesap silinince bağlı kayıtlar da silinir', () async {
      await add(10);
      await db.deleteAccount(1);
      expect(await db.watchEntries().first, isEmpty);
    });

    test('yedek geri yüklenir, bozuk yedek veriye dokunmaz', () async {
      await add(10);
      await db.saveBudget(totalBudgetId, 900);
      final backup = await db.exportJson();
      await db.wipe();
      expect(await db.watchEntries().first, isEmpty);
      await db.importJson(backup);
      expect(await balance(), -10);
      expect((await db.watchBudgets().first).single.monthlyLimit, 900);
      await expectLater(db.importJson({'app': 'dekaza', 'version': 1, 'cards': [{}]}), throwsA(anything));
      expect(await balance(), -10);
    });
  });
}
