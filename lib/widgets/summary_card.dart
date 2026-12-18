import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../services/finance_logic.dart';
import '../utils/format.dart';
import 'budget_bar.dart';
import 'month_selector.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<FinanceProvider>();
    final status = p.budgetStatus;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const MonthSelector(),
            Text('Saldo total', style: Theme.of(context).textTheme.bodySmall),
            Text(
              formatRupiah(p.balance),
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                    child: _Stat('Pemasukan bulan ini', p.monthIncome,
                        Colors.green.shade700)),
                Expanded(
                    child: _Stat('Pengeluaran bulan ini', p.monthExpense,
                        Colors.red.shade700)),
              ],
            ),
            if (status.level != BudgetLevel.none) ...[
              const SizedBox(height: 12),
              BudgetBar(status: status),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(formatRupiah(value),
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
