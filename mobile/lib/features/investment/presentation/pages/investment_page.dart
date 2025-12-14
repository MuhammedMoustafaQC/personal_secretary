import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/investment_asset_model.dart';
import '../bloc/investment_bloc.dart';
import 'add_asset_page.dart';
import 'investment_details_page.dart';

class InvestmentPage extends StatefulWidget {
  final String userId;

  const InvestmentPage({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<InvestmentPage> createState() => _InvestmentPageState();
}

class _InvestmentPageState extends State<InvestmentPage> {
  @override
  void initState() {
    super.initState();
    context.read<InvestmentBloc>().add(
      LoadPortfolioEvent(userId: widget.userId),
    );
  }

  Widget _buildAssetCard(InvestmentAssetModel asset) {
    final color = asset.isProfit ? Colors.green : Colors.red;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => InvestmentDetailsPage(
              assetId: asset.id,
              userId: asset.userId,
            ),
          ),
        );
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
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
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        _getTypeLabel(asset.assetType),
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${asset.isProfit ? "+" : ""}${asset.roi.toStringAsFixed(2)}%',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Invested / المستثمر',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        asset.formatAmount(asset.amountInvested),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Current / الحالي',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                      Text(
                        asset.formatAmount(asset.currentValue),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: color,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profit/Loss: ${asset.formatAmount(asset.profitLoss)}',
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text('Qty: ${asset.quantity}'),
                ],
              ),
              if (asset.targetValue != null) ...[
                const SizedBox(height: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Target / الهدف',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          '${asset.targetProgress.toStringAsFixed(0)}%',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: asset.targetProgress / 100,
                      minHeight: 4,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeLabel(InvestmentType type) {
    switch (type) {
      case InvestmentType.stock:
        return 'سهم';
      case InvestmentType.gold:
        return 'ذهب';
      case InvestmentType.certificate:
        return 'شهادة';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Investment / الاستثمار'),
        elevation: 0,
      ),
      body: BlocBuilder<InvestmentBloc, InvestmentState>(
        builder: (context, state) {
          if (state is InvestmentLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is InvestmentLoaded) {
            final assets = state.portfolio.assets;

            if (assets.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.trending_up,
                      size: 64,
                      color: Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No investments yet / لا توجد استثمارات',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AddAssetPage(
                              userId: widget.userId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add First Investment'),
                    ),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                ...assets.map((asset) => _buildAssetCard(asset)).toList(),
              ],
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
                        LoadPortfolioEvent(userId: widget.userId),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddAssetPage(
                userId: widget.userId,
              ),
            ),
          );
        },
        label: const Text('Add Investment'),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
