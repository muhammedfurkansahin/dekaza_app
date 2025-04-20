import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:flutter/material.dart' hide Table;

part 'card_database.g.dart';

// Kategori enumu
enum TransactionCategory { genel, gida, saglik, ulasim, alisveris, fatura, egitim, eglence, diger }

// Kategori adlarını Türkçe olarak almak için yardımcı fonksiyon
String getCategoryName(TransactionCategory category) {
  switch (category) {
    case TransactionCategory.genel:
      return 'Genel';
    case TransactionCategory.gida:
      return 'Gıda';
    case TransactionCategory.saglik:
      return 'Sağlık';
    case TransactionCategory.ulasim:
      return 'Ulaşım';
    case TransactionCategory.alisveris:
      return 'Alışveriş';
    case TransactionCategory.fatura:
      return 'Fatura';
    case TransactionCategory.egitim:
      return 'Eğitim';
    case TransactionCategory.eglence:
      return 'Eğlence';
    case TransactionCategory.diger:
      return 'Diğer';
  }
}

// Kategori enumu için veritabanı konvertörü
class CategoryConverter extends TypeConverter<TransactionCategory, String> {
  const CategoryConverter();

  @override
  TransactionCategory fromSql(String fromDb) {
    return TransactionCategory.values.firstWhere(
      (e) => e.toString() == 'TransactionCategory.$fromDb',
      orElse: () => TransactionCategory.genel,
    );
  }

  @override
  String toSql(TransactionCategory value) {
    return value.toString().split('.').last;
  }
}

// Renk veritabanında saklamak için yardımcı fonksiyonlar
int colorToInt(Color color) {
  return color.value;
}

Color intToColor(int value) {
  return Color(value);
}

// Tablo tanımlamaları
class Cards extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get cardName => text()();
  TextColumn get cardNumber => text()();
  TextColumn get expiryDate => text()();
  TextColumn get cvv => text()();
  TextColumn get iban => text().nullable()();
  RealColumn get balance => real().withDefault(const Constant(0.0))();
  IntColumn get cardColor => integer().withDefault(Constant(Colors.red.value))(); // Varsayılan kırmızı
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get cardId => integer().references(Cards, #id)();
  RealColumn get amount => real()();
  TextColumn get description => text()();
  BoolColumn get isIncome => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().withDefault(const Constant('genel'))();
  DateTimeColumn get transactionDate => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [Cards, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) => m.createAll(),
        onUpgrade: (Migrator m, int from, int to) async {
          // Veritabanını tamamen yeniden oluştur
          await m.deleteTable('cards');
          await m.deleteTable('transactions');
          await m.createAll();
        },
      );

  // Card işlemleri
  Future<List<Card>> getAllCards() async {
    try {
      return await select(cards).get();
    } catch (e) {
      debugPrint('Kartlar alınırken hata: $e');
      return [];
    }
  }

  Stream<List<Card>> watchAllCards() {
    try {
      return select(cards).watch();
    } catch (e) {
      debugPrint('Kartlar izlenirken hata: $e');
      return Stream.value([]);
    }
  }

  Future<Card> getCardById(int id) async {
    try {
      return await (select(cards)..where((tbl) => tbl.id.equals(id))).getSingle();
    } catch (e) {
      debugPrint('Kart alınırken hata: $e');
      throw Exception('Kart bulunamadı: $e');
    }
  }

  Future<int> insertCard(CardsCompanion card) async {
    try {
      return await into(cards).insert(card);
    } catch (e) {
      debugPrint('Kart eklenirken hata: $e');
      throw Exception('Kart eklenirken hata oluştu: $e');
    }
  }

  // Kart ekleyip başlangıç bakiyesi için işlem oluşturan fonksiyon
  Future<int> insertCardWithInitialBalance(CardsCompanion card) async {
    try {
      return await transaction(() async {
        // Önce kartı ekle
        final cardId = await into(cards).insert(card);

        // Eğer başlangıç bakiyesi 0'dan büyükse, bir gelir işlemi ekle
        final initialBalance = card.balance.value;
        if (initialBalance > 0) {
          final transaction = TransactionsCompanion(
            cardId: Value(cardId),
            amount: Value(initialBalance),
            description: const Value('Başlangıç Bakiyesi'),
            isIncome: const Value(true),
            category: const Value('genel'), // Başlangıç bakiyesi için genel kategorisi kullan
            transactionDate: Value(DateTime.now()),
          );

          await into(transactions).insert(transaction);
        }

        return cardId;
      });
    } catch (e) {
      debugPrint('Kart ve bakiye eklenirken hata: $e');
      throw Exception('Kart ve bakiye eklenirken hata oluştu: $e');
    }
  }

  Future<bool> updateCard(Card card) async {
    try {
      return await update(cards).replace(card);
    } catch (e) {
      debugPrint('Kart güncellenirken hata: $e');
      return false;
    }
  }

  Future<int> deleteCard(int id) async {
    try {
      return await (delete(cards)..where((tbl) => tbl.id.equals(id))).go();
    } catch (e) {
      debugPrint('Kart silinirken hata: $e');
      return 0;
    }
  }

  // Transaction işlemleri
  Future<List<Transaction>> getTransactionsForCard(int cardId) async {
    try {
      return await (select(transactions)..where((tbl) => tbl.cardId.equals(cardId))).get();
    } catch (e) {
      debugPrint('İşlemler alınırken hata: $e');
      return [];
    }
  }

  Stream<List<Transaction>> watchTransactionsForCard(int cardId) {
    try {
      return (select(transactions)..where((tbl) => tbl.cardId.equals(cardId))).watch();
    } catch (e) {
      debugPrint('İşlemler izlenirken hata: $e');
      return Stream.value([]);
    }
  }

  Future<int> insertTransaction(TransactionsCompanion transaction) async {
    try {
      return await into(transactions).insert(transaction);
    } catch (e) {
      debugPrint('İşlem eklenirken hata: $e');
      throw Exception('İşlem eklenirken hata oluştu: $e');
    }
  }

  Future<bool> updateTransaction(Transaction transaction) async {
    try {
      return await update(transactions).replace(transaction);
    } catch (e) {
      debugPrint('İşlem güncellenirken hata: $e');
      return false;
    }
  }

  Future<int> deleteTransaction(int id) async {
    try {
      return await (delete(transactions)..where((tbl) => tbl.id.equals(id))).go();
    } catch (e) {
      debugPrint('İşlem silinirken hata: $e');
      return 0;
    }
  }

  // Kart bakiyesini güncelle
  Future<void> updateCardBalance(int cardId, double amount, bool isIncome) async {
    try {
      await transaction(() async {
        final card = await getCardById(cardId);
        double newBalance = card.balance;

        if (isIncome) {
          newBalance += amount;
        } else {
          newBalance -= amount;
        }

        await updateCard(card.copyWith(balance: newBalance));
      });
    } catch (e) {
      debugPrint('Bakiye güncellenirken hata: $e');
    }
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    try {
      Directory directory;
      try {
        // Mobil cihazlarda
        directory = await getApplicationDocumentsDirectory();
      } catch (e) {
        debugPrint('Belge dizini alınamadı: $e');
        // Belge dizini alınamazsa geçici dizin kullan
        directory = await getTemporaryDirectory();
      }

      final dbPath = p.join(directory.path, 'cards.sqlite');
      debugPrint('Veritabanı yolu: $dbPath');

      return NativeDatabase(File(dbPath));
    } catch (e) {
      debugPrint('Veritabanı bağlantısı açılamadı: $e');
      // Son çare: In-memory veritabanı kullan
      return NativeDatabase.memory();
    }
  });
}
