import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';

part 'card_state.dart';

class CardCubit extends Cubit<CardState> {
  final AppDatabase database;

  CardCubit({required this.database}) : super(CardInitial());

  Future<void> loadCards() async {
    try {
      emit(CardLoading());
      final cards = await database.getAllCards();
      emit(CardLoaded(cards));
    } catch (e) {
      emit(CardError('Kartlar yüklenirken hata oluştu: $e'));
    }
  }

  Stream<List<dynamic>> watchCards() {
    return database.watchAllCards();
  }

  Future<void> addCard({
    required String cardName,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    String? iban,
    double initialBalance = 0.0,
    Color cardColor = Colors.red,
  }) async {
    try {
      emit(CardLoading());

      final card = CardsCompanion(
        cardName: drift.Value(cardName),
        cardNumber: drift.Value(cardNumber),
        expiryDate: drift.Value(expiryDate),
        cvv: drift.Value(cvv),
        iban: iban != null ? drift.Value(iban) : const drift.Value.absent(),
        balance: drift.Value(initialBalance),
        cardColor: drift.Value(colorToInt(cardColor)),
      );

      await database.insertCardWithInitialBalance(card);
      await loadCards();
    } catch (e) {
      emit(CardError('Kart eklenirken hata oluştu: $e'));
    }
  }

  Future<void> updateCard({
    required int id,
    required String cardName,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    String? iban,
    required double balance,
    Color? cardColor,
  }) async {
    try {
      emit(CardLoading());

      final updatedCardCompanion = CardsCompanion(
        id: drift.Value(id),
        cardName: drift.Value(cardName),
        cardNumber: drift.Value(cardNumber),
        expiryDate: drift.Value(expiryDate),
        cvv: drift.Value(cvv),
        iban: iban != null ? drift.Value(iban) : const drift.Value.absent(),
        balance: drift.Value(balance),
        cardColor: cardColor != null ? drift.Value(colorToInt(cardColor)) : const drift.Value.absent(),
      );

      await (database.update(database.cards)..where((c) => c.id.equals(id))).write(updatedCardCompanion);

      await loadCards();
    } catch (e) {
      emit(CardError('Kart güncellenirken hata oluştu: $e'));
    }
  }

  Future<void> deleteCard(int id) async {
    try {
      emit(CardLoading());
      await database.deleteCard(id);
      await loadCards();
    } catch (e) {
      emit(CardError('Kart silinirken hata oluştu: $e'));
    }
  }
}
