import 'package:equatable/equatable.dart';

enum AccountType { revenue, expense, organization, person }

enum TransactionType { collection, payment, service }

class AccountModel extends Equatable {
  final String id;
  final String userId;
  final String name;
  final AccountType accountType;
  final double balance; // Only for organization and person accounts
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AccountModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.accountType,
    this.balance = 0.0,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get account type as string
  String get accountTypeString {
    switch (accountType) {
      case AccountType.revenue:
        return 'revenue';
      case AccountType.expense:
        return 'expense';
      case AccountType.organization:
        return 'organization';
      case AccountType.person:
        return 'person';
    }
  }

  /// Get allowed transaction types for this account
  List<TransactionType> get allowedTransactionTypes {
    switch (accountType) {
      case AccountType.revenue:
        return [TransactionType.collection];
      case AccountType.expense:
        return [TransactionType.payment];
      case AccountType.organization:
      case AccountType.person:
        return [TransactionType.collection, TransactionType.payment, TransactionType.service];
    }
  }

  /// Format balance with color indicator
  String get formattedBalance => balance >= 0
      ? '${balance.toStringAsFixed(2)} EGP'
      : '-(${(-balance).toStringAsFixed(2)} EGP)';

  /// Check if this account tracks balance
  bool get hasBalance => accountType == AccountType.organization || accountType == AccountType.person;

  /// Copy with method for immutability
  AccountModel copyWith({
    String? id,
    String? userId,
    String? name,
    AccountType? accountType,
    double? balance,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AccountModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      balance: balance ?? this.balance,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'accountType': accountTypeString,
      'balance': balance,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from JSON (from Firestore)
  factory AccountModel.fromJson(Map<String, dynamic> json) {
    AccountType type;
    switch (json['accountType']) {
      case 'revenue':
        type = AccountType.revenue;
        break;
      case 'expense':
        type = AccountType.expense;
        break;
      case 'organization':
        type = AccountType.organization;
        break;
      case 'person':
        type = AccountType.person;
        break;
      default:
        type = AccountType.organization;
    }

    return AccountModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      accountType: type,
      balance: (json['balance'] as num).toDouble(),
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, userId, name, accountType, balance, description, createdAt, updatedAt];
}

/// Model for a transaction in an account
class AccountTransactionModel extends Equatable {
  final String id;
  final String accountId;
  final TransactionType transactionType;
  final double amount;
  final String? description;
  final DateTime date;
  final String? counterpartyName; // For person/org accounts
  final DateTime createdAt;

  const AccountTransactionModel({
    required this.id,
    required this.accountId,
    required this.transactionType,
    required this.amount,
    this.description,
    required this.date,
    this.counterpartyName,
    required this.createdAt,
  });

  /// Get transaction type as string
  String get transactionTypeString {
    switch (transactionType) {
      case TransactionType.collection:
        return 'collection';
      case TransactionType.payment:
        return 'payment';
      case TransactionType.service:
        return 'service';
    }
  }

  /// Check if this is an income transaction
  bool get isIncome => transactionType == TransactionType.collection;

  /// Check if this is an expense transaction
  bool get isExpense => transactionType == TransactionType.payment || transactionType == TransactionType.service;

  /// Format amount with sign
  String get formattedAmount {
    final sign = isIncome ? '+' : '-';
    return '$sign${amount.toStringAsFixed(2)} EGP';
  }

  /// Copy with method for immutability
  AccountTransactionModel copyWith({
    String? id,
    String? accountId,
    TransactionType? transactionType,
    double? amount,
    String? description,
    DateTime? date,
    String? counterpartyName,
    DateTime? createdAt,
  }) {
    return AccountTransactionModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      transactionType: transactionType ?? this.transactionType,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      date: date ?? this.date,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  /// Convert to JSON (for Firestore)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'accountId': accountId,
      'transactionType': transactionTypeString,
      'amount': amount,
      'description': description,
      'date': date.toIso8601String(),
      'counterpartyName': counterpartyName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Create from JSON (from Firestore)
  factory AccountTransactionModel.fromJson(Map<String, dynamic> json) {
    TransactionType type;
    switch (json['transactionType']) {
      case 'collection':
        type = TransactionType.collection;
        break;
      case 'payment':
        type = TransactionType.payment;
        break;
      case 'service':
        type = TransactionType.service;
        break;
      default:
        type = TransactionType.collection;
    }

    return AccountTransactionModel(
      id: json['id'] as String,
      accountId: json['accountId'] as String,
      transactionType: type,
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] as String?,
      date: DateTime.parse(json['date'] as String),
      counterpartyName: json['counterpartyName'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  List<Object?> get props => [id, accountId, transactionType, amount, description, date, counterpartyName, createdAt];
}
