import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/transaction_model.dart';
import '../models/finance_summary_model.dart';
import '../models/account_model.dart';

abstract class FinanceRepository {
  // Transaction operations
  Future<void> createTransaction(TransactionModel transaction);
  Future<TransactionModel> getTransaction(String transactionId);
  Future<List<TransactionModel>> getUserTransactions(String userId);
  Future<List<TransactionModel>> getTransactionsByMonth(
    String userId,
    int year,
    int month,
  );
  Future<FinanceSummaryModel> getSummary(
    String userId,
    DateTime fromDate,
    DateTime toDate,
  );
  Future<void> updateTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String transactionId);

  // Account operations
  Future<List<AccountModel>> getUserAccounts(String userId);
  Future<AccountModel> getAccount(String accountId);
  Future<void> createAccount(AccountModel account);
  Future<void> updateAccount(AccountModel account);
  Future<void> deleteAccount(String accountId);
}

class FirebaseFinanceRepository implements FinanceRepository {
  final FirebaseFirestore _firestore;

  FirebaseFinanceRepository(this._firestore);

  @override
  Future<void> createTransaction(TransactionModel transaction) async {
    try {
      await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  @override
  Future<TransactionModel> getTransaction(String transactionId) async {
    try {
      final doc = await _firestore
          .collection('transactions')
          .doc(transactionId)
          .get();
      if (!doc.exists) {
        throw Exception('Transaction not found');
      }
      return TransactionModel.fromMap(doc.data() as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to get transaction: $e');
    }
  }

  @override
  Future<List<TransactionModel>> getUserTransactions(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user transactions: $e');
    }
  }

  @override
  Future<List<TransactionModel>> getTransactionsByMonth(
    String userId,
    int year,
    int month,
  ) async {
    try {
      final startDate = DateTime(year, month, 1);
      final endDate = month == 12
          ? DateTime(year + 1, 1, 1)
          : DateTime(year, month + 1, 1);

      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('date', isLessThan: endDate.toIso8601String())
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get transactions by month: $e');
    }
  }

  @override
  Future<FinanceSummaryModel> getSummary(
    String userId,
    DateTime fromDate,
    DateTime toDate,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('transactions')
          .where('userId', isEqualTo: userId)
          .where('date', isGreaterThanOrEqualTo: fromDate.toIso8601String())
          .where('date', isLessThanOrEqualTo: toDate.toIso8601String())
          .get();

      final transactions = snapshot.docs
          .map((doc) => TransactionModel.fromMap(doc.data()))
          .toList();

      double totalIncome = 0;
      double totalExpense = 0;
      final Map<String, double> categoryTotals = {};

      for (final transaction in transactions) {
        // Enforce business rule: income comes from collections, expenses from payments
        if (transaction.type == 'collection' || transaction.type == 'income') {
          totalIncome += transaction.amount;
        } else if (transaction.type == 'payment' || transaction.type == 'expense') {
          totalExpense += transaction.amount;
        }

        categoryTotals.update(
          transaction.category,
          (value) => value + transaction.amount,
          ifAbsent: () => transaction.amount,
        );
      }

      return FinanceSummaryModel(
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        netBalance: totalIncome - totalExpense,
        categoryTotals: categoryTotals,
        fromDate: fromDate,
        toDate: toDate,
      );
    } catch (e) {
      throw Exception('Failed to get summary: $e');
    }
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    try {
      await _firestore
          .collection('transactions')
          .doc(transaction.id)
          .update({
        ...transaction.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Failed to update transaction: $e');
    }
  }

  @override
  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _firestore.collection('transactions').doc(transactionId).delete();
    } catch (e) {
      throw Exception('Failed to delete transaction: $e');
    }
  }

  // Account operations implementation
  @override
  Future<List<AccountModel>> getUserAccounts(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('accounts')
          .where('userId', isEqualTo: userId)
          .get();

      return snapshot.docs
          .map((doc) => AccountModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user accounts: $e');
    }
  }

  @override
  Future<AccountModel> getAccount(String accountId) async {
    try {
      final doc = await _firestore
          .collection('accounts')
          .doc(accountId)
          .get();

      if (!doc.exists) {
        throw Exception('Account not found');
      }

      return AccountModel.fromJson(doc.data() as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Failed to get account: $e');
    }
  }

  @override
  Future<void> createAccount(AccountModel account) async {
    try {
      await _firestore
          .collection('accounts')
          .doc(account.id)
          .set(account.toJson());
    } catch (e) {
      throw Exception('Failed to create account: $e');
    }
  }

  @override
  Future<void> updateAccount(AccountModel account) async {
    try {
      await _firestore
          .collection('accounts')
          .doc(account.id)
          .update(account.toJson());
    } catch (e) {
      throw Exception('Failed to update account: $e');
    }
  }

  @override
  Future<void> deleteAccount(String accountId) async {
    try {
      await _firestore
          .collection('accounts')
          .doc(accountId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete account: $e');
    }
  }
}
