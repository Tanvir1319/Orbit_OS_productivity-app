import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce/hive.dart';

import '../../../../core/constants/hive_boxes.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../data/models/transaction_model.dart';

class MoneyState extends Equatable {
  const MoneyState({
    this.allTransactions = const [],
    required this.selectedDate,
    this.periodMode = 'Monthly', // 'Monthly' | 'Weekly'
    this.typeFilter = 'All',
    this.displayCurrency = '৳',
  });

  final List<TransactionModel> allTransactions;
  final DateTime selectedDate;
  final String periodMode;
  final String typeFilter;
  final String displayCurrency;

  /// Transactions scoped to the active Month or Week (Fri–Thu).
  List<TransactionModel> get periodTransactions {
    if (periodMode == 'Weekly') {
      final start = DateFormatters.startOfWeek(selectedDate);
      final end = start.add(const Duration(days: 7));
      return allTransactions.where((t) {
        final d = DateTime(t.date.year, t.date.month, t.date.day);
        return !d.isBefore(start) && d.isBefore(end);
      }).toList();
    }
    return allTransactions.where((t) {
      return t.date.year == selectedDate.year &&
          t.date.month == selectedDate.month;
    }).toList();
  }

  List<TransactionModel> get filteredTransactions {
    if (typeFilter == 'All') return periodTransactions;
    return periodTransactions.where((t) => t.type == typeFilter).toList();
  }

  double get totalIncome => periodTransactions
      .where((t) => t.type == 'Income')
      .fold(0.0, (s, t) => s + t.amount);

  double get totalExpenses => periodTransactions
      .where((t) => t.type == 'Expense')
      .fold(0.0, (s, t) => s + t.amount);

  double get savings => totalIncome - totalExpenses;

  double get loansTaken => periodTransactions
      .where((t) => t.type == 'Loan Taken')
      .fold(0.0, (s, t) => s + t.amount);

  double get loansGiven => periodTransactions
      .where((t) => t.type == 'Loan Given')
      .fold(0.0, (s, t) => s + t.amount);

  double get outstandingBalance => loansGiven - loansTaken;

  /// Category totals + representative user-chosen color for the donut chart.
  Map<String, ({double total, int colorValue})> get expensesByCategory {
    final map = <String, ({double total, int colorValue})>{};
    for (final t in periodTransactions.where((t) => t.type == 'Expense')) {
      final prev = map[t.category];
      map[t.category] = (
        total: (prev?.total ?? 0) + t.amount,
        colorValue: t.colorValue,
      );
    }
    return map;
  }

  /// Dynamic list of all types/tags including user's custom tags.
  List<String> get availableTypes {
    final set = <String>{
      'All',
      'Income',
      'Expense',
      'Loan Taken',
      'Loan Given',
      ...allTransactions.map((t) => t.type),
    };
    return set.toList();
  }

  MoneyState copyWith({
    List<TransactionModel>? allTransactions,
    DateTime? selectedDate,
    String? periodMode,
    String? typeFilter,
    String? displayCurrency,
  }) {
    return MoneyState(
      allTransactions: allTransactions ?? this.allTransactions,
      selectedDate: selectedDate ?? this.selectedDate,
      periodMode: periodMode ?? this.periodMode,
      typeFilter: typeFilter ?? this.typeFilter,
      displayCurrency: displayCurrency ?? this.displayCurrency,
    );
  }

  @override
  List<Object?> get props =>
      [allTransactions, selectedDate, periodMode, typeFilter, displayCurrency];
}

class MoneyCubit extends Cubit<MoneyState> {
  MoneyCubit() : super(MoneyState(selectedDate: DateTime.now()));

  Box<TransactionModel> get _box =>
      Hive.box<TransactionModel>(HiveBoxes.transactionsBox);

  void loadTransactions() {
    final list = _box.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    emit(state.copyWith(allTransactions: list));
  }

  Future<void> addTransaction(TransactionModel tx) async {
    await _box.put(tx.id, tx);
    loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await _box.delete(id);
    loadTransactions();
  }

  void setPeriodMode(String mode) => emit(state.copyWith(periodMode: mode));

  void shiftPeriod(int delta) {
    final d = state.selectedDate;
    final next = state.periodMode == 'Weekly'
        ? d.add(Duration(days: delta * 7))
        : DateTime(d.year, d.month + delta, 1);
    emit(state.copyWith(selectedDate: next));
  }

  void setTypeFilter(String filter) => emit(state.copyWith(typeFilter: filter));

  void setDisplayCurrency(String symbol) =>
      emit(state.copyWith(displayCurrency: symbol));
}
