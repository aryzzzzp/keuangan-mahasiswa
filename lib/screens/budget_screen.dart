import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/finance_provider.dart';
import '../services/finance_logic.dart';
import '../widgets/budget_bar.dart';
import '../widgets/month_selector.dart';
import '../widgets/state_views.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran Bulanan')),
      body: Consumer<FinanceProvider>(
        builder: (context, p, _) {
          if (p.isLoading) return const LoadingView();
          if (p.error != null) {
            return ErrorView(message: p.error!, onRetry: p.load);
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const MonthSelector(),
              BudgetBar(status: p.budgetStatus),
              const SizedBox(height: 24),
              _BudgetForm(initialBudget: p.budget),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetForm extends StatefulWidget {
  final int initialBudget;

  const _BudgetForm({required this.initialBudget});

  @override
  State<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<_BudgetForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
        text: widget.initialBudget > 0 ? widget.initialBudget.toString() : '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<FinanceProvider>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await provider.setBudget(FinanceLogic.parseAmount(_controller.text)!);
      messenger.showSnackBar(const SnackBar(content: Text('Anggaran disimpan')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Batas anggaran per bulan (Rp)',
              helperText:
                  'Notifikasi muncul saat pengeluaran mencapai 80% dan 100%',
              border: OutlineInputBorder(),
            ),
            validator: FinanceLogic.validateBudget,
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _save, child: const Text('Simpan anggaran')),
        ],
      ),
    );
  }
}
