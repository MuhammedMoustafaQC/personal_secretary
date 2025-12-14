import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/finance_bloc.dart';
import 'add_transaction_page.dart';
import 'add_edit_account_page.dart';
import 'account_details_page.dart';
import '../../data/models/account_model.dart';

class FinancePage extends StatefulWidget {
  final String userId;

  const FinancePage({required this.userId, super.key});

  @override
  State<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends State<FinancePage> {
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
    _loadData();
  }

  void _loadData() {
    context.read<FinanceBloc>().add(
          LoadTransactionsByMonthEvent(
            userId: widget.userId,
            year: _selectedMonth.year,
            month: _selectedMonth.month,
          ),
        );
    context.read<FinanceBloc>().add(LoadAccountsEvent(userId: widget.userId));
  }

  void _previousMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
    context.read<FinanceBloc>().add(
          LoadTransactionsByMonthEvent(
            userId: widget.userId,
            year: _selectedMonth.year,
            month: _selectedMonth.month,
          ),
        );
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
    context.read<FinanceBloc>().add(
          LoadTransactionsByMonthEvent(
            userId: widget.userId,
            year: _selectedMonth.year,
            month: _selectedMonth.month,
          ),
        );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountCard(AccountModel account, AppLocalizations l10n) {
    final icons = {
      AccountType.revenue: Icons.trending_up,
      AccountType.expense: Icons.trending_down,
      AccountType.organization: Icons.business,
      AccountType.person: Icons.person,
    };

    final colors = {
      AccountType.revenue: Colors.green,
      AccountType.expense: Colors.red,
      AccountType.organization: Colors.blue,
      AccountType.person: Colors.orange,
    };

    final icon = icons[account.accountType] ?? Icons.account_balance;
    final color = colors[account.accountType] ?? Colors.grey;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider.value(
                value: context.read<FinanceBloc>(),
                child: AccountDetailsPage(account: account),
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (account.description != null &&
                        account.description!.isNotEmpty)
                      Text(
                        account.description!,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${account.balance.toStringAsFixed(2)} EGP',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: account.balance >= 0 ? Colors.green : Colors.red,
                      fontSize: 14,
                    ),
                  ),
                  PopupMenuButton(
                    icon: const Icon(Icons.more_vert, size: 20),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: Row(
                          children: [
                            const Icon(Icons.edit, size: 18),
                            const SizedBox(width: 8),
                            Text(l10n.edit),
                          ],
                        ),
                        onTap: () {
                          Future.delayed(Duration.zero, () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BlocProvider.value(
                                  value: context.read<FinanceBloc>(),
                                  child: AddEditAccountPage(
                                    userId: widget.userId,
                                    account: account,
                                  ),
                                ),
                              ),
                            );
                          });
                        },
                      ),
                      PopupMenuItem(
                        child: Row(
                          children: [
                            const Icon(Icons.delete,
                                size: 18, color: Colors.red),
                            const SizedBox(width: 8),
                            Text(l10n.delete,
                                style: const TextStyle(color: Colors.red)),
                          ],
                        ),
                        onTap: () {
                          context.read<FinanceBloc>().add(
                                DeleteAccountEvent(accountId: account.id),
                              );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.finance),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocConsumer<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is AccountOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.success),
                backgroundColor: Colors.green,
              ),
            );
            // Reload accounts after operation
            context
                .read<FinanceBloc>()
                .add(LoadAccountsEvent(userId: widget.userId));
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              _loadData();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Month Selector
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.arrow_back_ios),
                            onPressed: _previousMonth,
                          ),
                          Text(
                            '${_selectedMonth.year}-${_selectedMonth.month.toString().padLeft(2, '0')}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.arrow_forward_ios),
                            onPressed: _nextMonth,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Statistics Section
                  Text(
                    l10n.finance,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),

                  if (state is FinanceLoaded && state.summary != null) ...[
                    // Income & Expense Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: l10n.monthlyIncome,
                            value: state.summary!.formattedIncome,
                            icon: Icons.arrow_downward,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            title: l10n.monthlyExpenses,
                            value: state.summary!.formattedExpense,
                            icon: Icons.arrow_upward,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Balance
                    _buildStatCard(
                      title: l10n.currentBalance,
                      value: state.summary!.formattedBalance,
                      icon: Icons.account_balance_wallet,
                      color: state.summary!.netBalance >= 0
                          ? Colors.blue
                          : Colors.orange,
                    ),
                  ] else ...[
                    // Loading or initial state
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            title: l10n.monthlyIncome,
                            value: '0.00 EGP',
                            icon: Icons.arrow_downward,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            title: l10n.monthlyExpenses,
                            value: '0.00 EGP',
                            icon: Icons.arrow_upward,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildStatCard(
                      title: l10n.currentBalance,
                      value: '0.00 EGP',
                      icon: Icons.account_balance_wallet,
                      color: Colors.blue,
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Accounts Section Header with Add Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.accounts,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Row(
                        children: [
                          // Add Transaction Icon Button
                          Tooltip(
                            message: l10n.addTransaction,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: context.read<FinanceBloc>(),
                                        child: AddTransactionPage(
                                            userId: widget.userId),
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.receipt_long),
                                color: Colors.blue,
                                iconSize: 24,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Add Account Icon Button
                          Tooltip(
                            message: l10n.addAccount,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider.value(
                                        value: context.read<FinanceBloc>(),
                                        child: AddEditAccountPage(
                                            userId: widget.userId),
                                      ),
                                    ),
                                  ).then((_) {
                                    // Reload accounts after adding
                                    context.read<FinanceBloc>().add(
                                          LoadAccountsEvent(
                                              userId: widget.userId),
                                        );
                                  });
                                },
                                icon: const Icon(Icons.add),
                                color: Colors.green,
                                iconSize: 24,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Accounts List
                  if (state is AccountsLoaded) ...[
                    if (state.accounts.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.account_balance,
                                size: 64,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.noAccounts,
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.accounts.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          return _buildAccountCard(state.accounts[index], l10n);
                        },
                      ),
                  ] else if (state is FinanceLoading) ...[
                    const Center(child: CircularProgressIndicator()),
                  ] else ...[
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.account_balance,
                              size: 64,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.noAccounts,
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
