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
    String category = 'genel',
    DateTime? transactionDate,
  }) async {
    try {
      emit(TransactionLoading());

      final transaction = TransactionsCompanion(
        cardId: drift.Value(cardId),
        amount: drift.Value(amount),
        description: drift.Value(description),
        isIncome: drift.Value(isIncome),
        category: drift.Value(category),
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
    String category = 'genel',
    required DateTime transactionDate,
    required double previousAmount,
    required bool previousIsIncome,
  }) async {
    try {
      emit(TransactionLoading());

      // Önceki işlemi geri al (kart bakiyesini düzelt)
      if (previousIsIncome) {
        await database.updateCardBalance(cardId, previousAmount, false);
      } else {
        await database.updateCardBalance(cardId, previousAmount, true);
      }

      // Yeni işlemi uygula
      final transaction = Transaction(
        id: id,
        cardId: cardId,
        amount: amount,
        description: description,
        isIncome: isIncome,
        category: category,
        transactionDate: transactionDate,
      );

      await database.updateTransaction(transaction);

      // Kart bakiyesini yeni işleme göre güncelle
      await database.updateCardBalance(cardId, amount, isIncome);

      await loadTransactions(cardId);
    } catch (e) {
      emit(TransactionError('İşlem güncellenirken hata oluştu: $e'));
    }
  }

  Future<void> deleteTransaction({
    required int id,
    required int cardId,
    required double amount,
    required bool isIncome,
  }) async {
    try {
      emit(TransactionLoading());

      // İşlem silindiğinde bakiyeyi güncelle (tersine işlem yap)
      if (isIncome) {
        await database.updateCardBalance(cardId, amount, false);
      } else {
        await database.updateCardBalance(cardId, amount, true);
      }

      await database.deleteTransaction(id);
      await loadTransactions(cardId);
    } catch (e) {
      emit(TransactionError('İşlem silinirken hata oluştu: $e'));
    }
  }
}
