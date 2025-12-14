import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../models/investment_asset_model.dart';
import '../models/investment_transaction_model.dart';
import '../models/portfolio_summary_model.dart';

abstract class InvestmentRepository {
  Future<void> createAsset(InvestmentAssetModel asset);
  Future<InvestmentAssetModel> getAsset(String assetId);
  Future<List<InvestmentAssetModel>> getUserAssets(String userId);
  Future<PortfolioSummaryModel> getPortfolioSummary(String userId);
  Future<void> updateAsset(InvestmentAssetModel asset);
  Future<void> deleteAsset(String assetId);
  Future<void> createTransaction(InvestmentTransactionModel transaction);
  Future<List<InvestmentTransactionModel>> getAssetTransactions(String assetId);
  Future<double?> fetchCurrentPrice({required String code, required InvestmentType type});
}

class FirebaseInvestmentRepository implements InvestmentRepository {
  final FirebaseFirestore _firestore;

  FirebaseInvestmentRepository(this._firestore);

  @override
  Future<void> createAsset(InvestmentAssetModel asset) async {
    try {
      await _firestore
          .collection('investment_assets')
          .doc(asset.id)
          .set(asset.toMap());
    } catch (e) {
      throw Exception('Failed to create asset: $e');
    }
  }

  @override
  Future<void> createTransaction(InvestmentTransactionModel transaction) async {
    try {
      await _firestore
          .collection('investment_transactions')
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  @override
  Future<InvestmentAssetModel> getAsset(String assetId) async {
    try {
      final doc = await _firestore
          .collection('investment_assets')
          .doc(assetId)
          .get();
      if (!doc.exists) {
        throw Exception('Asset not found');
      }
      return InvestmentAssetModel.fromMap(doc.data()!);
    } catch (e) {
      throw Exception('Failed to get asset: $e');
    }
  }

  @override
  Future<List<InvestmentAssetModel>> getUserAssets(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('investment_assets')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => InvestmentAssetModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user assets: $e');
    }
  }

  @override
  Future<List<InvestmentTransactionModel>> getAssetTransactions(String assetId) async {
    try {
      final snapshot = await _firestore
          .collection('investment_transactions')
          .where('assetId', isEqualTo: assetId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => InvestmentTransactionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get asset transactions: $e');
    }
  }

  @override
  Future<PortfolioSummaryModel> getPortfolioSummary(String userId) async {
    try {
      final assets = await getUserAssets(userId);

      double totalInvested = 0;
      double totalCurrentValue = 0;

      for (final asset in assets) {
        totalInvested += asset.amountInvested;
        totalCurrentValue += asset.currentValue;
      }

      return PortfolioSummaryModel(
        assets: assets,
        totalInvested: totalInvested,
        totalCurrentValue: totalCurrentValue,
        totalProfitLoss: totalCurrentValue - totalInvested,
      );
    } catch (e) {
      throw Exception('Failed to get portfolio summary: $e');
    }
  }

  @override
  Future<void> updateAsset(InvestmentAssetModel asset) async {
    try {
      await _firestore
          .collection('investment_assets')
          .doc(asset.id)
          .update({
        ...asset.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update asset: $e');
    }
  }

  @override
  Future<void> deleteAsset(String assetId) async {
    try {
      await _firestore.collection('investment_assets').doc(assetId).delete();
    } catch (e) {
      throw Exception('Failed to delete asset: $e');
    }
  }

  @override
  Future<double?> fetchCurrentPrice({required String code, required InvestmentType type}) async {
    try {
      final uri = Uri.parse('https://www.mubasher.info/api/1/stocks/prices?country=eg');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) return null;
      final body = jsonDecode(response.body);
      if (body is! Map || body['data'] is! List) return null;
      final List data = body['data'];
      final match = data.cast<Map>().firstWhere(
        (item) {
          final symbol = (item['symbol'] ?? '').toString().toUpperCase();
          return symbol == code.toUpperCase();
        },
        orElse: () => {},
      );

      if (match.isEmpty) return null;
      final price = match['last_trade_price'] ?? match['price'];
      if (price is num) return price.toDouble();
      return null;
    } catch (_) {
      return null; // فشل جلب السعر لا يوقف الشاشة
    }
  }
}
