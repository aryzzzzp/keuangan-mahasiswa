import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/transaction_model.dart';
import '../providers/finance_provider.dart';
import '../services/export_service.dart';
import '../utils/format.dart';
import '../widgets/dialogs.dart';
import '../widgets/state_views.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_form_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _pickRange(BuildContext context) async {
    final p = context.read<FinanceProvider>();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      initialDateRange: p.range,
    );
    if (picked != null) p.setRange(picked);
  }

  Future<void> _export(BuildContext context) async {
    final p = context.read<FinanceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    if (p.visible.isEmpty) {
      messenger.showSnackBar(
          const SnackBar(content: Text('Tidak ada data untuk diekspor')));
      return;
    }
    try {
      await ExportService().exportCsv(p.visible);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal ekspor: $e')));
    }
  }

  Future<void> _delete(BuildContext context, TransactionModel t) async {
    final p = context.read<FinanceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await p.remove(t);
      messenger.showSnackBar(const SnackBar(content: Text('Transaksi dihapus')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menghapus: $e')));
      await p.load();
    }
  }

  void _openForm(BuildContext context, [TransactionModel? existing]) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => TransactionFormScreen(existing: existing)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keuangan Saya'),
        actions: [
          IconButton(
            tooltip: 'Filter tanggal',
            icon: const Icon(Icons.date_range),
            onPressed: () => _pickRange(context),
          ),
          IconButton(
            tooltip: 'Ekspor CSV',
            icon: const Icon(Icons.file_download),
            onPressed: () => _export(context),
          ),
        ],
      ),
      body: Consumer<FinanceProvider>(
        builder: (context, p, _) {
          if (p.isLoading) return const LoadingView();
          if (p.error != null) {
            return ErrorView(message: p.error!, onRetry: p.load);
          }
          final list = p.visible;
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              const SummaryCard(),
              if (p.range != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: InputChip(
                      label: Text(
                          '${formatDate(p.range!.start)} - ${formatDate(p.range!.end)}'),
                      onDeleted: () => p.setRange(null),
                    ),
                  ),
                ),
              if (list.isEmpty)
                EmptyView(
                  icon: Icons.receipt_long,
                  message: p.range == null
                      ? 'Belum ada transaksi.\nKetuk tombol + untuk mencatat.'
                      : 'Tidak ada transaksi pada rentang tanggal ini.',
                )
              else
                for (final t in list)
                  Dismissible(
                    key: ValueKey(t.id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red.shade400,
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    confirmDismiss: (_) => confirmDelete(context),
                    onDismissed: (_) => _delete(context, t),
                    child: TransactionTile(
                        transaction: t, onTap: () => _openForm(context, t)),
                  ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Transaksi'),
      ),
    );
  }
}
