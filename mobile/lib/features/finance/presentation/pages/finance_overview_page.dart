import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/finance_bloc.dart';

class FinanceOverviewPage extends StatefulWidget {
  final String userId;

  const FinanceOverviewPage({required this.userId, super.key});

  @override
  State<FinanceOverviewPage> createState() => _FinanceOverviewPageState();
}

class _FinanceOverviewPageState extends State<FinanceOverviewPage> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime.now();
    _loadData();
  }

  void _loadData() {
    final startDate = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final endDate = _currentMonth.month == 12
        ? DateTime(_currentMonth.year + 1, 1, 1)
        : DateTime(_currentMonth.year, _currentMonth.month + 1, 1);

    context.read<FinanceBloc>().add(
      LoadSummaryEvent(
        userId: widget.userId,
        fromDate: startDate,
        toDate: endDate,
      ),
    );
  }

  Widget _buildFinanceCard(
    BuildContext context,
    String label,
    String amount,
    Color color,
    IconData icon,
  ) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amount,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String amount,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            amount,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.finance),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () {
                        setState(() {
                          _currentMonth = DateTime(
                            _currentMonth.year,
                            _currentMonth.month - 1,
                          );
                          _loadData();
                        });
                      },
                    ),
                    Text(
                      '${_currentMonth.year}-${_currentMonth.month.toString().padLeft(2, '0')}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () {
                        setState(() {
                          _currentMonth = DateTime(
                            _currentMonth.year,
                            _currentMonth.month + 1,
                          );
                          _loadData();
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Finance Cards using BLoC
            BlocBuilder<FinanceBloc, FinanceState>(
              builder: (context, state) {
                if (state is FinanceLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                String incomeAmount = '0.00 EGP';
                String expenseAmount = '0.00 EGP';
                String balanceAmount = '0.00 EGP';

                if (state is FinanceLoaded && state.summary != null) {
                  incomeAmount =
                      '${state.summary!.totalIncome.toStringAsFixed(2)} EGP';
                  expenseAmount =
                      '${state.summary!.totalExpense.toStringAsFixed(2)} EGP';
                  final balance = state.summary!.totalIncome - state.summary!.totalExpense;
                  balanceAmount = '${balance.toStringAsFixed(2)} EGP';
                }

                return Column(
                  children: [
                    // Income Card
                    _buildFinanceCard(
                      context,
                      l10n.monthlyIncome,
                      incomeAmount,
                      Colors.green,
                      Icons.trending_up,
                    ),
                    const SizedBox(height: 12),

                    // Expenses Card
                    _buildFinanceCard(
                      context,
                      l10n.monthlyExpenses,
                      expenseAmount,
                      Colors.red,
                      Icons.trending_down,
                    ),
                    const SizedBox(height: 12),

                    // Balance Card
                    _buildFinanceCard(
                      context,
                      l10n.currentBalance,
                      balanceAmount,
                      Colors.blue,
                      Icons.account_balance_wallet,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Summary Section
            Text(
              l10n.finance,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            BlocBuilder<FinanceBloc, FinanceState>(
              builder: (context, state) {
                String incomeAmount = '0.00 EGP';
                String expenseAmount = '0.00 EGP';
                String balanceAmount = '0.00 EGP';

                if (state is FinanceLoaded && state.summary != null) {
                  incomeAmount =
                      '${state.summary!.totalIncome.toStringAsFixed(2)} EGP';
                  expenseAmount =
                      '${state.summary!.totalExpense.toStringAsFixed(2)} EGP';
                  final balance = state.summary!.totalIncome - state.summary!.totalExpense;
                  balanceAmount = '${balance.toStringAsFixed(2)} EGP';
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSummaryRow(
                          context,
                          l10n.monthlyIncome,
                          incomeAmount,
                          Colors.green,
                        ),
                        const Divider(),
                        _buildSummaryRow(
                          context,
                          l10n.monthlyExpenses,
                          expenseAmount,
                          Colors.red,
                        ),
                        const Divider(),
                        _buildSummaryRow(
                          context,
                          l10n.currentBalance,
                          balanceAmount,
                          Colors.blue,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
