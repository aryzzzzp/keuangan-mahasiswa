import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../utils/format.dart';
import '../widgets/month_selector.dart';
import '../widgets/state_views.dart';

const _palette = <Color>[
  Color(0xFF00897B),
  Color(0xFFE53935),
  Color(0xFF1E88E5),
  Color(0xFFFB8C00),
  Color(0xFF8E24AA),
  Color(0xFF43A047),
  Color(0xFFD81B60),
  Color(0xFF6D4C41),
];

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistik Pengeluaran')),
      body: Consumer<FinanceProvider>(
        builder: (context, p, _) {
          if (p.isLoading) return const LoadingView();
          if (p.error != null) {
            return ErrorView(message: p.error!, onRetry: p.load);
          }
          final entries = p.categoryTotals.entries.toList();
          final total = entries.fold(0, (sum, e) => sum + e.value);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const MonthSelector(),
              if (entries.isEmpty)
                const EmptyView(
                  icon: Icons.pie_chart,
                  message: 'Belum ada pengeluaran pada bulan ini.',
                )
              else ...[
                SizedBox(
                  height: 240,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: [
                        for (var i = 0; i < entries.length; i++)
                          PieChartSectionData(
                            value: entries[i].value.toDouble(),
                            color: _palette[i % _palette.length],
                            radius: 70,
                            title:
                                '${(entries[i].value * 100 / total).round()}%',
                            titleStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < entries.length; i++)
                  ListTile(
                    leading: CircleAvatar(
                        radius: 8,
                        backgroundColor: _palette[i % _palette.length]),
                    title: Text(entries[i].key),
                    trailing: Text(formatRupiah(entries[i].value)),
                  ),
                const Divider(),
                ListTile(
                  title: const Text('Total pengeluaran'),
                  trailing: Text(formatRupiah(total),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
