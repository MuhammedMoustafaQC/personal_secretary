import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/investment_asset_model.dart';
import '../../data/models/investment_transaction_model.dart';
import '../bloc/investment_bloc.dart';
import 'add_investment_transaction_page.dart';

class InvestmentDetailsPage extends StatefulWidget {
  final String assetId;
  final String userId;

  const InvestmentDetailsPage({
    Key? key,
    required this.assetId,
    required this.userId,
  }) : super(key: key);

  @override
  State<InvestmentDetailsPage> createState() => _InvestmentDetailsPageState();
}

class _InvestmentDetailsPageState extends State<InvestmentDetailsPage> {
  @override
  void initState() {
    super.initState();
    context.read<InvestmentBloc>().add(
      LoadAssetDetailsEvent(
        assetId: widget.assetId,
        userId: widget.userId,
      ),
    );
  }

  Widget _buildStatsRow(
    BuildContext context,
    String label,
    String value,
    Color? color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatTransactionType(
    InvestmentType type,
    InvestmentTransactionModel tx,
  ) {
    switch (type) {
      case InvestmentType.stock:
        return 'Shares: ${tx.shares}';
      case InvestmentType.gold:
        return 'Gold: ${tx.grams}g (${tx.karat}K)';
      case InvestmentType.certificate:
        return 'Certificate: ${tx.certificateValue}';
    }
  }

  String _formatTransactionValue(
    InvestmentType type,
    InvestmentTransactionModel tx,
  ) {
    switch (type) {
      case InvestmentType.stock:
        return 'EGP ${(tx.shares! * tx.buyPrice!).toStringAsFixed(2)}';
      case InvestmentType.gold:
        return 'EGP ${tx.certificateValue?.toStringAsFixed(2) ?? "0"}';
      case InvestmentType.certificate:
        return 'EGP ${tx.certificateValue?.toStringAsFixed(2) ?? "0"}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment Details / تفاصيل الاستثمار'),
        elevation: 0,
      ),
      body: BlocBuilder<InvestmentBloc, InvestmentState>(
        builder: (context, state) {
          if (state is InvestmentLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is InvestmentDetailsLoaded) {
            final asset = state.asset;
            final transactions = state.transactions;
            final currentPrice = state.currentPrice ?? 0;
            final theme = Theme.of(context);
            final profitLossColor = asset.isProfit ? Colors.green : Colors.red;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Asset Header
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    asset.name,
                                    style: theme.textTheme.headlineSmall,
                                  ),
                                  Text(
                                    _getTypeLabel(asset.assetType),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: profitLossColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${asset.isProfit ? "+" : ""}${asset.roi.toStringAsFixed(2)}%',
                                  style: TextStyle(
                                    color: profitLossColor,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatsRow(
                                context,
                                'Invested / المستثمر',
                                asset.formatAmount(asset.amountInvested),
                                null,
                              ),
                              _buildStatsRow(
                                context,
                                'Current / الحالي',
                                asset.formatAmount(asset.currentValue),
                                profitLossColor,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildStatsRow(
                                context,
                                'Profit/Loss / الربح',
                                asset.formatAmount(asset.profitLoss),
                                profitLossColor,
                              ),
                              _buildStatsRow(
                                context,
                                'Current Price / السعر',
                                currentPrice > 0
                                    ? asset.formatAmount(currentPrice)
                                    : 'N/A',
                                null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Goal Progress
                  if (asset.targetValue != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Target Goal / الهدف',
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  '${asset.targetProgress.toStringAsFixed(0)}%',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: Colors.blue,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: (asset.targetProgress / 100).clamp(0, 1),
                              minHeight: 6,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Target: ${asset.formatAmount(asset.targetValue ?? 0)}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Transactions Section
                  Text(
                    'Transactions / المعاملات',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  if (transactions.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Text(
                          'No transactions yet',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: List.generate(
                            transactions.length,
                            (index) {
                              final tx = transactions[index];
                              return Column(
                                children: [
                                  if (index > 0) const Divider(height: 1),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              _formatTransactionType(
                                                asset.assetType,
                                                tx,
                                              ),
                                              style: theme.textTheme.bodyMedium,
                                            ),
                                            Text(
                                              '${tx.createdAt.year}-${tx.createdAt.month.toString().padLeft(2, "0")}-${tx.createdAt.day.toString().padLeft(2, "0")}',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          _formatTransactionValue(
                                            asset.assetType,
                                            tx,
                                          ),
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }

          if (state is InvestmentError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('خطأ: ${state.message}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<InvestmentBloc>().add(
                        LoadAssetDetailsEvent(
                          assetId: widget.assetId,
                          userId: widget.userId,
                        ),
                      );
                    },
                    child: const Text('إعادة محاولة'),
                  ),
                ],
              ),
            );
          }

          return const Center(
            child: Text('Unknown state'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddInvestmentTransactionPage(
                assetId: widget.assetId,
              ),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _getTypeLabel(InvestmentType type) {
    switch (type) {
      case InvestmentType.stock:
        return 'Stock / سهم';
      case InvestmentType.gold:
        return 'Gold / ذهب';
      case InvestmentType.certificate:
        return 'Certificate / شهادة';
    }
  }
}
