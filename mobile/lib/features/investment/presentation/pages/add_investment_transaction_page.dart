import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/investment_asset_model.dart';
import '../../data/models/investment_transaction_model.dart';
import '../bloc/investment_bloc.dart';

class AddInvestmentTransactionPage extends StatefulWidget {
  final String assetId;
  final InvestmentType? assetType;

  const AddInvestmentTransactionPage({
    required this.assetId,
    this.assetType,
    super.key,
  });

  @override
  State<AddInvestmentTransactionPage> createState() => _AddInvestmentTransactionPageState();
}

class _AddInvestmentTransactionPageState
    extends State<AddInvestmentTransactionPage> {
  late final TextEditingController _quantityController;
  late final TextEditingController _buyPriceController;
  late final TextEditingController _gramsController;
  late final TextEditingController _karatController;
  late final TextEditingController _certificateValueController;
  late final TextEditingController _monthlyReturnController;

  DateTime _transactionDate = DateTime.now();
  InvestmentType? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.assetType ?? InvestmentType.stock;
    _quantityController = TextEditingController();
    _buyPriceController = TextEditingController();
    _gramsController = TextEditingController();
    _karatController = TextEditingController();
    _certificateValueController = TextEditingController();
    _monthlyReturnController = TextEditingController();
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _buyPriceController.dispose();
    _gramsController.dispose();
    _karatController.dispose();
    _certificateValueController.dispose();
    _monthlyReturnController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _transactionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _transactionDate = picked);
    }
  }

  void _addTransaction() {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برجاء تحديد نوع الاستثمار')),
      );
      return;
    }

    try {
      late InvestmentTransactionModel transaction;
      final now = DateTime.now();

      switch (_selectedType!) {
        case InvestmentType.stock:
          final shares = int.tryParse(_quantityController.text);
          final buyPrice = double.tryParse(_buyPriceController.text);

          if (shares == null || shares <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content:
                      Text('برجاء إدخال عدد الأسهم كرقم صحيح موجب')),
            );
            return;
          }

          if (buyPrice == null || buyPrice <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('برجاء إدخال سعر الشراء رقماً موجباً')),
            );
            return;
          }

          transaction = InvestmentTransactionModel(
            id: const Uuid().v4(),
            assetId: widget.assetId,
            userId: '', // Will be set by bloc
            assetType: InvestmentType.stock,
            shares: shares,
            buyPrice: buyPrice,
            createdAt: now,
            updatedAt: now,
          );
          break;

        case InvestmentType.gold:
          final grams = double.tryParse(_gramsController.text);
          final karat = int.tryParse(_karatController.text);

          if (grams == null || grams <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('برجاء إدخال الوزن بالجرامات')),
            );
            return;
          }

          if (karat == null || karat < 1 || karat > 999) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('برجاء إدخال العيار (1-999)')),
            );
            return;
          }

          transaction = InvestmentTransactionModel(
            id: const Uuid().v4(),
            assetId: widget.assetId,
            userId: '', // Will be set by bloc
            assetType: InvestmentType.gold,
            grams: grams,
            karat: karat,
            createdAt: now,
            updatedAt: now,
          );
          break;

        case InvestmentType.certificate:
          final value = double.tryParse(_certificateValueController.text);
          final rate = double.tryParse(_monthlyReturnController.text);

          if (value == null || value <= 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('برجاء إدخال قيمة الشهادة رقماً موجباً')),
            );
            return;
          }

          if (rate == null || rate < 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                  content: Text('برجاء إدخال متوسط العائد الشهري')),
            );
            return;
          }

          transaction = InvestmentTransactionModel(
            id: const Uuid().v4(),
            assetId: widget.assetId,
            userId: '', // Will be set by bloc
            assetType: InvestmentType.certificate,
            certificateValue: value,
            monthlyReturn: rate,
            createdAt: now,
            updatedAt: now,
          );
          break;
      }

      context
          .read<InvestmentBloc>()
          .add(AddInvestmentTransactionEvent(transaction: transaction));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('خطأ: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة معاملة استثمار'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('نوع الاستثمار', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (widget.assetType == null)
              DropdownButton<InvestmentType>(
                isExpanded: true,
                value: _selectedType,
                items: InvestmentType.values
                    .map((type) => DropdownMenuItem(
                          value: type,
                          child: Text(_labelForType(type)),
                        ))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(_labelForType(widget.assetType!)),
              ),
            const SizedBox(height: 24),

            // Type-specific fields
            if (_selectedType == InvestmentType.stock) ...[
              Text('عدد الأسهم', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _quantityController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'أدخل عدد الأسهم',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('سعر الشراء (ج.م)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _buyPriceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'أدخل سعر الشراء',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],

            if (_selectedType == InvestmentType.gold) ...[
              Text('الوزن (جرام)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _gramsController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'أدخل الوزن بالجرامات',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('العيار (1-999)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _karatController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'أدخل عيار الذهب',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],

            if (_selectedType == InvestmentType.certificate) ...[
              Text('قيمة الشهادة (ج.م)', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _certificateValueController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'أدخل قيمة الشهادة',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('متوسط العائد الشهري (%)',
                  style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _monthlyReturnController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'أدخل نسبة العائد الشهري',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Date picker
            Text('تاريخ المعاملة', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            GestureDetector(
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
                      '${_transactionDate.year}-${_transactionDate.month.toString().padLeft(2, '0')}-${_transactionDate.day.toString().padLeft(2, '0')}',
                    ),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Add button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addTransaction,
                child: const Text('إضافة المعاملة'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _labelForType(InvestmentType type) {
    switch (type) {
      case InvestmentType.stock:
        return 'سهم';
      case InvestmentType.gold:
        return 'ذهب';
      case InvestmentType.certificate:
        return 'شهادة';
    }
  }
}
