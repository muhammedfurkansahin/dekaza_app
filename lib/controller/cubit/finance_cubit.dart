import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../database/card_database.dart';

class FinanceState extends Equatable {
  final bool ready;
  final List<Account> accounts;

  /// Yeniden eskiye sıralı.
  final List<Entry> entries;
  final List<Subscription> subscriptions;
  final Map<String, double> budgets;

  const FinanceState({
    this.ready = false,
    this.accounts = const [],
    this.entries = const [],
    this.subscriptions = const [],
    this.budgets = const {},
  });

  double get totalBalance => accounts.fold(0, (t, a) => t + a.balance);
  double? get totalBudget => budgets[totalBudgetId];

  Account? account(int id) {
    for (final a in accounts) {
      if (a.id == id) return a;
    }
    return null;
  }

  @override
  List<Object?> get props => [ready, accounts, entries, subscriptions, budgets];
}

/// Veritabanını dinler; ekranlar her değişiklikte kendiliğinden güncellenir.
class FinanceCubit extends Cubit<FinanceState> {
  final AppDatabase db;
  final _subs = <StreamSubscription>[];
  List<Account>? _accounts;
  List<Entry>? _entries;
  List<Subscription>? _subscriptions;
  List<Budget>? _budgets;

  FinanceCubit(this.db) : super(const FinanceState()) {
    _subs.addAll([
      db.watchAccounts().listen((v) => _set(() => _accounts = v)),
      db.watchEntries().listen((v) => _set(() => _entries = v)),
      db.watchSubscriptions().listen((v) => _set(() => _subscriptions = v)),
      db.watchBudgets().listen((v) => _set(() => _budgets = v)),
    ]);
  }

  void _set(void Function() change) {
    change();
    if (_accounts == null || _entries == null || _subscriptions == null || _budgets == null) return;
    emit(FinanceState(
      ready: true,
      accounts: _accounts!,
      entries: _entries!,
      subscriptions: _subscriptions!,
      budgets: {for (final b in _budgets!) b.category: b.monthlyLimit},
    ));
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
