import 'package:flutter/material.dart';

import '../services/finance_logic.dart';
import '../utils/format.dart';

class BudgetBar extends StatelessWidget {
  final BudgetStatus status;

  const BudgetBar({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String message;
    switch (status.level) {
      case BudgetLevel.exceeded:
        color = Colors.red;
        message = 'Anggaran terlampaui ${formatRupiah(-status.remaining)}';
      case BudgetLevel.warning:
        color = Colors.orange;
        message = 'Hampir melewati anggaran!';
      case BudgetLevel.safe:
        color = Colors.green;
        message = 'Anggaran masih aman';
      case BudgetLevel.none:
        color = Colors.grey;
        message = 'Anggaran belum diatur';
    }
    final percent = (status.ratio * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: status.ratio.clamp(0.0, 1.0).toDouble(),
          color: color,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 6),
        Text(
          '${formatRupiah(status.spent)} dari ${formatRupiah(status.budget)} ($percent%)',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        Text(message,
            style: TextStyle(color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
