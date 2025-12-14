import 'package:equatable/equatable.dart';

class TransactionModel extends Equatable {
  final String id;
  final String userId;
  final String type; // 'income' | 'expense' | 'transfer'
  final String title; // Transaction title/description
  final String? counterparty; // Person/entity name
  final String? accountId; // Optional account reference
  final String category; // e.g., 'Salary', 'Food', 'Transport', 'Entertainment'
  final double amount; // EGP only
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TransactionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    this.counterparty,
    this.accountId,
    required this.category,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Check if transaction is from today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Month-year key for grouping
  String get monthKey => '${date.year}-${date.month.toString().padLeft(2, '0')}';

  /// Format amount with EGP symbol
  String get formattedAmount => '${amount.toStringAsFixed(2)} EGP';

  /// Copy with method for immutability
  TransactionModel copyWith({
    String? id,
    String? userId,
    String? type,
    String? title,
    String? counterparty,
    String? accountId,
    String? category,
    double? amount,
    DateTime? date,
    String? note,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      title: title ?? this.title,
      counterparty: counterparty ?? this.counterparty,
      accountId: accountId ?? this.accountId,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Convert to Firestore map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'title': title,
      'counterparty': counterparty,
      'accountId': accountId,
      'category': category,
      'amount': amount,
      'date': date.toIso8601String(),
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create from Firestore map
  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      userId: map['userId'] as String,
      type: map['type'] as String,
      title: map['title'] as String,
      counterparty: map['counterparty'] as String?,
      accountId: map['accountId'] as String?,
      category: map['category'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: DateTime.parse(map['date'] as String),
      note: map['note'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    type,
    title,
    counterparty,
    accountId,
    category,
    amount,
    date,
    note,
    createdAt,
    updatedAt,
  ];
}
