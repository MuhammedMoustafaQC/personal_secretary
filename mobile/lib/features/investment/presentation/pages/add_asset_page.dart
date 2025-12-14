import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/investment_asset_model.dart';
import '../bloc/investment_bloc.dart';

class AddAssetPage extends StatefulWidget {
  final String userId;

  const AddAssetPage({required this.userId, super.key});

  @override
  State<AddAssetPage> createState() => _AddAssetPageState();
}

class _AddAssetPageState extends State<AddAssetPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _targetValueController;
  late final TextEditingController _monthlyReturnController;
  late final TextEditingController _notesController;

  DateTime _selectedDate = DateTime.now();
  InvestmentType _selectedAssetType = InvestmentType.stock;
  final List<InvestmentType> _assetTypes = const [
    InvestmentType.stock,
    InvestmentType.gold,
    InvestmentType.certificate,
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _targetValueController = TextEditingController();
    _monthlyReturnController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetValueController.dispose();
    _monthlyReturnController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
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

  void _createAsset() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('برجاء إدخال اسم الاستثمار')),
      );
      return;
    }

    final targetValue = _targetValueController.text.isEmpty
        ? null
        : double.tryParse(_targetValueController.text);
    if (targetValue != null && targetValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('المستهدف يجب أن يكون رقماً أكبر من صفر')),
      );
      return;
    }

    double? monthlyReturn;
    if (_selectedAssetType == InvestmentType.certificate) {
      monthlyReturn = double.tryParse(_monthlyReturnController.text);
      if (monthlyReturn == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('برجاء إدخال العائد الشهري كنسبة رقمية')),
        );
        return;
      }
    }

    final asset = InvestmentAssetModel(
      id: const Uuid().v4(),
      userId: widget.userId,
      name: _nameController.text,
      assetType: _selectedAssetType,
      amountInvested: 0,
      currentValue: 0,
      targetValue: targetValue,
      notes: _notesController.text,
      quantity: 0,
      purchaseDate: _selectedDate,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      monthlyReturn: monthlyReturn,
    );

    context.read<InvestmentBloc>().add(CreateAssetEvent(asset: asset));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة استثمار'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('نوع الاستثمار', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButton<InvestmentType>(
              isExpanded: true,
              value: _selectedAssetType,
              items: _assetTypes
                  .map((type) => DropdownMenuItem(
                        value: type,
                        child: Text(_labelForType(type)),
                      ))
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedAssetType = value);
                }
              },
            ),
            const SizedBox(height: 16),

            Text('اسم الاستثمار', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: _selectedAssetType == InvestmentType.stock
                    ? 'أدخل كود السهم'
                    : 'اسم الاستثمار',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_selectedAssetType == InvestmentType.certificate) ...[
              Text('متوسط العائد الشهري', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _monthlyReturnController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'مثال: 18.5',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            Text('المستهدف', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              controller: _targetValueController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                hintText: 'رقم فقط',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text('تاريخ البداية (اختياري)',
                style: theme.textTheme.titleMedium),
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
                      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}',
                    ),
                    const Icon(Icons.calendar_today),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text('ملاحظات', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'أضف ملاحظات...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _createAsset,
                child: const Text('حفظ الاستثمار'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
