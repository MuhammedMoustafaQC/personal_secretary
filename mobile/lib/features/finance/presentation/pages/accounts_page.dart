import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/finance_bloc.dart';
import '../../data/models/account_model.dart';
import 'account_details_page.dart';
import 'add_edit_account_page.dart';

class AccountsPage extends StatefulWidget {
  final String userId;

  const AccountsPage({required this.userId, super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  void _loadAccounts() {
    context.read<FinanceBloc>().add(LoadAccountsEvent(userId: widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accounts),
        centerTitle: true,
      ),
      body: BlocListener<FinanceBloc, FinanceState>(
        listener: (context, state) {
          if (state is AccountOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
            _loadAccounts();
          } else if (state is FinanceError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red),
            );
          }
        },
        child: BlocBuilder<FinanceBloc, FinanceState>(
          builder: (context, state) {
            if (state is FinanceLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is AccountsLoaded) {
              if (state.accounts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.account_balance_wallet, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(l10n.noAccounts),
                    ],
                  ),
                );
              }

              // Group accounts by type
              final revenueAccounts = state.accounts.where((a) => a.accountType == AccountType.revenue).toList();
              final expenseAccounts = state.accounts.where((a) => a.accountType == AccountType.expense).toList();
              final orgAccounts = state.accounts.where((a) => a.accountType == AccountType.organization).toList();
              final personAccounts = state.accounts.where((a) => a.accountType == AccountType.person).toList();

              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Revenue Accounts
                  if (revenueAccounts.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.revenue),
                    ...revenueAccounts.map((account) => _buildAccountCard(context, account, l10n)),
                    const SizedBox(height: 24),
                  ],

                  // Expense Accounts
                  if (expenseAccounts.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.expense),
                    ...expenseAccounts.map((account) => _buildAccountCard(context, account, l10n)),
                    const SizedBox(height: 24),
                  ],

                  // Organization Accounts
                  if (orgAccounts.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.organization),
                    ...orgAccounts.map((account) => _buildAccountCard(context, account, l10n)),
                    const SizedBox(height: 24),
                  ],

                  // Person Accounts
                  if (personAccounts.isNotEmpty) ...[
                    _buildSectionTitle(context, l10n.person),
                    ...personAccounts.map((account) => _buildAccountCard(context, account, l10n)),
                  ],
                ],
              );
            }

            return const Center(child: Text('Unable to load accounts'));
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditAccountPage(userId: widget.userId),
            ),
          ).then((_) => _loadAccounts());
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildAccountCard(BuildContext context, AccountModel account, AppLocalizations l10n) {
    final isPositiveBalance = account.balance >= 0;
    final balanceColor = isPositiveBalance ? Colors.green : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AccountDetailsPage(
                account: account,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Account Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _getAccountColor(account.accountType).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getAccountIcon(account.accountType),
                  color: _getAccountColor(account.accountType),
                ),
              ),
              const SizedBox(width: 16),

              // Account Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (account.description != null)
                      Text(
                        account.description!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),

              // Balance (for organization and person accounts)
              if (account.hasBalance)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      account.formattedBalance,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: balanceColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.balance,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),

              // Menu for other actions
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditAccountPage(
                          userId: widget.userId,
                          account: account,
                        ),
                      ),
                    ).then((_) => _loadAccounts());
                  } else if (value == 'delete') {
                    _showDeleteDialog(context, account, l10n);
                  }
                },
                itemBuilder: (BuildContext context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(l10n.edit),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, AccountModel account, AppLocalizations l10n) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteAccount),
          content: Text('${l10n.confirmDelete} ${l10n.deleteAccount.toLowerCase()}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(l10n.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<FinanceBloc>().add(DeleteAccountEvent(accountId: account.id));
              },
              child: Text(l10n.delete, style: const TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  IconData _getAccountIcon(AccountType type) {
    switch (type) {
      case AccountType.revenue:
        return Icons.trending_up;
      case AccountType.expense:
        return Icons.trending_down;
      case AccountType.organization:
        return Icons.business;
      case AccountType.person:
        return Icons.person;
    }
  }

  Color _getAccountColor(AccountType type) {
    switch (type) {
      case AccountType.revenue:
        return Colors.green;
      case AccountType.expense:
        return Colors.red;
      case AccountType.organization:
        return Colors.blue;
      case AccountType.person:
        return Colors.orange;
    }
  }
}
