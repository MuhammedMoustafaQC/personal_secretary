import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../../data/models/account_model.dart';
import '../bloc/finance_bloc.dart';
import 'add_transaction_page.dart';
import '../../data/models/transaction_model.dart';

class AccountDetailsPage extends StatefulWidget {
  final AccountModel account;

  const AccountDetailsPage({
    required this.account,
    super.key,
  });

  @override
  State<AccountDetailsPage> createState() => _AccountDetailsPageState();
}

class _AccountDetailsPageState extends State<AccountDetailsPage> {
  @override
  void initState() {
    super.initState();
    // Load transactions for this account
    context.read<FinanceBloc>().add(
      LoadTransactionsEvent(userId: widget.account.userId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.account.name),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Account Balance Card
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.balance,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.account.balance.toStringAsFixed(2)} EGP',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: widget.account.balance >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Transactions Section
            Text(
              l10n.transactions,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            
            // Transaction List
            BlocBuilder<FinanceBloc, FinanceState>(
              builder: (context, state) {
                if (state is FinanceLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is FinanceLoaded) {
                  // Filter transactions for this account
                  final accountTransactions = state.transactions
                      .where((t) => t.accountId == widget.account.id)
                      .toList();

                  if (accountTransactions.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(l10n.noTransactions),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: accountTransactions.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final transaction = accountTransactions[index];
                      final isIncome = transaction.type == 'income';
                      
                      return ListTile(
                        title: Text(transaction.title),
                        subtitle: Text(transaction.date.toString().split(' ')[0]),
                        trailing: Text(
                          '${isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)} EGP',
                          style: TextStyle(
                            color: isIncome ? Colors.green : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () => _showTransactionDetails(
                          context,
                          transaction,
                          l10n,
                        ),
                      );
                    },
                  );
                }

                if (state is FinanceError) {
                  return Center(child: Text('Error: ${state.message}'));
                }

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Text(l10n.noTransactions),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add transaction page and preselect current account
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionPage(
                userId: widget.account.userId,
                initialAccountId: widget.account.id,
              ),
            ),
          ).then((_) {
            // Refresh transactions when returning
            context.read<FinanceBloc>().add(
              LoadTransactionsEvent(userId: widget.account.userId),
            );
          });
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showTransactionDetails(
    BuildContext context,
    TransactionModel transaction,
    AppLocalizations l10n,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                transaction.title,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text('${l10n.amount}: ${transaction.amount.toStringAsFixed(2)} EGP'),
              Text('${l10n.transactionType}: ${transaction.type}'),
              Text('${l10n.transactionDate}: ${transaction.date.toString().split(' ')[0]}'),
              if (transaction.note?.isNotEmpty == true)
                Text('${l10n.note}: ${transaction.note}'),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTransactionPage(
                            userId: widget.account.userId,
                            initialAccountId: widget.account.id,
                            existingTransaction: transaction,
                          ),
                        ),
                      ).then((_) {
                        context.read<FinanceBloc>().add(
                              LoadTransactionsEvent(userId: widget.account.userId),
                            );
                      });
                    },
                    icon: const Icon(Icons.edit),
                    label: Text(l10n.edit),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (dialogCtx) => AlertDialog(
                          title: Text(l10n.delete),
                          content: Text(l10n.confirmDelete),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(dialogCtx, false),
                              child: Text(l10n.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(dialogCtx, true),
                              child: Text(l10n.delete),
                            ),
                          ],
                        ),
                      );

                      if (confirmed == true) {
                        Navigator.pop(ctx);
                        context.read<FinanceBloc>().add(
                              DeleteTransactionEvent(transactionId: transaction.id),
                            );
                        context.read<FinanceBloc>().add(
                              LoadTransactionsEvent(userId: widget.account.userId),
                            );
                      }
                    },
                    icon: const Icon(Icons.delete, color: Colors.red),
                    label: Text(
                      l10n.delete,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
