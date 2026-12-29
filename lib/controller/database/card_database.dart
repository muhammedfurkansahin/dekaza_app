import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../categories.dart';
import '../schedule.dart';

part 'card_database.g.dart';

@DataClassName('Account')
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardName => text()();

  /// Yeni kartlarda yalnızca son 4 hane tutulur.
  TextColumn get cardNumber => text()();
  TextColumn get expiryDate => text()();

  /// Eski sürümden kalan sütun. Artık CVV sorulmuyor ve yazılmıyor.
  TextColumn get cvv => text()();
  TextColumn get iban => text().nullable()();
  RealColumn get balance => real().withDefault(const Constant(0.0))();
  IntColumn get cardColor => integer().withDefault(const Constant(0xFFF44336))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// 'kart', 'banka' ya da 'nakit'
  TextColumn get kind => text().withDefault(const Constant('kart'))();
}

@DataClassName('Entry')
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  BoolColumn get isIncome => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().withDefault(const Constant('genel'))();
  DateTimeColumn get transactionDate => dateTime().withDefault(currentDateAndTime)();

  /// Widget veya abonelikten gelen kaydın iki kez işlenmesini önler.
  TextColumn get externalId => text().nullable()();
  IntColumn get subscriptionId => integer().nullable()();
}

@DataClassName('Subscription')
class Subscriptions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  RealColumn get amount => real()();
  IntColumn get cardId => integer().references(Cards, #id)();
  TextColumn get category => text().withDefault(const Constant('abonelik'))();
  TextColumn get period => text().withDefault(const Constant('aylik'))();
  DateTimeColumn get nextDate => dateTime()();
  IntColumn get anchorDay => integer()();
  BoolColumn get active => boolean().withDefault(const Constant(true))();
}

@DataClassName('Budget')
class Budgets extends Table {
  /// Kategori kimliği ya da toplam bütçe için [totalBudgetId].
  TextColumn get category => text()();
  RealColumn get monthlyLimit => real()();

  @override
  Set<Column> get primaryKey => {category};
}

const totalBudgetId = 'toplam';

@DriftDatabase(tables: [Cards, Transactions, Subscriptions, Budgets])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 3) {
            // v1/v2 şemaları v3 ile uyumsuzdu; o sürümler zaten sıfırlanıyordu.
            await m.deleteTable('transactions');
            await m.deleteTable('cards');
            await m.createAll();
            return;
          }
          if (from < 4) {
            await m.addColumn(cards, cards.kind);
            await m.addColumn(transactions, transactions.externalId);
            await m.addColumn(transactions, transactions.subscriptionId);
            await m.createTable(subscriptions);
            await m.createTable(budgets);
            // Başlangıç bakiyeleri gelir grafiklerini şişirmesin.
            await customStatement(
              "UPDATE transactions SET category = '$balanceCategoryId' "
              "WHERE description = 'Başlangıç Bakiyesi' AND category = 'genel' AND is_income = 1",
            );
          }
        },
      );

  Stream<List<Account>> watchAccounts() => (select(cards)..orderBy([(t) => OrderingTerm(expression: t.id)])).watch();

  Stream<List<Entry>> watchEntries() => (select(transactions)
        ..orderBy([
          (t) => OrderingTerm.desc(t.transactionDate),
          (t) => OrderingTerm.desc(t.id),
        ]))
      .watch();

  Stream<List<Subscription>> watchSubscriptions() =>
      (select(subscriptions)..orderBy([(t) => OrderingTerm(expression: t.nextDate)])).watch();

  Stream<List<Budget>> watchBudgets() => select(budgets).watch();

  /// Uygulama ilk açıldığında ve widget'tan kayıt geldiğinde en az bir hesap olmalı.
  Future<void> ensureAccount() => transaction(() async {
        final any = await (select(cards)..limit(1)).getSingleOrNull();
        if (any == null) {
          await into(cards).insert(CardsCompanion.insert(
            cardName: 'Nakit',
            cardNumber: '',
            expiryDate: '',
            cvv: '',
            kind: const Value('nakit'),
            cardColor: const Value(0xFF6B2135),
          ));
        }
      });

  Future<void> _shiftBalance(int cardId, double delta) => customUpdate(
        'UPDATE cards SET balance = balance + ? WHERE id = ?',
        variables: [Variable(delta), Variable(cardId)],
        updates: {cards},
      );

  static double _signed(double amount, bool income) => income ? amount : -amount;

  /// Kaydı ekler (veya [id] verilirse günceller) ve ilgili bakiyeleri düzeltir.
  /// [externalId] daha önce işlendiyse hiçbir şey yapmaz.
  Future<void> saveEntry({
    int? id,
    required int cardId,
    required double amount,
    required String description,
    required bool isIncome,
    required String category,
    required DateTime date,
    String? externalId,
    int? subscriptionId,
  }) =>
      transaction(() async {
        if (externalId != null) {
          final seen = await (select(transactions)
                ..where((t) => t.externalId.equals(externalId))
                ..limit(1))
              .getSingleOrNull();
          if (seen != null) return;
        }
        final row = TransactionsCompanion(
          cardId: Value(cardId),
          amount: Value(amount),
          description: Value(description),
          isIncome: Value(isIncome),
          category: Value(category),
          transactionDate: Value(date),
        );
        if (id == null) {
          await into(transactions).insert(row.copyWith(
            externalId: Value(externalId),
            subscriptionId: Value(subscriptionId),
          ));
        } else {
          final old = await (select(transactions)..where((t) => t.id.equals(id))).getSingle();
          await _shiftBalance(old.cardId, -_signed(old.amount, old.isIncome));
          await (update(transactions)..where((t) => t.id.equals(id))).write(row);
        }
        await _shiftBalance(cardId, _signed(amount, isIncome));
      });

  Future<void> deleteEntry(int id) => transaction(() async {
        final old = await (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();
        if (old == null) return;
        await (delete(transactions)..where((t) => t.id.equals(id))).go();
        await _shiftBalance(old.cardId, -_signed(old.amount, old.isIncome));
      });

  /// Silinen kaydı geri getirir.
  Future<void> restoreEntry(Entry e) => transaction(() async {
        await into(transactions).insert(e);
        await _shiftBalance(e.cardId, _signed(e.amount, e.isIncome));
      });

  /// Hesabı kaydeder. Bakiye farkı, geçmişle tutarlı kalsın diye düzeltme kaydı olarak yazılır.
  Future<void> saveAccount({
    int? id,
    required String name,
    required String kind,
    required String number,
    required String expiry,
    String? iban,
    required int color,
    required double balance,
  }) =>
      transaction(() async {
        final row = CardsCompanion(
          cardName: Value(name),
          kind: Value(kind),
          cardNumber: Value(number),
          expiryDate: Value(expiry),
          cvv: const Value(''),
          iban: Value(iban),
          cardColor: Value(color),
        );
        var accountId = id;
        var current = 0.0;
        if (accountId == null) {
          accountId = await into(cards).insert(row);
        } else {
          current = (await (select(cards)..where((t) => t.id.equals(id!))).getSingle()).balance;
          await (update(cards)..where((t) => t.id.equals(id!))).write(row);
        }
        final diff = balance - current;
        if (diff.abs() >= 0.005) {
          await saveEntry(
            cardId: accountId,
            amount: diff.abs(),
            description: id == null ? 'Başlangıç bakiyesi' : 'Bakiye düzeltmesi',
            isIncome: diff > 0,
            category: balanceCategoryId,
            date: DateTime.now(),
          );
        }
      });

  /// Hesabı, işlemlerini ve ona bağlı abonelikleri siler.
  Future<void> deleteAccount(int id) => transaction(() async {
        await (delete(subscriptions)..where((t) => t.cardId.equals(id))).go();
        await (delete(transactions)..where((t) => t.cardId.equals(id))).go();
        await (delete(cards)..where((t) => t.id.equals(id))).go();
      });

  Future<void> saveSubscription(SubscriptionsCompanion s) => into(subscriptions).insertOnConflictUpdate(s);

  Future<void> deleteSubscription(int id) => (delete(subscriptions)..where((t) => t.id.equals(id))).go();

  /// Günü gelen (ve uygulama kapalıyken kaçırılan) abonelik ödemelerini gider olarak işler.
  Future<int> processDueSubscriptions(DateTime now) => transaction(() async {
        final today = dayOf(now);
        final due = await (select(subscriptions)
              ..where((t) => t.active.equals(true) & t.nextDate.isSmallerOrEqualValue(today)))
            .get();
        var posted = 0;
        for (final s in due) {
          var date = dayOf(s.nextDate);
          while (!date.isAfter(today)) {
            await saveEntry(
              cardId: s.cardId,
              amount: s.amount,
              description: s.name,
              isIncome: false,
              category: s.category,
              date: date,
              externalId: 'sub:${s.id}:${date.year}-${date.month}-${date.day}',
              subscriptionId: s.id,
            );
            posted++;
            date = nextOccurrence(date, Period.parse(s.period), s.anchorDay);
          }
          await (update(subscriptions)..where((t) => t.id.equals(s.id)))
              .write(SubscriptionsCompanion(nextDate: Value(date)));
        }
        return posted;
      });

  Future<void> saveBudget(String category, double? limit) async {
    if (limit == null || limit <= 0) {
      await (delete(budgets)..where((t) => t.category.equals(category))).go();
    } else {
      await into(budgets).insertOnConflictUpdate(Budget(category: category, monthlyLimit: limit));
    }
  }

  static const _backupVersion = 1;

  Future<Map<String, dynamic>> exportJson() => transaction(() async => {
        'app': 'dekaza',
        'version': _backupVersion,
        'cards': [for (final r in await select(cards).get()) r.toJson()],
        'transactions': [for (final r in await select(transactions).get()) r.toJson()],
        'subscriptions': [for (final r in await select(subscriptions).get()) r.toJson()],
        'budgets': [for (final r in await select(budgets).get()) r.toJson()],
      });

  /// Tüm verinin yerine yedeği koyar. Yedek bozuksa hiçbir şey değişmez.
  Future<void> importJson(Map<String, dynamic> json) async {
    if (json['app'] != 'dekaza' || json['version'] != _backupVersion) {
      throw const FormatException('Bu dosya bir Dekaza yedeği değil.');
    }
    List<T> rows<T>(String key, T Function(Map<String, dynamic>) f) =>
        [for (final r in json[key] as List) f((r as Map).cast<String, dynamic>())];
    final a = rows('cards', Account.fromJson);
    final t = rows('transactions', Entry.fromJson);
    final s = rows('subscriptions', Subscription.fromJson);
    final b = rows('budgets', Budget.fromJson);
    await transaction(() async {
      await _clear();
      await batch((x) {
        x.insertAll(cards, a);
        x.insertAll(transactions, t);
        x.insertAll(subscriptions, s);
        x.insertAll(budgets, b);
      });
    });
    await ensureAccount();
  }

  Future<void> _clear() async {
    await delete(subscriptions).go();
    await delete(transactions).go();
    await delete(budgets).go();
    await delete(cards).go();
  }

  Future<void> wipe() async {
    await transaction(_clear);
    await ensureAccount();
  }
}

LazyDatabase _openConnection() => LazyDatabase(() async {
      final dir = await getApplicationDocumentsDirectory();
      return NativeDatabase.createInBackground(File(p.join(dir.path, 'cards.sqlite')));
    });
