import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/finance_bloc.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/account_model.dart';

class AddTransactionPage extends StatefulWidget {
  final String userId;
  final String? initialAccountId;
  final TransactionModel? existingTransaction;

  const AddTransactionPage({
    required this.userId,
    this.initialAccountId,
    this.existingTransaction,
    super.key,
  });

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _noteController;

  DateTime _selectedDate = DateTime.now();
  DateTime? _recurringEndDate;
  String _selectedType = 'expense'; // 'collection' | 'payment' | 'service'
  String? _selectedAccountId;
  bool _isRecurring = false;
  String _recurringPeriod =
      'monthly'; // 'daily' | 'weekly' | 'monthly' | 'yearly'
  bool get _isEditing => widget.existingTransaction != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    _selectedAccountId = widget.initialAccountId;

    // Pre-fill when editing
    final existing = widget.existingTransaction;
    if (existing != null) {
      _titleController.text = existing.title;
      _amountController.text = existing.amount.toStringAsFixed(2);
      _noteController.text = existing.note ?? '';
      _selectedDate = existing.date;
      _selectedType = existing.type;
      _selectedAccountId = existing.accountId;
    }

    // Ensure accounts are loaded so the dropdown is populated
    context.read<FinanceBloc>().add(LoadAccountsEvent(userId: widget.userId));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _selectRecurringEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate:
          _recurringEndDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: _selectedDate,
      lastDate: DateTime.now().add(const Duration(days: 1095)),
    );
    if (picked != null) {
      setState(() => _recurringEndDate = picked);
    }
  }

  DateTime _addPeriod(DateTime date, String period) {
    switch (period) {
      case 'daily':
        return date.add(const Duration(days: 1));
      case 'weekly':
        return date.add(const Duration(days: 7));
      case 'monthly':
        return DateTime(date.year, date.month + 1, date.day);
      case 'yearly':
        return DateTime(date.year + 1, date.month, date.day);
      default:
        return date.add(const Duration(days: 1));
    }
  }

  AccountModel? _accountForId(List<AccountModel> accounts, String? id) {
    if (id == null) return null;
    for (final acc in accounts) {
      if (acc.id == id) return acc;
    }
    return null;
  }

  List<ButtonSegment<String>> _segmentsForAccount(AccountModel? account, AppLocalizations l10n) {
    // Enforce account type rules
    if (account?.accountType == AccountType.revenue) {
      return [ButtonSegment(label: Text(l10n.collection), value: 'collection')];
    }
    if (account?.accountType == AccountType.expense) {
      return [ButtonSegment(label: Text(l10n.payment), value: 'payment')];
    }
    return [
      ButtonSegment(label: Text(l10n.payment), value: 'payment'),
      ButtonSegment(label: Text(l10n.collection), value: 'collection'),
      ButtonSegment(label: Text(l10n.service), value: 'service'),
    ];
  }

  String _coerceTypeForAccount(AccountModel? account, String current) {
    if (account == null) return current;
    if (account.accountType == AccountType.revenue) return 'collection';
    if (account.accountType == AccountType.expense) return 'payment';
    return current;
  }

  void _createTransaction(List<AccountModel> accounts) {
    if (_titleController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.fillAllRequiredFields)),
      );
      return;
    }

    final account = _accountForId(accounts, _selectedAccountId);
    _selectedType = _coerceTypeForAccount(account, _selectedType);

    final amount = double.tryParse(_amountController.text) ?? 0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context)!.amountMustBeGreater)),
      );
      return;
    }

    if (_isRecurring && _recurringEndDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectEndDate)),
      );
      return;
    }

    // Create or update
    if (_isEditing) {
      final existing = widget.existingTransaction!;
      final updated = existing.copyWith(
        title: _titleController.text,
        amount: amount,
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        type: _selectedType,
        accountId: _selectedAccountId!,
        category: _selectedType,
        updatedAt: DateTime.now(),
      );
      context.read<FinanceBloc>().add(UpdateTransactionEvent(transaction: updated));
    } else {
      final transaction = TransactionModel(
        id: const Uuid().v4(),
        userId: widget.userId,
        type: _selectedType,
        title: _titleController.text,
        accountId: _selectedAccountId!,
        category: _selectedType,
        amount: amount,
        date: _selectedDate,
        note: _noteController.text.isEmpty ? null : _noteController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<FinanceBloc>().add(
            CreateTransactionEvent(transaction: transaction),
          );
    }

    // Create recurring transactions if enabled
    if (_isRecurring) {
      DateTime currentDate = _selectedDate;
      while (currentDate.isBefore(_recurringEndDate!)) {
        currentDate = _addPeriod(currentDate, _recurringPeriod);
        if (currentDate.isBefore(_recurringEndDate!) ||
            currentDate.isAtSameMomentAs(_recurringEndDate!)) {
          final recurringTransaction = TransactionModel(
            id: const Uuid().v4(),
            userId: widget.userId,
            type: _selectedType,
            title: _titleController.text,
            accountId: _selectedAccountId!,
            category: _selectedType,
            amount: amount,
            date: currentDate,
            note: _noteController.text.isEmpty ? null : _noteController.text,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          context.read<FinanceBloc>().add(
                CreateTransactionEvent(transaction: recurringTransaction),
              );
        }
      }
    }

    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.transactionCreated,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.addTransaction),
        centerTitle: true,
      ),
      body: BlocBuilder<FinanceBloc, FinanceState>(
        builder: (context, state) {
          final accounts = state is AccountsLoaded ? state.accounts : <AccountModel>[];
          final selectedAccount = _accountForId(accounts, _selectedAccountId);
          final segments = _segmentsForAccount(selectedAccount, AppLocalizations.of(context)!);
          if (segments.where((s) => s.value == _selectedType).isEmpty && segments.isNotEmpty) {
            // adjust selection to allowed type
            _selectedType = segments.first.value;
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Account selection
                Text(
                  AppLocalizations.of(context)!.selectAccount,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButton<String>(
                  isExpanded: true,
                  hint: Text(AppLocalizations.of(context)!.selectAccount),
                  value: _selectedAccountId,
                  items: accounts
                      .map<DropdownMenuItem<String>>(
                          (acc) => DropdownMenuItem<String>(
                                value: acc.id,
                                child: Text(acc.name),
                              ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedAccountId = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Transaction type
                Text(
                  AppLocalizations.of(context)!.transactionType,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                SegmentedButton<String>(
                  segments: segments,
                  selected: {_selectedType},
                  onSelectionChanged: (newSelection) {
                    setState(() => _selectedType = newSelection.first);
                  },
                ),
                const SizedBox(height: 16),

                // Title
                Text(
                  AppLocalizations.of(context)!.title,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.transactionTitle,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Amount
                Text(
                  AppLocalizations.of(context)!.amount,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    hintText: '0.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Date
                Text(
                  AppLocalizations.of(context)!.selectDate,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _selectDate(context),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                        ),
                        const Icon(Icons.calendar_today),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Recurring
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context)!.recurring,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Switch(
                              value: _isRecurring,
                              onChanged: (value) {
                                setState(() => _isRecurring = value);
                              },
                            ),
                          ],
                        ),
                        if (_isRecurring) ...[
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(context)!.period,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: _recurringPeriod,
                            items: [
                              DropdownMenuItem(
                                  value: 'daily',
                                  child: Text(
                                      AppLocalizations.of(context)!.daily)),
                              DropdownMenuItem(
                                  value: 'weekly',
                                  child: Text(
                                      AppLocalizations.of(context)!.weekly)),
                              DropdownMenuItem(
                                  value: 'monthly',
                                  child: Text(
                                      AppLocalizations.of(context)!.monthly)),
                              DropdownMenuItem(
                                  value: 'yearly',
                                  child: Text(
                                      AppLocalizations.of(context)!.yearly)),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _recurringPeriod = value);
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            AppLocalizations.of(context)!.endDate,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () => _selectRecurringEndDate(context),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _recurringEndDate != null
                                        ? '${_recurringEndDate!.year}-${_recurringEndDate!.month.toString().padLeft(2, '0')}-${_recurringEndDate!.day.toString().padLeft(2, '0')}'
                                        : AppLocalizations.of(context)!
                                            .selectEndDate,
                                  ),
                                  const Icon(Icons.calendar_today),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Notes
                Text(
                  AppLocalizations.of(context)!.notes,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context)!.addNotes,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save button
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => _createTransaction(accounts),
                    child: Text(AppLocalizations.of(context)!.save),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
