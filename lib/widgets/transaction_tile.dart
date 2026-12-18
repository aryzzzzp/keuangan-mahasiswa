import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../utils/format.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Makan':
      return Icons.restaurant;
    case 'Transport':
      return Icons.directions_bus;
    case 'Kos':
      return Icons.home;
    case 'Pendidikan':
      return Icons.school;
    case 'Hiburan':
      return Icons.movie;
    case 'Belanja':
      return Icons.shopping_bag;
    case 'Kesehatan':
      return Icons.local_hospital;
    case 'Uang Saku':
      return Icons.account_balance_wallet;
    case 'Gaji':
      return Icons.work;
    case 'Beasiswa':
      return Icons.workspace_premium;
    default:
      return Icons.category;
  }
}

class TransactionTile extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback onTap;

  const TransactionTile(
      {super.key, required this.transaction, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? Colors.green.shade700 : Colors.red.shade700;
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(child: Icon(categoryIcon(transaction.category))),
      title: Text(transaction.title),
      subtitle:
          Text('${transaction.category} • ${formatDate(transaction.date)}'),
      trailing: Text(
        '${isIncome ? '+' : '-'} ${formatRupiah(transaction.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
