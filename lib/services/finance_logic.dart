import '../models/transaction_model.dart';

enum BudgetLevel { none, safe, warning, exceeded }

class BudgetStatus {
  final BudgetLevel level;
  final int spent;
  final int budget;

  const BudgetStatus(this.level, this.spent, this.budget);

  double get ratio => budget <= 0 ? 0 : spent / budget;
  int get remaining => budget - spent;
}

/// Semua aturan bisnis ada di sini sebagai fungsi Dart biasa (tanpa widget).
class FinanceLogic {
  FinanceLogic._();

  /// Peringatan muncul saat pengeluaran bulanan mencapai persentase ini.
  static const int warningPercent = 80;

  static int totalIncome(List<TransactionModel> list) => list
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  static int totalExpense(List<TransactionModel> list) => list
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  /// Saldo = total pemasukan - total pengeluaran.
  static int balance(List<TransactionModel> list) =>
      totalIncome(list) - totalExpense(list);

  static bool _sameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  static List<TransactionModel> inMonth(
          List<TransactionModel> list, DateTime month) =>
      list.where((t) => _sameMonth(t.date, month)).toList();

  static int monthlyExpense(List<TransactionModel> list, DateTime month) =>
      totalExpense(inMonth(list, month));

  /// Total pengeluaran per kategori, diurutkan dari yang terbesar.
  static Map<String, int> expenseByCategory(List<TransactionModel> list) {
    final totals = <String, int>{};
    for (final t in list) {
      if (t.type != TransactionType.expense) continue;
      totals[t.category] = (totals[t.category] ?? 0) + t.amount;
    }
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return {for (final e in entries) e.key: e.value};
  }

  /// Filter tanggal, batas awal dan akhir ikut dihitung (inklusif).
  static List<TransactionModel> filterByDateRange(
      List<TransactionModel> list, DateTime? start, DateTime? end) {
    DateTime? day(DateTime? d) =>
        d == null ? null : DateTime(d.year, d.month, d.day);
    final s = day(start);
    final e = day(end);
    return list.where((t) {
      final d = day(t.date)!;
      if (s != null && d.isBefore(s)) return false;
      if (e != null && d.isAfter(e)) return false;
      return true;
    }).toList();
  }

  /// Anggaran 0 berarti tidak diatur.
  /// Aman: di bawah 80%. Hampir terlampaui: 80% sampai 100%.
  /// Terlampaui: lebih dari 100%.
  static BudgetStatus budgetStatus({required int spent, required int budget}) {
    if (budget <= 0) return BudgetStatus(BudgetLevel.none, spent, budget);
    if (spent > budget) return BudgetStatus(BudgetLevel.exceeded, spent, budget);
    if (spent * 100 >= budget * warningPercent) {
      return BudgetStatus(BudgetLevel.warning, spent, budget);
    }
    return BudgetStatus(BudgetLevel.safe, spent, budget);
  }

  // ---------- Validasi ----------

  /// Mengubah teks seperti "25.000" menjadi 25000. Null jika bukan angka bulat.
  static int? parseAmount(String? raw) {
    if (raw == null) return null;
    final cleaned = raw.trim().replaceAll('.', '').replaceAll(' ', '');
    if (cleaned.isEmpty || cleaned.length > 12) return null;
    if (!RegExp(r'^\d+$').hasMatch(cleaned)) return null;
    return int.tryParse(cleaned);
  }

  static String? validateTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Judul wajib diisi';
    if (v.length > 50) return 'Judul maksimal 50 karakter';
    return null;
  }

  static String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) return 'Jumlah wajib diisi';
    final amount = parseAmount(value);
    if (amount == null) return 'Jumlah harus berupa angka bulat';
    if (amount <= 0) return 'Jumlah harus lebih dari 0';
    return null;
  }

  /// Anggaran boleh 0 (artinya tidak ada batas), tetapi tidak boleh negatif.
  static String? validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Isi 0 jika tidak ingin memakai anggaran';
    }
    if (parseAmount(value) == null) return 'Anggaran harus berupa angka bulat';
    return null;
  }

  // ---------- CSV ----------

  static String csvEscape(String value) {
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static String toCsv(List<TransactionModel> list) {
    final lines = <String>['Tanggal,Jenis,Kategori,Judul,Jumlah,Catatan'];
    for (final t in list) {
      lines.add([
        _fmtDate(t.date),
        t.type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran',
        csvEscape(t.category),
        csvEscape(t.title),
        t.amount.toString(),
        csvEscape(t.note),
      ].join(','));
    }
    return lines.join('\r\n');
  }
}
