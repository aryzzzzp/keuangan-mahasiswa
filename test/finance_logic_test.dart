import 'package:flutter_test/flutter_test.dart';
import 'package:keuangan_mahasiswa/models/transaction_model.dart';
import 'package:keuangan_mahasiswa/services/finance_logic.dart';

TransactionModel tx(
  int amount,
  TransactionType type, {
  String category = 'Makan',
  DateTime? date,
  String title = 'Tes',
  String note = '',
}) =>
    TransactionModel(
      title: title,
      amount: amount,
      type: type,
      category: category,
      date: date ?? DateTime(2026, 12, 10),
      note: note,
    );

void main() {
  group('Saldo dan total', () {
    final list = [
      tx(1000000, TransactionType.income, category: 'Uang Saku'),
      tx(250000, TransactionType.expense),
      tx(50000, TransactionType.expense, category: 'Transport'),
    ];

    test('saldo = pemasukan - pengeluaran', () {
      expect(FinanceLogic.totalIncome(list), 1000000);
      expect(FinanceLogic.totalExpense(list), 300000);
      expect(FinanceLogic.balance(list), 700000);
    });

    test('pengeluaran bulanan hanya menghitung bulan yang dipilih', () {
      final mixed = [
        tx(100000, TransactionType.expense, date: DateTime(2026, 11, 30)),
        tx(200000, TransactionType.expense, date: DateTime(2026, 12, 1)),
        tx(500000, TransactionType.income, date: DateTime(2026, 12, 2)),
      ];
      expect(FinanceLogic.monthlyExpense(mixed, DateTime(2026, 12)), 200000);
    });
  });

  group('Pengeluaran per kategori', () {
    test('dijumlah per kategori dan diurutkan terbesar dulu', () {
      final list = [
        tx(20000, TransactionType.expense, category: 'Makan'),
        tx(150000, TransactionType.expense, category: 'Kos'),
        tx(30000, TransactionType.expense, category: 'Makan'),
        tx(999999, TransactionType.income, category: 'Gaji'),
      ];
      final result = FinanceLogic.expenseByCategory(list);
      expect(result.keys.toList(), ['Kos', 'Makan']);
      expect(result['Makan'], 50000);
    });
  });

  group('Filter tanggal', () {
    final list = [
      tx(1, TransactionType.expense, date: DateTime(2026, 12, 1, 23, 59)),
      tx(2, TransactionType.expense, date: DateTime(2026, 12, 5)),
      tx(3, TransactionType.expense, date: DateTime(2026, 12, 10, 8)),
      tx(4, TransactionType.expense, date: DateTime(2026, 12, 11)),
    ];

    test('batas awal dan akhir ikut dihitung', () {
      final r = FinanceLogic.filterByDateRange(
          list, DateTime(2026, 12, 1), DateTime(2026, 12, 10));
      expect(r.map((t) => t.amount), [1, 2, 3]);
    });

    test('tanpa batas mengembalikan semua data', () {
      expect(FinanceLogic.filterByDateRange(list, null, null).length, 4);
    });
  });

  group('Status anggaran', () {
    test('tanpa anggaran', () {
      expect(FinanceLogic.budgetStatus(spent: 500, budget: 0).level,
          BudgetLevel.none);
    });

    test('aman di bawah 80%', () {
      expect(FinanceLogic.budgetStatus(spent: 799999, budget: 1000000).level,
          BudgetLevel.safe);
    });

    test('hampir terlampaui tepat 80% sampai tepat 100%', () {
      expect(FinanceLogic.budgetStatus(spent: 800000, budget: 1000000).level,
          BudgetLevel.warning);
      expect(FinanceLogic.budgetStatus(spent: 1000000, budget: 1000000).level,
          BudgetLevel.warning);
    });

    test('terlampaui di atas 100%', () {
      final s = FinanceLogic.budgetStatus(spent: 1200000, budget: 1000000);
      expect(s.level, BudgetLevel.exceeded);
      expect(s.remaining, -200000);
    });
  });

  group('Validasi', () {
    test('parseAmount menerima titik pemisah ribuan', () {
      expect(FinanceLogic.parseAmount('25.000'), 25000);
      expect(FinanceLogic.parseAmount('abc'), isNull);
      expect(FinanceLogic.parseAmount('-5'), isNull);
    });

    test('validateAmount memberi pesan yang jelas', () {
      expect(FinanceLogic.validateAmount(''), 'Jumlah wajib diisi');
      expect(FinanceLogic.validateAmount('12x'),
          'Jumlah harus berupa angka bulat');
      expect(FinanceLogic.validateAmount('0'), 'Jumlah harus lebih dari 0');
      expect(FinanceLogic.validateAmount('15000'), isNull);
    });

    test('validateTitle menolak kosong dan terlalu panjang', () {
      expect(FinanceLogic.validateTitle('   '), 'Judul wajib diisi');
      expect(FinanceLogic.validateTitle('a' * 51),
          'Judul maksimal 50 karakter');
      expect(FinanceLogic.validateTitle('Makan siang'), isNull);
    });

    test('validateBudget mengizinkan 0 tetapi menolak teks', () {
      expect(FinanceLogic.validateBudget('0'), isNull);
      expect(FinanceLogic.validateBudget('abc'), isNotNull);
    });
  });

  group('CSV dan model', () {
    test('CSV punya header dan escape koma serta tanda kutip', () {
      final csv = FinanceLogic.toCsv([
        tx(15000, TransactionType.expense,
            title: 'Nasi, ayam', note: 'bilang "enak"'),
      ]);
      final lines = csv.split('\r\n');
      expect(lines[0], 'Tanggal,Jenis,Kategori,Judul,Jumlah,Catatan');
      expect(lines[1],
          '2026-12-10,Pengeluaran,Makan,"Nasi, ayam",15000,"bilang ""enak"""');
    });

    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final original = TransactionModel(
        id: 7,
        title: 'Kos',
        amount: 800000,
        type: TransactionType.expense,
        category: 'Kos',
        date: DateTime(2026, 12, 1),
        note: 'Desember',
      );
      final copy = TransactionModel.fromMap(original.toMap());
      expect(copy.id, 7);
      expect(copy.amount, 800000);
      expect(copy.type, TransactionType.expense);
      expect(copy.date, DateTime(2026, 12, 1));
      expect(copy.note, 'Desember');
    });
  });
}
