import 'package:equatable/equatable.dart';

class FinanceSummaryModel extends Equatable {
  final double totalIncome;
  final double totalExpense;
  final double netBalance;
  final Map<String, double> categoryTotals; // category -> amount
  final DateTime fromDate;
  final DateTime toDate;

  const FinanceSummaryModel({
    required this.totalIncome,
    required this.totalExpense,
    required this.netBalance,
    required this.categoryTotals,
    required this.fromDate,
    required this.toDate,
  });

  /// Format balance with EGP
  String get formattedBalance => '${netBalance.toStringAsFixed(2)} EGP';

  /// Format income with EGP
  String get formattedIncome => '${totalIncome.toStringAsFixed(2)} EGP';

  /// Format expense with EGP
  String get formattedExpense => '${totalExpense.toStringAsFixed(2)} EGP';

  @override
  List<Object?> get props => [
    totalIncome,
    totalExpense,
    netBalance,
    categoryTotals,
    fromDate,
    toDate,
  ];
}
