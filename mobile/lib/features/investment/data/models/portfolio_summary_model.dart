import 'package:equatable/equatable.dart';
import 'investment_asset_model.dart';

class PortfolioSummaryModel extends Equatable {
  final List<InvestmentAssetModel> assets;
  final double totalInvested;
  final double totalCurrentValue;
  final double totalProfitLoss;

  const PortfolioSummaryModel({
    required this.assets,
    required this.totalInvested,
    required this.totalCurrentValue,
    required this.totalProfitLoss,
  });

  /// Overall ROI percentage
  double get overallRoi {
    if (totalInvested == 0) return 0;
    return (totalProfitLoss / totalInvested) * 100;
  }

  /// Check if overall profit or loss
  bool get isProfit => totalCurrentValue >= totalInvested;

  /// Format amounts
  String formatAmount(double amount) => '${amount.toStringAsFixed(2)} EGP';

  @override
  List<Object?> get props => [
    assets,
    totalInvested,
    totalCurrentValue,
    totalProfitLoss,
  ];
}
