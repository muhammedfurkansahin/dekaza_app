import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:drift/drift.dart' as drift;

part 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  final AppDatabase database;

  TransactionCubit({required this.database}) : super(TransactionInitial());

  Future<void> loadTransactions(int cardId) async {
    try {
      emit(TransactionLoading());
      final transactions = await database.getTransactionsForCard(cardId);
      emit(TransactionLoaded(transactions));
    } catch (e) {
      emit(TransactionError('İşlemler yüklenirken hata oluştu: $e'));
    }
  }

  Stream<List<dynamic>> watchTransactions(int cardId) {
    return database.watchTransactionsForCard(cardId);
  }

  Future<void> addTransaction({
    required int cardId,
    required double amount,
    required String description,
    required bool isIncome,
    DateTime? transactionDate,
  }) async {
    try {
      emit(TransactionLoading());

      final transaction = TransactionsCompanion(
        cardId: drift.Value(cardId),
        amount: drift.Value(amount),
        description: drift.Value(description),
        isIncome: drift.Value(isIncome),
        transactionDate: transactionDate != null ? drift.Value(transactionDate) : drift.Value(DateTime.now()),
      );

      await database.insertTransaction(transaction);

      // Kart bakiyesini güncelle
      await database.updateCardBalance(cardId, amount, isIncome);

      await loadTransactions(cardId);
    } catch (e) {
      emit(TransactionError('İşlem eklenirken hata oluştu: $e'));
    }
  }

  Future<void> updateTransaction({
    required int id,
    required int cardId,
    required double amount,
    required String description,
    required bool isIncome,
    required DateTime transactionDate,
    required double previousAmount,
    required bool previousIsIncome,
  }) async {
    try {
      emit(TransactionLoading());

      // Güncellenmiş işlem için Companion nesnesi oluştur
      final updatedTransactionCompanion = TransactionsCompanion(
        id: drift.Value(id),
        cardId: drift.Value(cardId),
        amount: drift.Value(amount),
        description: drift.Value(description),
        isIncome: drift.Value(isIncome),
        transactionDate: drift.Value(transactionDate),
      );

      // Önce eski işlemi geri al (bakiyeden)
      await database.updateCardBalance(cardId, previousAmount, !previousIsIncome // Tersini yap: gelir ise gider, gider ise gelir olarak işle
          );

      // Sonra yeni işlemi uygula
      await database.updateCardBalance(cardId, amount, isIncome);

      // İşlemi veritabanında güncelle
      await (database.update(database.transactions)..where((t) => t.id.equals(id))).write(updatedTransactionCompanion);

      await loadTransactions(cardId);
    } catch (e) {
      emit(TransactionError('İşlem güncellenirken hata oluştu: $e'));
    }
  }

  Future<void> deleteTransaction({required int id, required int cardId, required double amount, required bool isIncome}) async {
    try {
      emit(TransactionLoading());

      // İşlemi silmeden önce bakiyeyi düzelt
      await database.updateCardBalance(cardId, amount, !isIncome // Tersini yap: gelir ise gider, gider ise gelir olarak işle
          );

      await database.deleteTransaction(id);
      await loadTransactions(cardId);
    } catch (e) {
      emit(TransactionError('İşlem silinirken hata oluştu: $e'));
    }
  }
}
