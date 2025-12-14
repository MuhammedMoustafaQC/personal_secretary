import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:personal_secretary_app/l10n/app_localizations.dart';
import '../bloc/finance_bloc.dart';
import '../../data/models/account_model.dart';

class AddEditAccountPage extends StatefulWidget {
  final String userId;
  final AccountModel? account;

  const AddEditAccountPage({
    required this.userId,
    this.account,
    super.key,
  });

  @override
  State<AddEditAccountPage> createState() => _AddEditAccountPageState();
}

class _AddEditAccountPageState extends State<AddEditAccountPage> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late AccountType _selectedType;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.account?.name ?? '');
    _descriptionController =
        TextEditingController(text: widget.account?.description ?? '');
    _selectedType = widget.account?.accountType ?? AccountType.organization;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _saveAccount() {
    final l10n = AppLocalizations.of(context)!;
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.pleaseFillAllFields)),
      );
      return;
    }

    setState(() => _isLoading = true);

    if (widget.account == null) {
      // Create new account
      final account = AccountModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: widget.userId,
        name: _nameController.text,
        accountType: _selectedType,
        description: _descriptionController.text,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      context.read<FinanceBloc>().add(CreateAccountEvent(account: account));
    } else {
      // Update existing account
      final updatedAccount = widget.account!.copyWith(
        name: _nameController.text,
        accountType: _selectedType,
        description: _descriptionController.text,
        updatedAt: DateTime.now(),
      );
      context
          .read<FinanceBloc>()
          .add(UpdateAccountEvent(account: updatedAccount));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocListener<FinanceBloc, FinanceState>(
      listener: (context, state) {
        if (state is AccountOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 2),
            ),
          );
          Navigator.pop(context);
        } else if (state is FinanceError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title:
              Text(widget.account == null ? l10n.addAccount : l10n.editAccount),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Account Name
              Text(
                l10n.name,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: l10n.name,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 24),

              // Account Type
              Text(
                l10n.accountType,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              DropdownButton<AccountType>(
                isExpanded: true,
                value: _selectedType,
                items: AccountType.values.map((type) {
                  String label;
                  switch (type) {
                    case AccountType.revenue:
                      label = l10n.revenue;
                      break;
                    case AccountType.expense:
                      label = l10n.expense;
                      break;
                    case AccountType.organization:
                      label = l10n.organization;
                      break;
                    case AccountType.person:
                      label = l10n.person;
                      break;
                  }
                  return DropdownMenuItem(
                    value: type,
                    child: Text(label),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              ),
              const SizedBox(height: 24),

              // Description
              Text(
                l10n.description,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: l10n.description,
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveAccount,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.save),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
