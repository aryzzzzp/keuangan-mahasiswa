import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/database_service.dart';
import '../services/finance_logic.dart';
import '../services/notification_service.dart';
import '../services/settings_service.dart';

class FinanceProvider extends ChangeNotifier {
  FinanceProvider({
    DatabaseService? database,
    SettingsService? settings,
    NotificationService? notifier,
  })  : _db = database ?? DatabaseService.instance,
        _settings = settings ?? SettingsService(),
        _notifier = notifier ?? NotificationService.instance;

  final DatabaseService _db;
  final SettingsService _settings;
  final NotificationService _notifier;

  List<TransactionModel> _all = [];
  bool _loading = true;
  String? _error;
  int _budget = 0;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTimeRange? _range;

  bool get isLoading => _loading;
  String? get error => _error;
  int get budget => _budget;
  DateTime get month => _month;
  DateTimeRange? get range => _range;

  List<TransactionModel> get visible =>
      FinanceLogic.filterByDateRange(_all, _range?.start, _range?.end);
  int get balance => FinanceLogic.balance(_all);
  List<TransactionModel> get _monthList => FinanceLogic.inMonth(_all, _month);
  int get monthIncome => FinanceLogic.totalIncome(_monthList);
  int get monthExpense => FinanceLogic.totalExpense(_monthList);
  Map<String, int> get categoryTotals =>
      FinanceLogic.expenseByCategory(_monthList);
  BudgetStatus get budgetStatus =>
      FinanceLogic.budgetStatus(spent: monthExpense, budget: _budget);

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _db.getAll();
      _budget = await _settings.getBudget();
    } catch (e) {
      _error = 'Gagal memuat data: $e';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> add(TransactionModel t) =>
      _mutate(t.date, () => _db.insert(t));

  Future<void> update(TransactionModel t) =>
      _mutate(t.date, () => _db.update(t));

  Future<void> remove(TransactionModel t) =>
      _mutate(t.date, () => _db.delete(t.id!));

  Future<void> setBudget(int value) async {
    await _settings.setBudget(value);
    _budget = value;
    notifyListeners();
  }

  void previousMonth() {
    _month = DateTime(_month.year, _month.month - 1);
    notifyListeners();
  }

  void nextMonth() {
    _month = DateTime(_month.year, _month.month + 1);
    notifyListeners();
  }

  void setRange(DateTimeRange? range) {
    _range = range;
    notifyListeners();
  }

  BudgetLevel _levelFor(DateTime month) => FinanceLogic.budgetStatus(
        spent: FinanceLogic.monthlyExpense(_all, month),
        budget: _budget,
      ).level;

  Future<void> _mutate(DateTime month, Future<dynamic> Function() action) async {
    final before = _levelFor(month);
    await action();
    _all = await _db.getAll();
    notifyListeners();
    final after = _levelFor(month);
    if (after.index > before.index) await _notify(after, month);
  }

  Future<void> _notify(BudgetLevel level, DateTime month) async {
    final spent = FinanceLogic.monthlyExpense(_all, month);
    final percent = (spent * 100 / _budget).floor();
    if (level == BudgetLevel.warning) {
      await _notifier.showBudgetAlert('Anggaran hampir habis',
          'Pengeluaran bulan ini sudah $percent% dari anggaran.');
    } else if (level == BudgetLevel.exceeded) {
      await _notifier.showBudgetAlert('Anggaran terlampaui',
          'Pengeluaran bulan ini sudah $percent% dari anggaran.');
    }
  }
}
